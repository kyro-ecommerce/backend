-- Fix broken primary image on Product 5 (Laptop ASUS ROG Strix SCAR 17)
-- Old URL (laptop88.vn) fails to load and falls back to Placeholder2.png
UPDATE image
SET download_url = 'https://cdn.tgdd.vn/Products/Images/44/305745/asus-gaming-rog-strix-scar-17-g733pz-r9-ll980w-thumb-600x600.jpg',
    file_name = 'ASUS ROG Strix SCAR 17 Image 1',
    file_type = 'jpg'
WHERE id = 17 AND product_id = 5;

-- Fix broken i.dell.com PSD image on Màn hình Dell UltraSharp U2723QE
UPDATE image
SET download_url = 'https://cdn2.cellphones.com.vn/insecure/rs:fill:0:358/q:90/plain/https://cellphones.com.vn/media/catalog/product/m/a/man-hinh-dell-ultrasharp-u2723qe-27-inch.png',
    file_name = 'Dell UltraSharp U2723QE Image 1',
    file_type = 'png'
WHERE product_id = (SELECT id FROM product WHERE title = 'Màn hình Dell UltraSharp U2723QE' ORDER BY id DESC LIMIT 1)
  AND download_url LIKE '%i.dell.com%';
