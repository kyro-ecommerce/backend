-- Replace broken external CDN URLs on Màn hình Dell UltraSharp U2723QE with local public asset
UPDATE image
SET download_url = '/products/dell-u2723qe.jpg',
    file_name = 'Dell UltraSharp U2723QE',
    file_type = 'jpg'
WHERE product_id = (SELECT id FROM product WHERE title = 'Màn hình Dell UltraSharp U2723QE' ORDER BY id DESC LIMIT 1);
