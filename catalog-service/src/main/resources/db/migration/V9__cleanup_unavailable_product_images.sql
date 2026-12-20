-- Remove only known seed URLs that fail to load in the storefront.
-- V7 copied image 18's URL to image 17. Match either seed value, not admin edits.
WITH unavailable(image_id, product_id, old_url) AS (
    VALUES
        (4, 1, 'https://shopdunk.com/images/uploaded/iphone-15-xam-titan/dap-hop-iphone-15-titan-tu-nhien.jpg'),
        (7, 2, 'https://didongthongminh.vn/upload_images/images/products/xiaomi-mi/original/xiaomi-13-pro-2_1685956373_1_copy.jpg'),
        (14, 4, 'https://laptop88.vn/media/lib/08-03-2023/acer-nitro-5-5669.jpg'),
        (15, 4, 'https://laptop3mien.vn/wp-content/uploads/2023/06/Nitro-5-Eagle-AN515-57-54MV-3.jpg'),
        (17, 5, 'https://laptop88.vn/media/product/7543_528379232.jpg'),
        (17, 5, 'https://cdn.tgdd.vn/Products/Images/44/305745/asus-gaming-rog-strix-scar-17-g733pz-r9-ll980w-thumb-600x600.jpg'),
        (18, 5, 'https://cdn.tgdd.vn/Products/Images/44/305745/asus-gaming-rog-strix-scar-17-g733pz-r9-ll980w-thumb-600x600.jpg'),
        (20, 5, 'https://cdn.tgdd.vn/Files/2022/07/29/1451311/asus-ra-mat-laptop-gaming-rog-strix-scar-17-se-cau-hinh-sieu-khung-5.jpg'),
        (22, 6, 'https://phucngoc.vn/Data/images/laptop-dell-xps-13-plus-9320.jpg'),
        (27, 7, 'https://www.cnet.com/a/img/resize/eae3840288fe99145fa33596146ecb448eff6a1b/hub/2021/04/12/ec06344f-4113-4966-9b4f-8fdcd129869f/014-hp-spectre-x360-14.jpg?auto=webp&fit=crop&height=900&width=1200'),
        (35, 9, 'https://cdn.dienmaygiakhanh.com/Products/Images/57/216136/pin-sac-du-phong-polymer-10000mah-xiaomi-mi-18w-avatar-1-600x600.jpg'),
        (36, 9, 'https://miviemnam.vn/wp-content/uploads/2019/12/MIVIETNAM-PINSDPPLM13ZM-01.jpg'),
        (49, 14, 'https://shopdunk.com/images/thumbs/0005889_macbook-air-m2-mau-midnight_1600.jpeg'),
        (51, 14, 'https://shopdunk.com/images/uploaded/macbook-midnight.jpg'),
        (53, 15, 'https://media.croma.com/image/upload/v1740666346/Croma%20Assets/Communication/Mobiles/Images/304450_1_ostrdb.png'),
        (65, 19, 'https://macstores.vn/wp-content/uploads/2023/06/studio_display_1.jpg'),
        (66, 19, 'https://www.didongmy.com/vnt_upload/news/06_2023/apple-mac-studio-m2-ra-mat-didongmy.jpg'),
        (69, 20, 'https://laptopaz.vn/media/product/2196_2.jpg')
),
targets AS (
    SELECT i.id, i.product_id
    FROM image i
    JOIN unavailable u ON u.image_id = i.id
                      AND u.product_id = i.product_id
                      AND u.old_url = btrim(i.download_url)
)
DELETE FROM image i
USING targets t
WHERE i.id = t.id
  -- If the catalog has been edited, skip products with no other nonempty URL.
  AND EXISTS (
      SELECT 1
      FROM image remaining
      WHERE remaining.product_id = t.product_id
        AND btrim(remaining.download_url) <> ''
        AND NOT EXISTS (SELECT 1 FROM targets x WHERE x.id = remaining.id)
  );
