-- Seed matching orders (IDs 9001..9009) for the VNPay reconciliation cases seeded in
-- payment-service V5__seed_payment_reconciliation_cases.sql so Admin Order List and
-- Payment Reconciliation Queue stay cross-linked with consistent amounts, statuses, and badges.

DO $$
DECLARE
  v_addr_id BIGINT;
BEGIN
  IF current_schema() <> 'public' THEN
    RETURN;
  END IF;

  -- =========================================================================
  -- 9001: MULTIPLE_SUCCESSFUL_CHARGES - iPhone 15 Pro Max (256GB)
  -- =========================================================================
  IF NOT EXISTS (SELECT 1 FROM orders WHERE id = 9001 OR order_code = 'ORD-RC-9001') THEN
    INSERT INTO order_address (full_name, province, district, ward, street, note, phone_number)
    VALUES ('Nguyễn Minh Khang', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', '45 Lê Lợi', 'Giao giờ hành chính', '0911223344')
    RETURNING id INTO v_addr_id;

    INSERT INTO orders (
      id, order_code, user_id, user_email, order_date, order_status,
      original_price, discount, total_discounted_price, total_items,
      payment_method, payment_status, order_address_id,
      stock_reserved, payment_event_version, payment_review_required,
      created_at, updated_at
    ) VALUES (
      9001, 'ORD-RC-9001', 2, 'customer1@example.com',
      CURRENT_TIMESTAMP - INTERVAL '2 hours 20 minutes', 'CONFIRMED',
      34990000, 2099400, 32890600, 1,
      'VNPAY', 'COMPLETED', v_addr_id,
      true, 2, true,
      CURRENT_TIMESTAMP - INTERVAL '2 hours 20 minutes',
      CURRENT_TIMESTAMP - INTERVAL '2 hours 14 minutes'
    );

    INSERT INTO order_item (
      order_id, product_id, variant_id, sku, product_name, variant_name,
      price, discount_percent, discounted_price, quantity, product_image_url
    ) VALUES (
      9001, 1, 1, 'KYRO-P1-V1', 'iPhone 15 Pro Max', '256GB',
      34990000, 6, 32890600, 1, NULL
    );
  END IF;

  -- =========================================================================
  -- 9002: MULTIPLE_SUCCESSFUL_CHARGES - MacBook Air M2 (16GB/512GB)
  -- =========================================================================
  IF NOT EXISTS (SELECT 1 FROM orders WHERE id = 9002 OR order_code = 'ORD-RC-9002') THEN
    INSERT INTO order_address (full_name, province, district, ward, street, note, phone_number)
    VALUES ('Trần Thị Thu Hà', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng', '108 Xuân Thủy', 'Gọi trước khi giao', '0922334455')
    RETURNING id INTO v_addr_id;

    INSERT INTO orders (
      id, order_code, user_id, user_email, order_date, order_status,
      original_price, discount, total_discounted_price, total_items,
      payment_method, payment_status, order_address_id,
      stock_reserved, payment_event_version, payment_review_required,
      created_at, updated_at
    ) VALUES (
      9002, 'ORD-RC-9002', 3, 'customer2@example.com',
      CURRENT_TIMESTAMP - INTERVAL '5 hours 50 minutes', 'CONFIRMED',
      31990000, 1919400, 30070600, 1,
      'VNPAY', 'COMPLETED', v_addr_id,
      true, 2, true,
      CURRENT_TIMESTAMP - INTERVAL '5 hours 50 minutes',
      CURRENT_TIMESTAMP - INTERVAL '5 hours 38 minutes'
    );

    INSERT INTO order_item (
      order_id, product_id, variant_id, sku, product_name, variant_name,
      price, discount_percent, discounted_price, quantity, product_image_url
    ) VALUES (
      9002, 14, 28, 'KYRO-P14-V28', 'MacBook Air M2', '16GB/512GB',
      31990000, 6, 30070600, 1, NULL
    );
  END IF;

  -- =========================================================================
  -- 9003: MULTIPLE_SUCCESSFUL_CHARGES - PlayStation 5 Pro (Disc Edition)
  -- =========================================================================
  IF NOT EXISTS (SELECT 1 FROM orders WHERE id = 9003 OR order_code = 'ORD-RC-9003') THEN
    INSERT INTO order_address (full_name, province, district, ward, street, note, phone_number)
    VALUES ('Lê Hoàng Nam', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', '22 Bạch Đằng', '', '0933445566')
    RETURNING id INTO v_addr_id;

    INSERT INTO orders (
      id, order_code, user_id, user_email, order_date, order_status,
      original_price, discount, total_discounted_price, total_items,
      payment_method, payment_status, order_address_id,
      stock_reserved, payment_event_version, payment_review_required,
      created_at, updated_at
    ) VALUES (
      9003, 'ORD-RC-9003', 4, 'customer3@example.com',
      CURRENT_TIMESTAMP - INTERVAL '1 day 3 hours 25 minutes', 'SHIPPED',
      18490000, 1109400, 17380600, 1,
      'VNPAY', 'COMPLETED', v_addr_id,
      true, 2, true,
      CURRENT_TIMESTAMP - INTERVAL '1 day 3 hours 25 minutes',
      CURRENT_TIMESTAMP - INTERVAL '1 day 3 hours 5 minutes'
    );

    INSERT INTO order_item (
      order_id, product_id, variant_id, sku, product_name, variant_name,
      price, discount_percent, discounted_price, quantity, product_image_url
    ) VALUES (
      9003, 22, 44, 'KYRO-P22-V44', 'Playstation 5 Pro', 'Disc Edition',
      18490000, 6, 17380600, 1, NULL
    );
  END IF;

  -- =========================================================================
  -- 9004: SUCCESS_AFTER_ORDER_CANCELLED - ROG Zephyrus G14
  -- =========================================================================
  IF NOT EXISTS (SELECT 1 FROM orders WHERE id = 9004 OR order_code = 'ORD-RC-9004') THEN
    INSERT INTO order_address (full_name, province, district, ward, street, note, phone_number)
    VALUES ('Phạm Quốc Bảo', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', '88 Nguyễn Văn Linh', 'Đơn quá hạn 15 phút', '0944556677')
    RETURNING id INTO v_addr_id;

    INSERT INTO orders (
      id, order_code, user_id, user_email, order_date, order_status,
      original_price, discount, total_discounted_price, total_items,
      payment_method, payment_status, order_address_id,
      stock_reserved, expires_at, payment_event_version, payment_review_required,
      created_at, updated_at
    ) VALUES (
      9004, 'ORD-RC-9004', 5, 'customer4@example.com',
      CURRENT_TIMESTAMP - INTERVAL '3 hours 24 minutes', 'CANCELLED',
      38990000, 3899000, 35091000, 1,
      'VNPAY', 'COMPLETED', v_addr_id,
      false, CURRENT_TIMESTAMP - INTERVAL '3 hours 9 minutes', 1, true,
      CURRENT_TIMESTAMP - INTERVAL '3 hours 24 minutes',
      CURRENT_TIMESTAMP - INTERVAL '3 hours 5 minutes'
    );

    INSERT INTO order_item (
      order_id, product_id, variant_id, sku, product_name, variant_name,
      price, discount_percent, discounted_price, quantity, product_image_url
    ) VALUES (
      9004, 20, 39, 'KYRO-P20-V39', 'ROG Zephyrus G14', 'Ryzen 9/16GB/1TB/RTX 4060',
      38990000, 10, 35091000, 1, NULL
    );
  END IF;

  -- =========================================================================
  -- 9005: SUCCESS_AFTER_ORDER_CANCELLED - iPad Pro 12.9 inch (M2, 2022)
  -- =========================================================================
  IF NOT EXISTS (SELECT 1 FROM orders WHERE id = 9005 OR order_code = 'ORD-RC-9005') THEN
    INSERT INTO order_address (full_name, province, district, ward, street, note, phone_number)
    VALUES ('Võ Thảo Vy', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', '720A Điện Biên Phủ', '', '0955667788')
    RETURNING id INTO v_addr_id;

    INSERT INTO orders (
      id, order_code, user_id, user_email, order_date, order_status,
      original_price, discount, total_discounted_price, total_items,
      payment_method, payment_status, order_address_id,
      stock_reserved, expires_at, payment_event_version, payment_review_required,
      created_at, updated_at
    ) VALUES (
      9005, 'ORD-RC-9005', 6, 'customer5@example.com',
      CURRENT_TIMESTAMP - INTERVAL '18 hours 32 minutes', 'CANCELLED',
      33990000, 3399000, 30591000, 1,
      'VNPAY', 'COMPLETED', v_addr_id,
      false, CURRENT_TIMESTAMP - INTERVAL '18 hours 17 minutes', 1, true,
      CURRENT_TIMESTAMP - INTERVAL '18 hours 32 minutes',
      CURRENT_TIMESTAMP - INTERVAL '18 hours 12 minutes'
    );

    INSERT INTO order_item (
      order_id, product_id, variant_id, sku, product_name, variant_name,
      price, discount_percent, discounted_price, quantity, product_image_url
    ) VALUES (
      9005, 13, 25, 'KYRO-P13-V25', 'iPad Pro 12.9 inch (M2, 2022)', '256GB',
      33990000, 10, 30591000, 1, NULL
    );
  END IF;

  -- =========================================================================
  -- 9006: SUCCESS_AFTER_ORDER_CANCELLED - Sony WH-1000XM5 + MX Master 3S
  -- =========================================================================
  IF NOT EXISTS (SELECT 1 FROM orders WHERE id = 9006 OR order_code = 'ORD-RC-9006') THEN
    INSERT INTO order_address (full_name, province, district, ward, street, note, phone_number)
    VALUES ('Đặng Gia Huy', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Hạ', '54 Huỳnh Thúc Kháng', '', '0966778899')
    RETURNING id INTO v_addr_id;

    INSERT INTO orders (
      id, order_code, user_id, user_email, order_date, order_status,
      original_price, discount, total_discounted_price, total_items,
      payment_method, payment_status, order_address_id,
      stock_reserved, expires_at, payment_event_version, payment_review_required,
      created_at, updated_at
    ) VALUES (
      9006, 'ORD-RC-9006', 7, 'customer6@example.com',
      CURRENT_TIMESTAMP - INTERVAL '2 days 4 hours 30 minutes', 'CANCELLED',
      11780000, 1835200, 9944800, 2,
      'VNPAY', 'COMPLETED', v_addr_id,
      false, CURRENT_TIMESTAMP - INTERVAL '2 days 4 hours 15 minutes', 1, true,
      CURRENT_TIMESTAMP - INTERVAL '2 days 4 hours 30 minutes',
      CURRENT_TIMESTAMP - INTERVAL '2 days 4 hours 10 minutes'
    );

    INSERT INTO order_item (
      order_id, product_id, variant_id, sku, product_name, variant_name,
      price, discount_percent, discounted_price, quantity, product_image_url
    ) VALUES
      (9006, 10, 20, 'KYRO-P10-V20', 'Tai nghe Sony WH-1000XM5', 'Một cỡ', 8990000, 17, 7461700, 1, NULL),
      (9006, 18, 35, 'KYRO-P18-V35', 'MX Master 3S', 'Standard', 2790000, 11, 2483100, 1, NULL);
  END IF;

  -- =========================================================================
  -- 9007: ORDER_STATE_UNVERIFIED - Laptop Dell XPS 13 (i7/16GB/1TB SSD)
  -- =========================================================================
  IF NOT EXISTS (SELECT 1 FROM orders WHERE id = 9007 OR order_code = 'ORD-RC-9007') THEN
    INSERT INTO order_address (full_name, province, district, ward, street, note, phone_number)
    VALUES ('Bùi Anh Tuấn', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', '192 Nam Kỳ Khởi Nghĩa', 'Kiểm tra trạng thái đồng bộ', '0977889900')
    RETURNING id INTO v_addr_id;

    INSERT INTO orders (
      id, order_code, user_id, user_email, order_date, order_status,
      original_price, discount, total_discounted_price, total_items,
      payment_method, payment_status, order_address_id,
      stock_reserved, expires_at, payment_event_version, payment_review_required,
      created_at, updated_at
    ) VALUES (
      9007, 'ORD-RC-9007', 8, 'customer@gmail.com',
      CURRENT_TIMESTAMP - INTERVAL '1 hour 25 minutes', 'PENDING',
      39990000, 3599100, 36390900, 1,
      'VNPAY', 'COMPLETED', v_addr_id,
      true, CURRENT_TIMESTAMP - INTERVAL '1 hour 10 minutes', 1, true,
      CURRENT_TIMESTAMP - INTERVAL '1 hour 25 minutes',
      CURRENT_TIMESTAMP - INTERVAL '1 hour 20 minutes'
    );

    INSERT INTO order_item (
      order_id, product_id, variant_id, sku, product_name, variant_name,
      price, discount_percent, discounted_price, quantity, product_image_url
    ) VALUES (
      9007, 6, 13, 'KYRO-P6-V13', 'Laptop Dell XPS 13', 'i7/16GB/1TB SSD',
      39990000, 9, 36390900, 1, NULL
    );
  END IF;

  -- =========================================================================
  -- 9008: ORDER_STATE_UNVERIFIED - LG UltraGear 34GN850-B
  -- =========================================================================
  IF NOT EXISTS (SELECT 1 FROM orders WHERE id = 9008 OR order_code = 'ORD-RC-9008') THEN
    INSERT INTO order_address (full_name, province, district, ward, street, note, phone_number)
    VALUES ('Hoàng Đức Anh', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', '15 Tạ Quang Bửu', '', '0988990011')
    RETURNING id INTO v_addr_id;

    INSERT INTO orders (
      id, order_code, user_id, user_email, order_date, order_status,
      original_price, discount, total_discounted_price, total_items,
      payment_method, payment_status, order_address_id,
      stock_reserved, payment_event_version, payment_review_required,
      created_at, updated_at
    ) VALUES (
      9008, 'ORD-RC-9008', 9, 'customer7@example.com',
      CURRENT_TIMESTAMP - INTERVAL '9 hours 45 minutes', 'CONFIRMED',
      21990000, 1979100, 20010900, 1,
      'VNPAY', 'COMPLETED', v_addr_id,
      true, 1, true,
      CURRENT_TIMESTAMP - INTERVAL '9 hours 45 minutes',
      CURRENT_TIMESTAMP - INTERVAL '9 hours 35 minutes'
    );

    INSERT INTO order_item (
      order_id, product_id, variant_id, sku, product_name, variant_name,
      price, discount_percent, discounted_price, quantity, product_image_url
    ) VALUES (
      9008, 17, 34, 'KYRO-P17-V34', 'UltraGear 34GN850-B', '34-inch',
      21990000, 9, 20010900, 1, NULL
    );
  END IF;

  -- =========================================================================
  -- 9009: ORDER_STATE_UNVERIFIED - Keychron Q1 Pro + Anker PowerCore III Elite
  -- =========================================================================
  IF NOT EXISTS (SELECT 1 FROM orders WHERE id = 9009 OR order_code = 'ORD-RC-9009') THEN
    INSERT INTO order_address (full_name, province, district, ward, street, note, phone_number)
    VALUES ('Đỗ Phương Linh', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Tân An', '30 Hai Bà Trưng', '', '0909112233')
    RETURNING id INTO v_addr_id;

    INSERT INTO orders (
      id, order_code, user_id, user_email, order_date, order_status,
      original_price, discount, total_discounted_price, total_items,
      payment_method, payment_status, order_address_id,
      stock_reserved, expires_at, payment_event_version, payment_review_required,
      created_at, updated_at
    ) VALUES (
      9009, 'ORD-RC-9009', 2, 'customer1@example.com',
      CURRENT_TIMESTAMP - INTERVAL '1 day 11 hours 20 minutes', 'PENDING',
      6880000, 858100, 6021900, 2,
      'VNPAY', 'COMPLETED', v_addr_id,
      true, CURRENT_TIMESTAMP - INTERVAL '1 day 11 hours 5 minutes', 1, true,
      CURRENT_TIMESTAMP - INTERVAL '1 day 11 hours 20 minutes',
      CURRENT_TIMESTAMP - INTERVAL '1 day 11 hours 5 minutes'
    );

    INSERT INTO order_item (
      order_id, product_id, variant_id, sku, product_name, variant_name,
      price, discount_percent, discounted_price, quantity, product_image_url
    ) VALUES
      (9009, 21, 41, 'KYRO-P21-V41', 'Q1 Pro', 'ANSI', 4990000, 10, 4491000, 1, NULL),
      (9009, 8, 16, 'KYRO-P8-V16', 'Sạc dự phòng Anker PowerCore III Elite', '25600mAh', 1890000, 19, 1530900, 1, NULL);
  END IF;
END $$;
