-- 1. Update variant prices so each configuration has a distinct, realistic price (VND)
UPDATE product_variant SET price = 34990000 WHERE id = 1;  -- iPhone 15 Pro Max 256GB
UPDATE product_variant SET price = 40990000 WHERE id = 2;  -- iPhone 15 Pro Max 512GB
UPDATE product_variant SET price = 46990000 WHERE id = 3;  -- iPhone 15 Pro Max 1TB

UPDATE product_variant SET price = 22990000 WHERE id = 4;  -- Xiaomi 13 Pro 256GB
UPDATE product_variant SET price = 25990000 WHERE id = 5;  -- Xiaomi 13 Pro 512GB

UPDATE product_variant SET price = 20990000 WHERE id = 6;  -- OPPO Find X5 Pro 256GB
UPDATE product_variant SET price = 23990000 WHERE id = 7;  -- OPPO Find X5 Pro 512GB

UPDATE product_variant SET price = 21990000 WHERE id = 8;  -- Acer Nitro 5 i5/8GB/512GB/RTX 3050
UPDATE product_variant SET price = 26990000 WHERE id = 9;  -- Acer Nitro 5 i7/16GB/1TB/RTX 3050Ti

UPDATE product_variant SET price = 79990000 WHERE id = 10; -- ASUS ROG Strix SCAR 17 R9/32GB/2TB/RTX 4090
UPDATE product_variant SET price = 64990000, stock = 5 WHERE id = 11; -- ASUS ROG Strix SCAR 17 R7/16GB/1TB/RTX 4080

UPDATE product_variant SET price = 32990000 WHERE id = 12; -- Dell XPS 13 i5/8GB/512GB
UPDATE product_variant SET price = 39990000 WHERE id = 13; -- Dell XPS 13 i7/16GB/1TB

-- Fix HP Spectre x360 14 price (was 3,799,000 VND - missing a zero)
UPDATE product_variant SET price = 42990000 WHERE id = 14; -- HP Spectre x360 14 i7/16GB/1TB
UPDATE product_variant SET price = 37990000 WHERE id = 15; -- HP Spectre x360 14 i5/8GB/512GB

UPDATE product_variant SET price = 1890000 WHERE id = 16;  -- Anker PowerCore III Elite 25600mAh
UPDATE product_variant SET price = 1599000 WHERE id = 17;  -- Anker PowerCore III Elite 19200mAh

UPDATE product_variant SET price = 699000 WHERE id = 18;   -- Xiaomi Mi Power Bank 3 20000mAh
UPDATE product_variant SET price = 449000 WHERE id = 19;   -- Xiaomi Mi Power Bank 3 10000mAh

UPDATE product_variant SET price = 27990000 WHERE id = 22; -- Galaxy Tab S8 Ultra 128GB
UPDATE product_variant SET price = 30990000 WHERE id = 23; -- Galaxy Tab S8 Ultra 256GB

UPDATE product_variant SET price = 30990000 WHERE id = 24; -- iPad Pro 12.9 M2 128GB
UPDATE product_variant SET price = 33990000 WHERE id = 25; -- iPad Pro 12.9 M2 256GB
UPDATE product_variant SET price = 39990000 WHERE id = 26; -- iPad Pro 12.9 M2 512GB

UPDATE product_variant SET price = 24990000 WHERE id = 27; -- MacBook Air M2 8GB/256GB
UPDATE product_variant SET price = 31990000 WHERE id = 28; -- MacBook Air M2 16GB/512GB
UPDATE product_variant SET price = 36990000 WHERE id = 29; -- MacBook Air M2 16GB/1TB

UPDATE product_variant SET price = 21990000 WHERE id = 30; -- OnePlus 12 12GB/256GB
UPDATE product_variant SET price = 24990000 WHERE id = 31; -- OnePlus 12 16GB/512GB

UPDATE product_variant SET price = 52990000 WHERE id = 32; -- Surface Laptop Studio 2 i7/16GB/512GB/RTX 4050
UPDATE product_variant SET price = 64990000 WHERE id = 33; -- Surface Laptop Studio 2 i7/32GB/1TB/RTX 4060

UPDATE product_variant SET price = 104990000 WHERE id = 36; -- Mac Studio M2 Ultra 32GB/1TB
UPDATE product_variant SET price = 124990000 WHERE id = 37; -- Mac Studio M2 Ultra 64GB/2TB
UPDATE product_variant SET price = 154990000 WHERE id = 38; -- Mac Studio M2 Ultra 128GB/4TB

UPDATE product_variant SET price = 38990000 WHERE id = 39; -- ROG Zephyrus G14 R9/16GB/1TB/RTX 4060
UPDATE product_variant SET price = 46990000 WHERE id = 40; -- ROG Zephyrus G14 R9/32GB/1TB/RTX 4070

UPDATE product_variant SET price = 4990000 WHERE id = 41;  -- Keychron Q1 Pro ANSI
UPDATE product_variant SET price = 5190000 WHERE id = 42;  -- Keychron Q1 Pro ISO

UPDATE product_variant SET price = 15990000 WHERE id = 43; -- PlayStation 5 Pro Digital Edition
UPDATE product_variant SET price = 18490000 WHERE id = 44; -- PlayStation 5 Pro Disc Edition

-- 2. Clean up broken / mismatched product data, attributes, and image URLs

-- Trim trailing spaces on all seeded image URLs
UPDATE image SET download_url = TRIM(download_url) WHERE download_url IS NOT NULL;

-- Fix Product 13 (iPad Pro 12.9 inch M2) images (previously duplicated AirPods Pro images)
UPDATE image
SET download_url = 'https://cdn2.cellphones.com.vn/insecure/rs:fill:0:358/q:90/plain/https://cellphones.com.vn/media/catalog/product/i/p/ipad-pro-2022-12-9-inch-m2.png',
    file_name = 'iPad Pro 12.9 M2 Image 1',
    file_type = 'png'
WHERE id = 46 AND product_id = 13;

UPDATE image
SET download_url = 'https://shopdunk.com/images/thumbs/0009725_ipad-pro-m2-129-inch-wifi-128gb_550.png',
    file_name = 'iPad Pro 12.9 M2 Image 2',
    file_type = 'png'
WHERE id = 47 AND product_id = 13;

UPDATE image
SET download_url = 'https://cdn.tgdd.vn/Products/Images/522/294105/ipad-pro-m2-12-9-inch-wifi-xam-thumb-600x600.jpg',
    file_name = 'iPad Pro 12.9 M2 Image 3',
    file_type = 'jpg'
WHERE id = 48 AND product_id = 13;

-- Fix Product 17 (UltraGear 34GN850-B) broken .jpg10-min.jpg URL
UPDATE image
SET download_url = 'https://m.media-amazon.com/images/I/612XqUdi6KL._AC_UF1000,1000_QL80_.jpg',
    file_name = 'UltraGear 34GN850-B Image 1',
    file_type = 'jpg'
WHERE id = 58 AND product_id = 17;

-- Normalize brand casing ('Asus' -> 'ASUS')
UPDATE product SET brand = 'ASUS' WHERE id = 20 AND brand = 'Asus';

-- Remove invalid placeholder battery_capacity attributes (value = '0' or '5')
DELETE FROM product_attribute
WHERE name = 'battery_capacity' AND value IN ('0', '5');

-- Clean up speculative wording on PlayStation 5 Pro (id = 22)
UPDATE product
SET detailed_review = 'PlayStation 5 Pro nâng cấp mạnh mẽ GPU hỗ trợ Ray Tracing nâng cao, công nghệ PlayStation Spectral Super Resolution (PSSR) và SSD 2TB siêu nhanh, mang lại trải nghiệm chơi game 4K mượt mà với tốc độ khung hình ổn định.'
WHERE id = 22;

UPDATE product_attribute
SET value = 'Cao 388 mm - Rộng 216 mm - Sâu 89 mm'
WHERE product_id = 22 AND name = 'dimension';

UPDATE product_attribute
SET value = '3.1 kg'
WHERE product_id = 22 AND name = 'weight';

-- 3. Seed additional sample products with multi-configuration pricing (sequence-safe for existing DBs)
WITH p AS (
  INSERT INTO product (title, description, detailed_review, brand, discount_percent, category_id, created_at)
  VALUES (
    'iPhone 16 Pro Max',
    'Flagship mới nhất của Apple với chip A18 Pro, màn hình 6.9 inch và nút Camera Control.',
    'iPhone 16 Pro Max sở hữu khung Titan cấp độ 5 bền bỉ, chip A18 Pro mạnh mẽ hỗ trợ Apple Intelligence và hệ thống camera Fusion 48MP quay video 4K 120fps Dolby Vision.',
    'Apple', 5, 8, CURRENT_TIMESTAMP
  )
  RETURNING id
),
v AS (
  INSERT INTO product_variant (product_id, sku, variant_name, price, stock, active)
  SELECT p.id, vals.sku, vals.variant_name, vals.price, vals.stock, true
  FROM p CROSS JOIN (VALUES
    ('KYRO-IP16PM-256', '256GB', 34990000, 20),
    ('KYRO-IP16PM-512', '512GB', 40990000, 12),
    ('KYRO-IP16PM-1TB', '1TB', 46990000, 8)
  ) AS vals(sku, variant_name, price, stock)
),
a AS (
  INSERT INTO product_attribute (product_id, name, value, unit)
  SELECT p.id, vals.name, vals.value, NULL
  FROM p CROSS JOIN (VALUES
    ('color', 'Titan Sa Mạc'),
    ('screen', '6.9 inch - Super Retina XDR 120Hz'),
    ('battery_type', '4685 mAh'),
    ('weight', '227 g')
  ) AS vals(name, value)
)
INSERT INTO image (download_url, file_name, file_type, product_id)
SELECT vals.url, vals.file_name, vals.file_type, p.id
FROM p CROSS JOIN (VALUES
  ('https://cdn2.cellphones.com.vn/insecure/rs:fill:0:358/q:90/plain/https://cellphones.com.vn/media/catalog/product/i/p/iphone-16-pro-max.png', 'iPhone 16 Pro Max Image 1', 'png'),
  ('https://cdn.tgdd.vn/Products/Images/42/329149/iphone-16-pro-max-sa-mac-thumb-1-600x600.jpg', 'iPhone 16 Pro Max Image 2', 'jpg')
) AS vals(url, file_name, file_type);

WITH p AS (
  INSERT INTO product (title, description, detailed_review, brand, discount_percent, category_id, created_at)
  VALUES (
    'Samsung Galaxy S24 Ultra',
    'Điện thoại cao cấp tích hợp Galaxy AI, bút S Pen, khung Titan và camera 200MP.',
    'Galaxy S24 Ultra trang bị vi xử lý Snapdragon 8 Gen 3 for Galaxy, màn hình Dynamic AMOLED 2X phẳng chống phản chiếu 6.8 inch và bộ tính năng Galaxy AI hỗ trợ công việc vượt trội.',
    'Samsung', 12, 7, CURRENT_TIMESTAMP
  )
  RETURNING id
),
v AS (
  INSERT INTO product_variant (product_id, sku, variant_name, price, stock, active)
  SELECT p.id, vals.sku, vals.variant_name, vals.price, vals.stock, true
  FROM p CROSS JOIN (VALUES
    ('KYRO-S24U-256', '12GB/256GB', 29990000, 18),
    ('KYRO-S24U-512', '12GB/512GB', 33990000, 12),
    ('KYRO-S24U-1TB', '12GB/1TB', 39990000, 6)
  ) AS vals(sku, variant_name, price, stock)
),
a AS (
  INSERT INTO product_attribute (product_id, name, value, unit)
  SELECT p.id, vals.name, vals.value, NULL
  FROM p CROSS JOIN (VALUES
    ('color', 'Xám Titan'),
    ('screen', '6.8 inch - Dynamic AMOLED 2X 120Hz'),
    ('battery_type', '5000 mAh'),
    ('weight', '232 g')
  ) AS vals(name, value)
)
INSERT INTO image (download_url, file_name, file_type, product_id)
SELECT vals.url, vals.file_name, vals.file_type, p.id
FROM p CROSS JOIN (VALUES
  ('https://cdn2.cellphones.com.vn/insecure/rs:fill:0:358/q:90/plain/https://cellphones.com.vn/media/catalog/product/s/s/ss-s24-ultra-xam-222.png', 'Galaxy S24 Ultra Image 1', 'png'),
  ('https://cdn.tgdd.vn/Products/Images/42/307174/samsung-galaxy-s24-ultra-grey-thumbnew-600x600.jpg', 'Galaxy S24 Ultra Image 2', 'jpg')
) AS vals(url, file_name, file_type);

WITH p AS (
  INSERT INTO product (title, description, detailed_review, brand, discount_percent, category_id, created_at)
  VALUES (
    'MacBook Pro 14 inch M3',
    'Laptop chuyên nghiệp với chip Apple M3 series, màn hình Liquid Retina XDR 120Hz và pin đến 22 giờ.',
    'MacBook Pro 14 inch mang lại hiệu năng xử lý đồ họa và lập trình vượt trội với kiến trúc GPU hỗ trợ Ray Tracing phần cứng, màn hình Mini-LED siêu sáng và hệ thống 6 loa chất lượng phòng thu.',
    'Apple', 7, 11, CURRENT_TIMESTAMP
  )
  RETURNING id
),
v AS (
  INSERT INTO product_variant (product_id, sku, variant_name, price, stock, active)
  SELECT p.id, vals.sku, vals.variant_name, vals.price, vals.stock, true
  FROM p CROSS JOIN (VALUES
    ('KYRO-MBP14-M3-8-512', 'M3 / 8GB / 512GB', 39990000, 15),
    ('KYRO-MBP14-M3-16-512', 'M3 / 16GB / 512GB', 44990000, 10),
    ('KYRO-MBP14-M3P-18-1TB', 'M3 Pro / 18GB / 1TB', 54990000, 6)
  ) AS vals(sku, variant_name, price, stock)
),
a AS (
  INSERT INTO product_attribute (product_id, name, value, unit)
  SELECT p.id, vals.name, vals.value, NULL
  FROM p CROSS JOIN (VALUES
    ('color', 'Space Black'),
    ('screen', '14.2 inch - Liquid Retina XDR 120Hz'),
    ('battery_type', '70 Wh'),
    ('weight', '1.55 kg')
  ) AS vals(name, value)
)
INSERT INTO image (download_url, file_name, file_type, product_id)
SELECT vals.url, vals.file_name, vals.file_type, p.id
FROM p CROSS JOIN (VALUES
  ('https://cdn2.cellphones.com.vn/insecure/rs:fill:0:358/q:90/plain/https://cellphones.com.vn/media/catalog/product/m/a/macbook-pro-14-inch-m3-2023_1_.png', 'MacBook Pro 14 M3 Image 1', 'png'),
  ('https://cdn.tgdd.vn/Products/Images/44/318225/apple-macbook-pro-14-inch-m3-2023-xam-thumb-600x600.jpg', 'MacBook Pro 14 M3 Image 2', 'jpg')
) AS vals(url, file_name, file_type);

WITH p AS (
  INSERT INTO product (title, description, detailed_review, brand, discount_percent, category_id, created_at)
  VALUES (
    'Laptop Dell XPS 15 9530',
    'Laptop sáng tạo nội dung cao cấp với màn hình OLED 3.5K sắc nét và GPU NVIDIA RTX 40 Series.',
    'Dell XPS 15 9530 kết hợp thiết kế nhôm CNC tinh xảo, màn hình InfinityEdge chuẩn màu 100% DCI-P3 cùng sức mạnh xử lý Intel Core thế hệ 13 và đồ họa RTX 40 Series.',
    'Dell', 10, 14, CURRENT_TIMESTAMP
  )
  RETURNING id
),
v AS (
  INSERT INTO product_variant (product_id, sku, variant_name, price, stock, active)
  SELECT p.id, vals.sku, vals.variant_name, vals.price, vals.stock, true
  FROM p CROSS JOIN (VALUES
    ('KYRO-XPS15-I7-4050', 'i7-13700H / 16GB / 512GB / RTX 4050', 48990000, 10),
    ('KYRO-XPS15-I9-4070', 'i9-13900H / 32GB / 1TB / RTX 4070', 62990000, 5)
  ) AS vals(sku, variant_name, price, stock)
),
a AS (
  INSERT INTO product_attribute (product_id, name, value, unit)
  SELECT p.id, vals.name, vals.value, NULL
  FROM p CROSS JOIN (VALUES
    ('color', 'Bạc Platinum'),
    ('screen', '15.6 inch - OLED 3.5K cảm ứng'),
    ('battery_type', '86 Wh'),
    ('weight', '1.92 kg')
  ) AS vals(name, value)
)
INSERT INTO image (download_url, file_name, file_type, product_id)
SELECT vals.url, vals.file_name, vals.file_type, p.id
FROM p CROSS JOIN (VALUES
  ('https://cdn2.cellphones.com.vn/insecure/rs:fill:0:358/q:90/plain/https://cellphones.com.vn/media/catalog/product/l/a/laptop-dell-xps-15-9530.png', 'Dell XPS 15 9530 Image 1', 'png'),
  ('https://i.dell.com/is/image/DellContent/content/dam/ss2/product-images/dell-client-products/notebooks/xps-notebooks/xps-15-9530/media-gallery/black/notebook-xps-15-9530-t-black-gallery-1.psd?fmt=png-alpha&pscan=auto&scl=1&hei=402&wid=654&qlt=100,1&resMode=sharp2&size=654,402&chrss=full', 'Dell XPS 15 9530 Image 2', 'png')
) AS vals(url, file_name, file_type);

WITH p AS (
  INSERT INTO product (title, description, detailed_review, brand, discount_percent, category_id, created_at)
  VALUES (
    'Samsung Galaxy Tab S9 Ultra',
    'Máy tính bảng Android cao cấp kháng nước IP68, màn hình 14.6 inch Dynamic AMOLED 2X kèm bút S Pen.',
    'Galaxy Tab S9 Ultra là công cụ làm việc và giải trí đỉnh cao với chip Snapdragon 8 Gen 2 for Galaxy, chế độ Samsung DeX linh hoạt và khả năng kháng bụi nước chuẩn IP68.',
    'Samsung', 10, 20, CURRENT_TIMESTAMP
  )
  RETURNING id
),
v AS (
  INSERT INTO product_variant (product_id, sku, variant_name, price, stock, active)
  SELECT p.id, vals.sku, vals.variant_name, vals.price, vals.stock, true
  FROM p CROSS JOIN (VALUES
    ('KYRO-TABS9U-256-WIFI', '12GB/256GB (Wi-Fi)', 27990000, 14),
    ('KYRO-TABS9U-512-WIFI', '12GB/512GB (Wi-Fi)', 31990000, 9),
    ('KYRO-TABS9U-1TB-5G', '16GB/1TB (5G)', 38990000, 4)
  ) AS vals(sku, variant_name, price, stock)
),
a AS (
  INSERT INTO product_attribute (product_id, name, value, unit)
  SELECT p.id, vals.name, vals.value, NULL
  FROM p CROSS JOIN (VALUES
    ('color', 'Xám Graphite'),
    ('screen', '14.6 inch - Dynamic AMOLED 2X 120Hz'),
    ('battery_type', '11200 mAh'),
    ('weight', '732 g')
  ) AS vals(name, value)
)
INSERT INTO image (download_url, file_name, file_type, product_id)
SELECT vals.url, vals.file_name, vals.file_type, p.id
FROM p CROSS JOIN (VALUES
  ('https://cdn2.cellphones.com.vn/insecure/rs:fill:0:358/q:90/plain/https://cellphones.com.vn/media/catalog/product/s/a/samsung-galaxy-tab-s9-ultra_1.png', 'Galaxy Tab S9 Ultra Image 1', 'png'),
  ('https://cdn.tgdd.vn/Products/Images/522/310150/samsung-galaxy-tab-s9-ultra-xam-thumb-600x600.jpg', 'Galaxy Tab S9 Ultra Image 2', 'jpg')
) AS vals(url, file_name, file_type);

WITH p AS (
  INSERT INTO product (title, description, detailed_review, brand, discount_percent, category_id, created_at)
  VALUES (
    'Màn hình Dell UltraSharp U2723QE',
    'Màn hình 4K IPS Black độ tương phản 2000:1, chuẩn màu 98% DCI-P3 tích hợp USB-C Hub 90W.',
    'Dell UltraSharp dòng IPS Black mang đến sắc đen sâu ấn tượng, độ chính xác màu cao cho thiết kế đồ họa và khả năng kết nối một cáp USB-C sạc ngược 90W tiện lợi.',
    'Dell', 8, 24, CURRENT_TIMESTAMP
  )
  RETURNING id
),
v AS (
  INSERT INTO product_variant (product_id, sku, variant_name, price, stock, active)
  SELECT p.id, vals.sku, vals.variant_name, vals.price, vals.stock, true
  FROM p CROSS JOIN (VALUES
    ('KYRO-DELL-U2723QE-27', '27 inch 4K IPS Black', 14490000, 16),
    ('KYRO-DELL-U3223QE-32', '32 inch 4K IPS Black (U3223QE)', 21990000, 8)
  ) AS vals(sku, variant_name, price, stock)
),
a AS (
  INSERT INTO product_attribute (product_id, name, value, unit)
  SELECT p.id, vals.name, vals.value, NULL
  FROM p CROSS JOIN (VALUES
    ('color', 'Bạc / Đen'),
    ('screen', '4K UHD (3840 x 2160) - IPS Black 60Hz'),
    ('ports', 'USB-C PD 90W, HDMI, DisplayPort, RJ45'),
    ('weight', '6.64 kg')
  ) AS vals(name, value)
)
INSERT INTO image (download_url, file_name, file_type, product_id)
SELECT vals.url, vals.file_name, vals.file_type, p.id
FROM p CROSS JOIN (VALUES
  ('https://i.dell.com/is/image/DellContent/content/dam/ss2/product-images/dell-client-products/peripherals/monitors/u-series/u2723qe/media-gallery/monitor-u2723qe-gallery-1.psd?fmt=png-alpha&pscan=auto&scl=1&hei=402&wid=575&qlt=100,1&resMode=sharp2&size=575,402&chrss=full', 'Dell UltraSharp U2723QE Image 1', 'png'),
  ('https://cdn2.cellphones.com.vn/insecure/rs:fill:0:358/q:90/plain/https://cellphones.com.vn/media/catalog/product/m/a/man-hinh-dell-ultrasharp-u2723qe-27-inch.png', 'Dell UltraSharp U2723QE Image 2', 'png')
) AS vals(url, file_name, file_type);
