import { NextRequest, NextResponse } from 'next/server';
import { createClient } from '@supabase/supabase-js';

interface OrderItemInput {
  item_name: string;
  unit_price_satang: number;
  quantity: number;
}

interface CreateOrderBody {
  merchant_id: string;
  currency?: string;
  delivery_fee_satang?: number;
  items: OrderItemInput[];
}

function getServiceClient() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const serviceKey = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !serviceKey) {
    throw new Error('Missing Supabase environment variables');
  }
  return createClient(url, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}

export async function POST(req: NextRequest) {
  try {
    const idempotencyKey = req.headers.get('idempotency-key')?.trim();
    if (!idempotencyKey) {
      return NextResponse.json(
        { error: 'Missing Idempotency-Key header' },
        { status: 400 }
      );
    }

    const authHeader = req.headers.get('authorization');
    const token = authHeader?.startsWith('Bearer ')
      ? authHeader.slice('Bearer '.length).trim()
      : null;

    if (!token) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
    }

    const supabase = getServiceClient();

    const {
      data: { user },
      error: authError,
    } = await supabase.auth.getUser(token);

    if (authError || !user) {
      return NextResponse.json({ error: 'Invalid token' }, { status: 401 });
    }

    const body = (await req.json()) as CreateOrderBody;
    if (!body?.merchant_id || !Array.isArray(body.items) || body.items.length === 0) {
      return NextResponse.json(
        { error: 'merchant_id and non-empty items are required' },
        { status: 400 }
      );
    }

    const { data: existingOrder, error: existingError } = await supabase
      .from('orders')
      .select('id, status, currency, subtotal_satang, delivery_fee_satang, total_satang, created_at')
      .eq('customer_id', user.id)
      .eq('idempotency_key', idempotencyKey)
      .maybeSingle();

    if (existingError) {
      return NextResponse.json({ error: existingError.message }, { status: 500 });
    }

    if (existingOrder) {
      return NextResponse.json(
        { order: existingOrder, idempotent_replay: true },
        { status: 200 }
      );
    }

    let subtotalSatang = 0;
    for (const item of body.items) {
      if (
        !item.item_name ||
        !Number.isInteger(item.unit_price_satang) ||
        item.unit_price_satang < 0 ||
        !Number.isInteger(item.quantity) ||
        item.quantity <= 0
      ) {
        return NextResponse.json({ error: 'Invalid item payload' }, { status: 400 });
      }
      subtotalSatang += item.unit_price_satang * item.quantity;
    }

    const deliveryFeeSatang =
      Number.isInteger(body.delivery_fee_satang) && (body.delivery_fee_satang ?? 0) >= 0
        ? body.delivery_fee_satang!
        : 0;
    const totalSatang = subtotalSatang + deliveryFeeSatang;
    const currency = body.currency ?? 'THB';

    const { data: createdOrder, error: orderError } = await supabase
      .from('orders')
      .insert({
        customer_id: user.id,
        merchant_id: body.merchant_id,
        status: 'pending_payment',
        currency,
        subtotal_satang: subtotalSatang,
        delivery_fee_satang: deliveryFeeSatang,
        total_satang: totalSatang,
        idempotency_key: idempotencyKey,
      })
      .select('id, status, currency, subtotal_satang, delivery_fee_satang, total_satang, created_at')
      .single();

    if (orderError) {
      if (orderError.code === '23505') {
        const { data: raceOrder } = await supabase
          .from('orders')
          .select('id, status, currency, subtotal_satang, delivery_fee_satang, total_satang, created_at')
          .eq('customer_id', user.id)
          .eq('idempotency_key', idempotencyKey)
          .single();

        return NextResponse.json(
          { order: raceOrder, idempotent_replay: true },
          { status: 200 }
        );
      }

      return NextResponse.json({ error: orderError.message }, { status: 500 });
    }

    const itemRows = body.items.map((item) => ({
      order_id: createdOrder.id,
      item_name: item.item_name,
      unit_price_satang: item.unit_price_satang,
      quantity: item.quantity,
    }));

    const { error: itemsError } = await supabase.from('order_items').insert(itemRows);
    if (itemsError) {
      return NextResponse.json({ error: itemsError.message }, { status: 500 });
    }

    return NextResponse.json(
      { order: createdOrder, items_count: itemRows.length, idempotent_replay: false },
      { status: 201 }
    );
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Internal server error';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}
