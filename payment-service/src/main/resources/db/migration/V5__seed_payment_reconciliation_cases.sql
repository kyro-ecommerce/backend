-- Seed realistic VNPay payment reconciliation cases covering all 3 review reasons:
--   1. MULTIPLE_SUCCESSFUL_CHARGES   (order_id 9001, 9002, 9003)
--   2. SUCCESS_AFTER_ORDER_CANCELLED (order_id 9004, 9005, 9006)
--   3. ORDER_STATE_UNVERIFIED        (order_id 9007, 9008, 9009)
-- Scoped to the default 'public' schema and guarded per order_id so legacy schema upgrade tests
-- and re-runs remain completely safe.

DO $$
DECLARE
  v_payment_id BIGINT;
  v_win_tx_id  BIGINT;
BEGIN
  IF current_schema() <> 'public' THEN
    RETURN;
  END IF;

  -- =========================================================================
  -- 1. MULTIPLE_SUCCESSFUL_CHARGES: Order #9001 (iPhone 15 Pro Max 256GB)
  --    2 attempts, both SUCCESS (customer double-paid across two tabs)
  -- =========================================================================
  IF NOT EXISTS (SELECT 1 FROM payments WHERE order_id = 9001) THEN
    INSERT INTO payments (
      order_id, payment_method, payment_status, total_amount,
      payment_date, review_required, review_reason, created_at, updated_at
    ) VALUES (
      9001, 'VNPAY', 'COMPLETED', 32890600,
      CURRENT_TIMESTAMP - INTERVAL '2 hours 15 minutes',
      true, 'MULTIPLE_SUCCESSFUL_CHARGES',
      CURRENT_TIMESTAMP - INTERVAL '2 hours 20 minutes',
      CURRENT_TIMESTAMP - INTERVAL '2 hours 14 minutes'
    ) RETURNING id INTO v_payment_id;

    INSERT INTO payment_transactions (
      payment_id, transaction_reference, gateway_provider, gateway_transaction_no,
      amount, transaction_status, response_code, payment_log, idempotency_key,
      created_at, updated_at
    ) VALUES (
      v_payment_id, '9001_a1f4c82e7b3d4e1f9a0c5d2e8f1b3c4a', 'VNPAY', '14820191',
      32890600, 'SUCCESS', '00',
      '{"vnp_Amount":"3289060000","vnp_BankCode":"NCB","vnp_CardType":"ATM","vnp_OrderInfo":"Thanh toan don hang ORD-RC-9001","vnp_ResponseCode":"00","vnp_TransactionNo":"14820191","vnp_TransactionStatus":"00","vnp_TxnRef":"9001_a1f4c82e7b3d4e1f9a0c5d2e8f1b3c4a"}',
      'seed-9001-attempt-1',
      CURRENT_TIMESTAMP - INTERVAL '2 hours 20 minutes',
      CURRENT_TIMESTAMP - INTERVAL '2 hours 15 minutes'
    ) RETURNING id INTO v_win_tx_id;

    INSERT INTO payment_transactions (
      payment_id, transaction_reference, gateway_provider, gateway_transaction_no,
      amount, transaction_status, response_code, payment_log, idempotency_key,
      created_at, updated_at
    ) VALUES (
      v_payment_id, '9001_b9e2d41c6a5f4b8e8c3d1a7f2e4b6d90', 'VNPAY', '14820234',
      32890600, 'SUCCESS', '00',
      '{"vnp_Amount":"3289060000","vnp_BankCode":"VCB","vnp_CardType":"ATM","vnp_OrderInfo":"Thanh toan don hang ORD-RC-9001","vnp_ResponseCode":"00","vnp_TransactionNo":"14820234","vnp_TransactionStatus":"00","vnp_TxnRef":"9001_b9e2d41c6a5f4b8e8c3d1a7f2e4b6d90"}',
      'seed-9001-attempt-2',
      CURRENT_TIMESTAMP - INTERVAL '2 hours 18 minutes',
      CURRENT_TIMESTAMP - INTERVAL '2 hours 14 minutes'
    );

    UPDATE payments SET winning_transaction_id = v_win_tx_id WHERE id = v_payment_id;
  END IF;

  -- =========================================================================
  -- 2. MULTIPLE_SUCCESSFUL_CHARGES: Order #9002 (MacBook Air M2 16GB/512GB)
  --    3 attempts: 1 FAILED (51 - insufficient balance) + 2 SUCCESS
  -- =========================================================================
  IF NOT EXISTS (SELECT 1 FROM payments WHERE order_id = 9002) THEN
    INSERT INTO payments (
      order_id, payment_method, payment_status, total_amount,
      payment_date, review_required, review_reason, created_at, updated_at
    ) VALUES (
      9002, 'VNPAY', 'COMPLETED', 30070600,
      CURRENT_TIMESTAMP - INTERVAL '5 hours 40 minutes',
      true, 'MULTIPLE_SUCCESSFUL_CHARGES',
      CURRENT_TIMESTAMP - INTERVAL '5 hours 50 minutes',
      CURRENT_TIMESTAMP - INTERVAL '5 hours 38 minutes'
    ) RETURNING id INTO v_payment_id;

    INSERT INTO payment_transactions (
      payment_id, transaction_reference, gateway_provider, gateway_transaction_no,
      amount, transaction_status, response_code, payment_log, idempotency_key,
      created_at, updated_at
    ) VALUES (
      v_payment_id, '9002_c3d5e7f9a1b24c6d8e0f1a2b3c4d5e6f', 'VNPAY', NULL,
      30070600, 'FAILED', '51',
      '{"vnp_Amount":"3007060000","vnp_BankCode":"NCB","vnp_OrderInfo":"Thanh toan don hang ORD-RC-9002","vnp_ResponseCode":"51","vnp_TransactionNo":"0","vnp_TransactionStatus":"02","vnp_TxnRef":"9002_c3d5e7f9a1b24c6d8e0f1a2b3c4d5e6f"}',
      'seed-9002-attempt-1',
      CURRENT_TIMESTAMP - INTERVAL '5 hours 50 minutes',
      CURRENT_TIMESTAMP - INTERVAL '5 hours 48 minutes'
    );

    INSERT INTO payment_transactions (
      payment_id, transaction_reference, gateway_provider, gateway_transaction_no,
      amount, transaction_status, response_code, payment_log, idempotency_key,
      created_at, updated_at
    ) VALUES (
      v_payment_id, '9002_d4e6f8a0b2c34d7e9f1a2b3c4d5e6f70', 'VNPAY', '14821502',
      30070600, 'SUCCESS', '00',
      '{"vnp_Amount":"3007060000","vnp_BankCode":"TCB","vnp_CardType":"ATM","vnp_OrderInfo":"Thanh toan don hang ORD-RC-9002","vnp_ResponseCode":"00","vnp_TransactionNo":"14821502","vnp_TransactionStatus":"00","vnp_TxnRef":"9002_d4e6f8a0b2c34d7e9f1a2b3c4d5e6f70"}',
      'seed-9002-attempt-2',
      CURRENT_TIMESTAMP - INTERVAL '5 hours 45 minutes',
      CURRENT_TIMESTAMP - INTERVAL '5 hours 40 minutes'
    ) RETURNING id INTO v_win_tx_id;

    INSERT INTO payment_transactions (
      payment_id, transaction_reference, gateway_provider, gateway_transaction_no,
      amount, transaction_status, response_code, payment_log, idempotency_key,
      created_at, updated_at
    ) VALUES (
      v_payment_id, '9002_e5f7a9b1c3d44e8f0a2b3c4d5e6f7081', 'VNPAY', '14821589',
      30070600, 'SUCCESS', '00',
      '{"vnp_Amount":"3007060000","vnp_BankCode":"TCB","vnp_CardType":"ATM","vnp_OrderInfo":"Thanh toan don hang ORD-RC-9002","vnp_ResponseCode":"00","vnp_TransactionNo":"14821589","vnp_TransactionStatus":"00","vnp_TxnRef":"9002_e5f7a9b1c3d44e8f0a2b3c4d5e6f7081"}',
      'seed-9002-attempt-3',
      CURRENT_TIMESTAMP - INTERVAL '5 hours 42 minutes',
      CURRENT_TIMESTAMP - INTERVAL '5 hours 38 minutes'
    );

    UPDATE payments SET winning_transaction_id = v_win_tx_id WHERE id = v_payment_id;
  END IF;

  -- =========================================================================
  -- 3. MULTIPLE_SUCCESSFUL_CHARGES: Order #9003 (PlayStation 5 Pro Disc)
  --    4 attempts: 1 FAILED (24) + 1 SUCCESS (winner) + 1 PENDING + 1 SUCCESS
  -- =========================================================================
  IF NOT EXISTS (SELECT 1 FROM payments WHERE order_id = 9003) THEN
    INSERT INTO payments (
      order_id, payment_method, payment_status, total_amount,
      payment_date, review_required, review_reason, created_at, updated_at
    ) VALUES (
      9003, 'VNPAY', 'COMPLETED', 17380600,
      CURRENT_TIMESTAMP - INTERVAL '1 day 3 hours 10 minutes',
      true, 'MULTIPLE_SUCCESSFUL_CHARGES',
      CURRENT_TIMESTAMP - INTERVAL '1 day 3 hours 25 minutes',
      CURRENT_TIMESTAMP - INTERVAL '1 day 3 hours 5 minutes'
    ) RETURNING id INTO v_payment_id;

    INSERT INTO payment_transactions (
      payment_id, transaction_reference, gateway_provider, gateway_transaction_no,
      amount, transaction_status, response_code, payment_log, idempotency_key,
      created_at, updated_at
    ) VALUES (
      v_payment_id, '9003_f6a8b0c2d4e54f9a1b3c4d5e6f708192', 'VNPAY', NULL,
      17380600, 'FAILED', '24',
      '{"vnp_Amount":"1738060000","vnp_BankCode":"MB","vnp_OrderInfo":"Thanh toan don hang ORD-RC-9003","vnp_ResponseCode":"24","vnp_TransactionNo":"0","vnp_TransactionStatus":"02","vnp_TxnRef":"9003_f6a8b0c2d4e54f9a1b3c4d5e6f708192"}',
      'seed-9003-attempt-1',
      CURRENT_TIMESTAMP - INTERVAL '1 day 3 hours 25 minutes',
      CURRENT_TIMESTAMP - INTERVAL '1 day 3 hours 22 minutes'
    );

    INSERT INTO payment_transactions (
      payment_id, transaction_reference, gateway_provider, gateway_transaction_no,
      amount, transaction_status, response_code, payment_log, idempotency_key,
      created_at, updated_at
    ) VALUES (
      v_payment_id, '9003_07b9c1d3e5f640ab2c4d5e6f708192a3', 'VNPAY', '14822910',
      17380600, 'SUCCESS', '00',
      '{"vnp_Amount":"1738060000","vnp_BankCode":"MB","vnp_CardType":"ATM","vnp_OrderInfo":"Thanh toan don hang ORD-RC-9003","vnp_ResponseCode":"00","vnp_TransactionNo":"14822910","vnp_TransactionStatus":"00","vnp_TxnRef":"9003_07b9c1d3e5f640ab2c4d5e6f708192a3"}',
      'seed-9003-attempt-2',
      CURRENT_TIMESTAMP - INTERVAL '1 day 3 hours 18 minutes',
      CURRENT_TIMESTAMP - INTERVAL '1 day 3 hours 10 minutes'
    ) RETURNING id INTO v_win_tx_id;

    INSERT INTO payment_transactions (
      payment_id, transaction_reference, gateway_provider, gateway_transaction_no,
      amount, transaction_status, response_code, payment_log, idempotency_key,
      created_at, updated_at
    ) VALUES (
      v_payment_id, '9003_18cad2e4f60741bc3d5e6f708192a3b4', 'VNPAY', NULL,
      17380600, 'PENDING', NULL,
      NULL,
      'seed-9003-attempt-3',
      CURRENT_TIMESTAMP - INTERVAL '1 day 3 hours 14 minutes',
      CURRENT_TIMESTAMP - INTERVAL '1 day 3 hours 14 minutes'
    );

    INSERT INTO payment_transactions (
      payment_id, transaction_reference, gateway_provider, gateway_transaction_no,
      amount, transaction_status, response_code, payment_log, idempotency_key,
      created_at, updated_at
    ) VALUES (
      v_payment_id, '9003_29dbe3f5071842cd4e6f708192a3b4c5', 'VNPAY', '14822977',
      17380600, 'SUCCESS', '00',
      '{"vnp_Amount":"1738060000","vnp_BankCode":"ACB","vnp_CardType":"ATM","vnp_OrderInfo":"Thanh toan don hang ORD-RC-9003","vnp_ResponseCode":"00","vnp_TransactionNo":"14822977","vnp_TransactionStatus":"00","vnp_TxnRef":"9003_29dbe3f5071842cd4e6f708192a3b4c5"}',
      'seed-9003-attempt-4',
      CURRENT_TIMESTAMP - INTERVAL '1 day 3 hours 11 minutes',
      CURRENT_TIMESTAMP - INTERVAL '1 day 3 hours 5 minutes'
    );

    UPDATE payments SET winning_transaction_id = v_win_tx_id WHERE id = v_payment_id;
  END IF;

  -- =========================================================================
  -- 4. SUCCESS_AFTER_ORDER_CANCELLED: Order #9004 (ROG Zephyrus G14)
  --    1 attempt SUCCESS arriving 4 minutes after 15-min order expiry
  -- =========================================================================
  IF NOT EXISTS (SELECT 1 FROM payments WHERE order_id = 9004) THEN
    INSERT INTO payments (
      order_id, payment_method, payment_status, total_amount,
      payment_date, review_required, review_reason, created_at, updated_at
    ) VALUES (
      9004, 'VNPAY', 'COMPLETED', 35091000,
      CURRENT_TIMESTAMP - INTERVAL '3 hours 5 minutes',
      true, 'SUCCESS_AFTER_ORDER_CANCELLED',
      CURRENT_TIMESTAMP - INTERVAL '3 hours 24 minutes',
      CURRENT_TIMESTAMP - INTERVAL '3 hours 5 minutes'
    ) RETURNING id INTO v_payment_id;

    INSERT INTO payment_transactions (
      payment_id, transaction_reference, gateway_provider, gateway_transaction_no,
      amount, transaction_status, response_code, payment_log, idempotency_key,
      created_at, updated_at
    ) VALUES (
      v_payment_id, '9004_3aecf406182943de5f708192a3b4c5d6', 'VNPAY', '14823405',
      35091000, 'SUCCESS', '00',
      '{"vnp_Amount":"3509100000","vnp_BankCode":"BIDV","vnp_CardType":"ATM","vnp_OrderInfo":"Thanh toan don hang ORD-RC-9004","vnp_ResponseCode":"00","vnp_TransactionNo":"14823405","vnp_TransactionStatus":"00","vnp_TxnRef":"9004_3aecf406182943de5f708192a3b4c5d6"}',
      'seed-9004-attempt-1',
      CURRENT_TIMESTAMP - INTERVAL '3 hours 24 minutes',
      CURRENT_TIMESTAMP - INTERVAL '3 hours 5 minutes'
    ) RETURNING id INTO v_win_tx_id;

    UPDATE payments SET winning_transaction_id = v_win_tx_id WHERE id = v_payment_id;

    INSERT INTO payment_order_cancellations (order_id, occurred_at)
    VALUES (9004, CURRENT_TIMESTAMP - INTERVAL '3 hours 9 minutes')
    ON CONFLICT (order_id) DO NOTHING;
  END IF;

  -- =========================================================================
  -- 5. SUCCESS_AFTER_ORDER_CANCELLED: Order #9005 (iPad Pro 12.9 M2 256GB)
  --    2 attempts: 1 FAILED (11 - payment expired) + 1 late SUCCESS after cancel
  -- =========================================================================
  IF NOT EXISTS (SELECT 1 FROM payments WHERE order_id = 9005) THEN
    INSERT INTO payments (
      order_id, payment_method, payment_status, total_amount,
      payment_date, review_required, review_reason, created_at, updated_at
    ) VALUES (
      9005, 'VNPAY', 'COMPLETED', 30591000,
      CURRENT_TIMESTAMP - INTERVAL '18 hours 12 minutes',
      true, 'SUCCESS_AFTER_ORDER_CANCELLED',
      CURRENT_TIMESTAMP - INTERVAL '18 hours 32 minutes',
      CURRENT_TIMESTAMP - INTERVAL '18 hours 12 minutes'
    ) RETURNING id INTO v_payment_id;

    INSERT INTO payment_transactions (
      payment_id, transaction_reference, gateway_provider, gateway_transaction_no,
      amount, transaction_status, response_code, payment_log, idempotency_key,
      created_at, updated_at
    ) VALUES (
      v_payment_id, '9005_4bfd0517293a44ef608192a3b4c5d6e7', 'VNPAY', NULL,
      30591000, 'FAILED', '11',
      '{"vnp_Amount":"3059100000","vnp_BankCode":"VPB","vnp_OrderInfo":"Thanh toan don hang ORD-RC-9005","vnp_ResponseCode":"11","vnp_TransactionNo":"0","vnp_TransactionStatus":"02","vnp_TxnRef":"9005_4bfd0517293a44ef608192a3b4c5d6e7"}',
      'seed-9005-attempt-1',
      CURRENT_TIMESTAMP - INTERVAL '18 hours 32 minutes',
      CURRENT_TIMESTAMP - INTERVAL '18 hours 20 minutes'
    );

    INSERT INTO payment_transactions (
      payment_id, transaction_reference, gateway_provider, gateway_transaction_no,
      amount, transaction_status, response_code, payment_log, idempotency_key,
      created_at, updated_at
    ) VALUES (
      v_payment_id, '9005_5c0e16283a4b45f07192a3b4c5d6e7f8', 'VNPAY', '14824118',
      30591000, 'SUCCESS', '00',
      '{"vnp_Amount":"3059100000","vnp_BankCode":"VPB","vnp_CardType":"ATM","vnp_OrderInfo":"Thanh toan don hang ORD-RC-9005","vnp_ResponseCode":"00","vnp_TransactionNo":"14824118","vnp_TransactionStatus":"00","vnp_TxnRef":"9005_5c0e16283a4b45f07192a3b4c5d6e7f8"}',
      'seed-9005-attempt-2',
      CURRENT_TIMESTAMP - INTERVAL '18 hours 19 minutes',
      CURRENT_TIMESTAMP - INTERVAL '18 hours 12 minutes'
    ) RETURNING id INTO v_win_tx_id;

    UPDATE payments SET winning_transaction_id = v_win_tx_id WHERE id = v_payment_id;

    INSERT INTO payment_order_cancellations (order_id, occurred_at)
    VALUES (9005, CURRENT_TIMESTAMP - INTERVAL '18 hours 15 minutes')
    ON CONFLICT (order_id) DO NOTHING;
  END IF;

  -- =========================================================================
  -- 6. SUCCESS_AFTER_ORDER_CANCELLED: Order #9006 (Sony WH-1000XM5 + MX Master 3S)
  --    2 attempts: 1 FAILED (24 - user cancelled) + 1 late SUCCESS after cancel
  -- =========================================================================
  IF NOT EXISTS (SELECT 1 FROM payments WHERE order_id = 9006) THEN
    INSERT INTO payments (
      order_id, payment_method, payment_status, total_amount,
      payment_date, review_required, review_reason, created_at, updated_at
    ) VALUES (
      9006, 'VNPAY', 'COMPLETED', 9944800,
      CURRENT_TIMESTAMP - INTERVAL '2 days 4 hours 10 minutes',
      true, 'SUCCESS_AFTER_ORDER_CANCELLED',
      CURRENT_TIMESTAMP - INTERVAL '2 days 4 hours 30 minutes',
      CURRENT_TIMESTAMP - INTERVAL '2 days 4 hours 10 minutes'
    ) RETURNING id INTO v_payment_id;

    INSERT INTO payment_transactions (
      payment_id, transaction_reference, gateway_provider, gateway_transaction_no,
      amount, transaction_status, response_code, payment_log, idempotency_key,
      created_at, updated_at
    ) VALUES (
      v_payment_id, '9006_6d1f27394b5c460182a3b4c5d6e7f809', 'VNPAY', NULL,
      9944800, 'FAILED', '24',
      '{"vnp_Amount":"994480000","vnp_BankCode":"TPB","vnp_OrderInfo":"Thanh toan don hang ORD-RC-9006","vnp_ResponseCode":"24","vnp_TransactionNo":"0","vnp_TransactionStatus":"02","vnp_TxnRef":"9006_6d1f27394b5c460182a3b4c5d6e7f809"}',
      'seed-9006-attempt-1',
      CURRENT_TIMESTAMP - INTERVAL '2 days 4 hours 30 minutes',
      CURRENT_TIMESTAMP - INTERVAL '2 days 4 hours 25 minutes'
    );

    INSERT INTO payment_transactions (
      payment_id, transaction_reference, gateway_provider, gateway_transaction_no,
      amount, transaction_status, response_code, payment_log, idempotency_key,
      created_at, updated_at
    ) VALUES (
      v_payment_id, '9006_7e20384a5c6d471293b4c5d6e7f8091a', 'VNPAY', '14825042',
      9944800, 'SUCCESS', '00',
      '{"vnp_Amount":"994480000","vnp_BankCode":"TPB","vnp_CardType":"ATM","vnp_OrderInfo":"Thanh toan don hang ORD-RC-9006","vnp_ResponseCode":"00","vnp_TransactionNo":"14825042","vnp_TransactionStatus":"00","vnp_TxnRef":"9006_7e20384a5c6d471293b4c5d6e7f8091a"}',
      'seed-9006-attempt-2',
      CURRENT_TIMESTAMP - INTERVAL '2 days 4 hours 20 minutes',
      CURRENT_TIMESTAMP - INTERVAL '2 days 4 hours 10 minutes'
    ) RETURNING id INTO v_win_tx_id;

    UPDATE payments SET winning_transaction_id = v_win_tx_id WHERE id = v_payment_id;

    INSERT INTO payment_order_cancellations (order_id, occurred_at)
    VALUES (9006, CURRENT_TIMESTAMP - INTERVAL '2 days 4 hours 14 minutes')
    ON CONFLICT (order_id) DO NOTHING;
  END IF;

  -- =========================================================================
  -- 7. ORDER_STATE_UNVERIFIED: Order #9007 (Laptop Dell XPS 13 i7/16GB/1TB)
  --    1 attempt SUCCESS received while order-service timed out
  -- =========================================================================
  IF NOT EXISTS (SELECT 1 FROM payments WHERE order_id = 9007) THEN
    INSERT INTO payments (
      order_id, payment_method, payment_status, total_amount,
      payment_date, review_required, review_reason, created_at, updated_at
    ) VALUES (
      9007, 'VNPAY', 'COMPLETED', 36390900,
      CURRENT_TIMESTAMP - INTERVAL '1 hour 20 minutes',
      true, 'ORDER_STATE_UNVERIFIED',
      CURRENT_TIMESTAMP - INTERVAL '1 hour 25 minutes',
      CURRENT_TIMESTAMP - INTERVAL '1 hour 20 minutes'
    ) RETURNING id INTO v_payment_id;

    INSERT INTO payment_transactions (
      payment_id, transaction_reference, gateway_provider, gateway_transaction_no,
      amount, transaction_status, response_code, payment_log, idempotency_key,
      created_at, updated_at
    ) VALUES (
      v_payment_id, '9007_8f31495b6d7e4823a4c5d6e7f8091a2b', 'VNPAY', '14826311',
      36390900, 'SUCCESS', '00',
      '{"vnp_Amount":"3639090000","vnp_BankCode":"VIB","vnp_CardType":"ATM","vnp_OrderInfo":"Thanh toan don hang ORD-RC-9007","vnp_ResponseCode":"00","vnp_TransactionNo":"14826311","vnp_TransactionStatus":"00","vnp_TxnRef":"9007_8f31495b6d7e4823a4c5d6e7f8091a2b"}',
      'seed-9007-attempt-1',
      CURRENT_TIMESTAMP - INTERVAL '1 hour 25 minutes',
      CURRENT_TIMESTAMP - INTERVAL '1 hour 20 minutes'
    ) RETURNING id INTO v_win_tx_id;

    UPDATE payments SET winning_transaction_id = v_win_tx_id WHERE id = v_payment_id;
  END IF;

  -- =========================================================================
  -- 8. ORDER_STATE_UNVERIFIED: Order #9008 (LG UltraGear 34GN850-B)
  --    2 attempts: 1 FAILED (15 - gateway timeout) + 1 SUCCESS during restart
  -- =========================================================================
  IF NOT EXISTS (SELECT 1 FROM payments WHERE order_id = 9008) THEN
    INSERT INTO payments (
      order_id, payment_method, payment_status, total_amount,
      payment_date, review_required, review_reason, created_at, updated_at
    ) VALUES (
      9008, 'VNPAY', 'COMPLETED', 20010900,
      CURRENT_TIMESTAMP - INTERVAL '9 hours 35 minutes',
      true, 'ORDER_STATE_UNVERIFIED',
      CURRENT_TIMESTAMP - INTERVAL '9 hours 45 minutes',
      CURRENT_TIMESTAMP - INTERVAL '9 hours 35 minutes'
    ) RETURNING id INTO v_payment_id;

    INSERT INTO payment_transactions (
      payment_id, transaction_reference, gateway_provider, gateway_transaction_no,
      amount, transaction_status, response_code, payment_log, idempotency_key,
      created_at, updated_at
    ) VALUES (
      v_payment_id, '9008_90425a6c7e8f4934b5d6e7f8091a2b3c', 'VNPAY', NULL,
      20010900, 'FAILED', '15',
      '{"vnp_Amount":"2001090000","vnp_BankCode":"SCB","vnp_OrderInfo":"Thanh toan don hang ORD-RC-9008","vnp_ResponseCode":"15","vnp_TransactionNo":"0","vnp_TransactionStatus":"02","vnp_TxnRef":"9008_90425a6c7e8f4934b5d6e7f8091a2b3c"}',
      'seed-9008-attempt-1',
      CURRENT_TIMESTAMP - INTERVAL '9 hours 45 minutes',
      CURRENT_TIMESTAMP - INTERVAL '9 hours 41 minutes'
    );

    INSERT INTO payment_transactions (
      payment_id, transaction_reference, gateway_provider, gateway_transaction_no,
      amount, transaction_status, response_code, payment_log, idempotency_key,
      created_at, updated_at
    ) VALUES (
      v_payment_id, '9008_a1536b7d8f904a45c6e7f8091a2b3c4d', 'VNPAY', '14827490',
      20010900, 'SUCCESS', '00',
      '{"vnp_Amount":"2001090000","vnp_BankCode":"VCB","vnp_CardType":"ATM","vnp_OrderInfo":"Thanh toan don hang ORD-RC-9008","vnp_ResponseCode":"00","vnp_TransactionNo":"14827490","vnp_TransactionStatus":"00","vnp_TxnRef":"9008_a1536b7d8f904a45c6e7f8091a2b3c4d"}',
      'seed-9008-attempt-2',
      CURRENT_TIMESTAMP - INTERVAL '9 hours 39 minutes',
      CURRENT_TIMESTAMP - INTERVAL '9 hours 35 minutes'
    ) RETURNING id INTO v_win_tx_id;

    UPDATE payments SET winning_transaction_id = v_win_tx_id WHERE id = v_payment_id;
  END IF;

  -- =========================================================================
  -- 9. ORDER_STATE_UNVERIFIED: Order #9009 (Keychron Q1 Pro + Anker PowerCore)
  --    3 attempts: 1 FAILED (99 - bank error) + 1 PENDING + 1 SUCCESS unverified
  -- =========================================================================
  IF NOT EXISTS (SELECT 1 FROM payments WHERE order_id = 9009) THEN
    INSERT INTO payments (
      order_id, payment_method, payment_status, total_amount,
      payment_date, review_required, review_reason, created_at, updated_at
    ) VALUES (
      9009, 'VNPAY', 'COMPLETED', 6021900,
      CURRENT_TIMESTAMP - INTERVAL '1 day 11 hours 5 minutes',
      true, 'ORDER_STATE_UNVERIFIED',
      CURRENT_TIMESTAMP - INTERVAL '1 day 11 hours 20 minutes',
      CURRENT_TIMESTAMP - INTERVAL '1 day 11 hours 5 minutes'
    ) RETURNING id INTO v_payment_id;

    INSERT INTO payment_transactions (
      payment_id, transaction_reference, gateway_provider, gateway_transaction_no,
      amount, transaction_status, response_code, payment_log, idempotency_key,
      created_at, updated_at
    ) VALUES (
      v_payment_id, '9009_b2647c8e90a14b56d7f8091a2b3c4d5e', 'VNPAY', NULL,
      6021900, 'FAILED', '99',
      '{"vnp_Amount":"602190000","vnp_BankCode":"OCB","vnp_OrderInfo":"Thanh toan don hang ORD-RC-9009","vnp_ResponseCode":"99","vnp_TransactionNo":"0","vnp_TransactionStatus":"02","vnp_TxnRef":"9009_b2647c8e90a14b56d7f8091a2b3c4d5e"}',
      'seed-9009-attempt-1',
      CURRENT_TIMESTAMP - INTERVAL '1 day 11 hours 20 minutes',
      CURRENT_TIMESTAMP - INTERVAL '1 day 11 hours 17 minutes'
    );

    INSERT INTO payment_transactions (
      payment_id, transaction_reference, gateway_provider, gateway_transaction_no,
      amount, transaction_status, response_code, payment_log, idempotency_key,
      created_at, updated_at
    ) VALUES (
      v_payment_id, '9009_c3758d9fa1b24c67e8091a2b3c4d5e6f', 'VNPAY', NULL,
      6021900, 'PENDING', NULL,
      NULL,
      'seed-9009-attempt-2',
      CURRENT_TIMESTAMP - INTERVAL '1 day 11 hours 14 minutes',
      CURRENT_TIMESTAMP - INTERVAL '1 day 11 hours 14 minutes'
    );

    INSERT INTO payment_transactions (
      payment_id, transaction_reference, gateway_provider, gateway_transaction_no,
      amount, transaction_status, response_code, payment_log, idempotency_key,
      created_at, updated_at
    ) VALUES (
      v_payment_id, '9009_d4869e0ab2c34d78f91a2b3c4d5e6f70', 'VNPAY', '14828603',
      6021900, 'SUCCESS', '00',
      '{"vnp_Amount":"602190000","vnp_BankCode":"OCB","vnp_CardType":"ATM","vnp_OrderInfo":"Thanh toan don hang ORD-RC-9009","vnp_ResponseCode":"00","vnp_TransactionNo":"14828603","vnp_TransactionStatus":"00","vnp_TxnRef":"9009_d4869e0ab2c34d78f91a2b3c4d5e6f70"}',
      'seed-9009-attempt-3',
      CURRENT_TIMESTAMP - INTERVAL '1 day 11 hours 10 minutes',
      CURRENT_TIMESTAMP - INTERVAL '1 day 11 hours 5 minutes'
    ) RETURNING id INTO v_win_tx_id;

    UPDATE payments SET winning_transaction_id = v_win_tx_id WHERE id = v_payment_id;
  END IF;
END $$;
