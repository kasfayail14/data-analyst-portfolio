-- =====================================================================
-- PROJECT 1 - SQL (Supabase / PostgreSQL): TOKOPAEDI
-- Pertanyaan utama: apakah pertumbuhan 2024 nyata, atau hanya karena
--                   beberapa order besar?
-- =====================================================================
-- CARA PAKAI
--   1. Keenam tabel harus sudah terisi. Bila belum, jalankan dulu
--      create_tables.sql lalu impor CSV mentahnya (tidak disertakan di sini).
--   2. Blok query satu bagian, lalu jalankan. Kerjakan dari atas ke bawah.
--   3. Bagian B membuat 3 view. View tidak mengubah tabel aslinya.
--
-- ISTILAH
--   Order dibayar  : is_valid = 1
--   Order besar    : quantity >= 200 (order lain hanya berisi 1-5 unit)
--   Channel        : Website = web; App Store + Play Store = app;
--                    Offline Store = offline
-- =====================================================================


-- #####################################################################
-- BAGIAN A. CEK KUALITAS DATA
-- #####################################################################

-- @A1 Jumlah baris dan ID ganda. Hasil yang benar: id_ganda = 0.
SELECT 'order_detail' AS tabel, COUNT(*) AS baris, COUNT(*) - COUNT(DISTINCT order_id) AS id_ganda FROM order_detail
UNION ALL SELECT 'transaction_detail', COUNT(*), COUNT(*) - COUNT(DISTINCT transaction_id) FROM transaction_detail
UNION ALL SELECT 'product_detail',     COUNT(*), COUNT(*) - COUNT(DISTINCT sku_id)         FROM product_detail
UNION ALL SELECT 'customer_detail',    COUNT(*), COUNT(*) - COUNT(DISTINCT customer_id)    FROM customer_detail
UNION ALL SELECT 'payment_detail',     COUNT(*), COUNT(*) - COUNT(DISTINCT id)             FROM payment_detail;

-- @A2 Relasi antar tabel: berapa order yang tidak punya pasangan? Semua harus 0.
SELECT
    COUNT(*) FILTER (WHERE t.transaction_id IS NULL) AS tanpa_transaksi,
    COUNT(*) FILTER (WHERE p.sku_id         IS NULL) AS tanpa_produk,
    COUNT(*) FILTER (WHERE c.customer_id    IS NULL) AS tanpa_pelanggan,
    COUNT(*) FILTER (WHERE o.order_date::date < c.registration_date) AS order_sebelum_registrasi
FROM order_detail o
LEFT JOIN transaction_detail t USING (transaction_id)
LEFT JOIN product_detail p     ON p.sku_id = o.sku_id
LEFT JOIN customer_detail c    ON c.customer_id = o.customer_id;

-- @A3 Outlier quantity. Tidak ada order berisi 6-200 unit, jadi batas 200
--     memisahkan dua kelompok dengan jelas.
--     Keputusan: diberi label, TIDAK dihapus, karena bisa jadi pembelian grosir.
SELECT CASE WHEN quantity >= 200 THEN 'Order besar' ELSE 'Order biasa' END AS jenis_order,
       COUNT(*) AS jumlah_order, MIN(quantity) AS qty_min, MAX(quantity) AS qty_max
FROM order_detail
GROUP BY 1
ORDER BY 1;

-- @A4 Arti ketiga kolom status. is_gross selalu 1, jadi tidak dipakai.
SELECT is_gross, is_valid, is_net, COUNT(*) AS jumlah_order
FROM order_detail
GROUP BY 1, 2, 3
ORDER BY 1, 2, 3;

-- @A5 Mengapa total_paid 2024 lebih besar dari nilai yang benar-benar dibayar?
--     Tiga penyebab: order belum dibayar ikut dihitung, diskon produk tidak
--     dikurangi, dan diskon transaksi ditambahkan (seharusnya dikurangi).
WITH per_transaksi AS (
    SELECT transaction_id,
           SUM(before_discount) FILTER (WHERE is_valid = 0) AS belum_dibayar,
           SUM(discount_item)   FILTER (WHERE is_valid = 1) AS diskon_produk
    FROM order_detail
    GROUP BY transaction_id
)
SELECT ROUND(SUM(t.total_paid))               AS total_paid_asli,
       SUM(o.belum_dibayar)                   AS order_belum_dibayar_ikut_dihitung,
       SUM(o.diskon_produk)                   AS diskon_produk_tidak_dikurangi,
       ROUND(2 * SUM(t.transaction_discount)) AS diskon_transaksi_salah_tanda
FROM transaction_detail t
JOIN per_transaksi o USING (transaction_id)
WHERE t.total_paid > 0
  AND t.transaction_date >= '2024-01-01' AND t.transaction_date < '2025-01-01';

-- @A6 Event funnel organic 2024 yang isinya sama persis.
WITH e AS (
    SELECT channel_source, sku_id, funnel_date, status, order_id
    FROM funnel_detail_2024 WHERE event = 'Organic'
)
SELECT (SELECT COUNT(*) FROM e)                            AS event_tercatat,
       (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM e) d) AS event_unik,
       (SELECT COUNT(*) FROM e) - (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM e) d) AS event_berulang;


-- #####################################################################
-- BAGIAN B. DATA BERSIH UNTUK DATA STUDIO (3 view)
--   security_invoker = true: view tetap mengikuti aturan akses tabel asal,
--   jadi data tidak terbuka lewat API Supabase.
-- #####################################################################

-- @B1 Satu baris = satu order. Sumber halaman 1 dan 2.
--   total_paid tercatat per TRANSAKSI, sedangkan kategori ada per ORDER.
--   Nilainya dibagi ke tiap order secara proporsional supaya filter kategori
--   tetap berfungsi. Jumlah totalnya sama persis dengan tabel asal.
DROP VIEW IF EXISTS v_order_bersih;
CREATE VIEW v_order_bersih WITH (security_invoker = true) AS
WITH o AS (
    SELECT od.*,
           SUM(before_discount) OVER w                AS trx_before,
           SUM(after_discount)  OVER w                AS trx_after,
           SUM(after_discount * is_valid) OVER w      AS trx_after_dibayar
    FROM order_detail od
    WINDOW w AS (PARTITION BY transaction_id)
)
SELECT
    o.order_id,
    o.order_date::date                                   AS order_date,
    o.customer_id,
    c.customer_type,
    c.province,
    CASE WHEN o.channel_type = 'Website'                    THEN 'web'
         WHEN o.channel_type IN ('App Store', 'Play Store') THEN 'app'
         ELSE 'offline' END                              AS channel,
    o.channel_type,
    p.category,
    p.brand,
    p.product,
    p.sku_name,
    pay.payment_method,
    CASE WHEN o.quantity >= 200 THEN 'Order besar' ELSE 'Order biasa' END AS jenis_order,
    CASE WHEN o.is_valid = 0 THEN 'Belum dibayar'
         WHEN o.is_net   = 0 THEN 'Retur atau batal'
         ELSE 'Selesai' END                              AS status_order,
    o.quantity,
    o.after_discount                                     AS nilai_order,
    -- Kolom di bawah sudah 0 untuk order yang belum dibayar, jadi cukup di-SUM.
    o.is_valid                                           AS order_dibayar,
    o.quantity       * o.is_valid                        AS qty_dibayar,
    o.after_discount * o.is_valid                        AS revenue,
    (o.after_discount - p.cogs::bigint * o.quantity) * o.is_valid AS laba_kotor,
    CASE WHEN o.quantity < 200 THEN o.after_discount * o.is_valid ELSE 0 END AS revenue_order_biasa,
    ROUND(CASE WHEN t.total_paid = 0 THEN 0
               ELSE o.before_discount
                  + t.tax * o.after_discount / NULLIF(o.trx_after, 0)
                  + (t.shipping_cost + t.transaction_discount) * o.before_discount / NULLIF(o.trx_before, 0)
          END, 2)                                        AS total_paid_asli,
    ROUND(CASE WHEN o.is_valid = 0 THEN 0
               ELSE o.after_discount
                  + t.tax * o.after_discount / NULLIF(o.trx_after, 0)
                  + (t.shipping_cost - t.transaction_discount) * o.after_discount / NULLIF(o.trx_after_dibayar, 0)
          END, 2)                                        AS total_paid_koreksi
FROM o
JOIN transaction_detail t ON t.transaction_id = o.transaction_id
JOIN product_detail p     ON p.sku_id = o.sku_id
JOIN customer_detail c    ON c.customer_id = o.customer_id
JOIN payment_detail pay   ON pay.id = t.payment_method;

-- @B2 Funnel organic 2024 per bulan, channel, dan tahap. Sumber halaman 3.
DROP VIEW IF EXISTS v_funnel_organic_2024;
CREATE VIEW v_funnel_organic_2024 WITH (security_invoker = true) AS
WITH e AS (
    SELECT channel_source, sku_id, funnel_date, status, NULLIF(order_id, '') AS order_id,
           ROW_NUMBER() OVER (PARTITION BY channel_source, sku_id, funnel_date, status, order_id) AS ke
    FROM funnel_detail_2024
    WHERE event = 'Organic'
      AND funnel_date >= '2024-01-01' AND funnel_date < '2025-01-01'
)
SELECT DATE_TRUNC('month', funnel_date)::date AS bulan,
       channel_source,
       CASE status WHEN 'Click' THEN '1. Click' WHEN 'Viewed' THEN '2. Viewed'
                   WHEN 'Add to Cart' THEN '3. Add to Cart' ELSE '4. Purchase' END AS tahap,
       COUNT(*)                         AS event_tercatat,
       COUNT(*) FILTER (WHERE ke = 1)   AS event_unik,
       COUNT(DISTINCT order_id)         AS order_masuk
FROM e
GROUP BY 1, 2, 3;

-- @B3 Pelanggan yang mendaftar 2024 dan sudah membeli. Sumber halaman 3.
DROP VIEW IF EXISTS v_onboarding_2024;
CREATE VIEW v_onboarding_2024 WITH (security_invoker = true) AS
WITH pertama AS (
    SELECT customer_id, MIN(order_date)::date AS pembelian_pertama
    FROM order_detail WHERE is_valid = 1 GROUP BY customer_id
)
SELECT c.customer_id, c.registration_date, c.registration_channel, c.customer_type,
       f.pembelian_pertama,
       f.pembelian_pertama - c.registration_date AS hari_ke_pembelian,
       CASE WHEN f.pembelian_pertama - c.registration_date <= 30  THEN '1. 0-30 hari'
            WHEN f.pembelian_pertama - c.registration_date <= 60  THEN '2. 31-60 hari'
            WHEN f.pembelian_pertama - c.registration_date <= 90  THEN '3. 61-90 hari'
            ELSE '4. Lebih dari 90 hari' END     AS kelompok_waktu
FROM customer_detail c
JOIN pertama f USING (customer_id)
WHERE c.registration_date >= '2024-01-01' AND c.registration_date < '2025-01-01';

-- @B4 Uji: kedua angka harus sama (Rp23.302.112.728).
SELECT (SELECT ROUND(SUM(total_paid_asli)) FROM v_order_bersih
         WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01')   AS dari_view,
       (SELECT ROUND(SUM(total_paid)) FROM transaction_detail
         WHERE transaction_date >= '2024-01-01' AND transaction_date < '2025-01-01') AS dari_tabel_asal;


-- #####################################################################
-- BAGIAN C. JAWABAN LIMA SOAL BRIEF + SATU TAMBAHAN
-- #####################################################################

-- @C1 SOAL 1: total sales per bulan 2024 (total_paid asli dan koreksi)
SELECT TO_CHAR(order_date, 'YYYY-MM')   AS bulan,
       ROUND(SUM(total_paid_asli))      AS total_paid_asli,
       ROUND(SUM(total_paid_koreksi))   AS total_paid_koreksi,
       SUM(revenue)                     AS revenue,
       ROUND(100.0 * (1 - SUM(revenue_order_biasa) * 1.0 / SUM(revenue)), 1) AS pct_dari_order_besar
FROM v_order_bersih
WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01'
GROUP BY 1
ORDER BY 1;

-- @C2 SOAL 2: unit terjual per kategori per tahun, 2020-2024
--     Kolom terakhir membuang order besar: inilah kebutuhan stok rutin.
SELECT category,
       SUM(qty_dibayar) FILTER (WHERE EXTRACT(YEAR FROM order_date) = 2020) AS qty_2020,
       SUM(qty_dibayar) FILTER (WHERE EXTRACT(YEAR FROM order_date) = 2021) AS qty_2021,
       SUM(qty_dibayar) FILTER (WHERE EXTRACT(YEAR FROM order_date) = 2022) AS qty_2022,
       SUM(qty_dibayar) FILTER (WHERE EXTRACT(YEAR FROM order_date) = 2023) AS qty_2023,
       SUM(qty_dibayar) FILTER (WHERE EXTRACT(YEAR FROM order_date) = 2024) AS qty_2024,
       SUM(qty_dibayar) FILTER (WHERE EXTRACT(YEAR FROM order_date) = 2024
                                  AND jenis_order = 'Order biasa')          AS qty_2024_order_biasa
FROM v_order_bersih
GROUP BY category
ORDER BY qty_2024 DESC;

-- @C3A SOAL 3.1: jumlah order dan revenue per channel per bulan 2024
SELECT TO_CHAR(order_date, 'YYYY-MM') AS bulan, channel,
       COUNT(DISTINCT order_id)       AS total_orders,
       SUM(revenue)                   AS revenue
FROM v_order_bersih
WHERE order_dibayar = 1
  AND order_date >= '2024-01-01' AND order_date < '2025-01-01'
GROUP BY 1, 2
ORDER BY 1, 2;

-- @C3B SOAL 3.2: growth tiap bulan 2024 terhadap BULAN YANG SAMA di 2023
WITH r AS (
    SELECT EXTRACT(MONTH FROM order_date) AS bulan, channel,
           SUM(revenue) FILTER (WHERE EXTRACT(YEAR FROM order_date) = 2023) AS revenue_2023,
           SUM(revenue) FILTER (WHERE EXTRACT(YEAR FROM order_date) = 2024) AS revenue_2024
    FROM v_order_bersih
    GROUP BY 1, 2
)
SELECT bulan, channel, revenue_2023, revenue_2024,
       ROUND(100.0 * (revenue_2024 - revenue_2023) / NULLIF(revenue_2023, 0), 1) AS growth_pct
FROM r
ORDER BY 1, 2;

-- @C3C Ringkasan setahun: growth dengan dan tanpa order besar
SELECT COALESCE(channel, 'TOTAL') AS channel,
       SUM(revenue) FILTER (WHERE th = 2023) AS revenue_2023,
       SUM(revenue) FILTER (WHERE th = 2024) AS revenue_2024,
       ROUND(100.0 * SUM(revenue) FILTER (WHERE th = 2024)
                   / SUM(revenue) FILTER (WHERE th = 2023) - 100, 1) AS growth_pct,
       ROUND(100.0 * SUM(revenue_order_biasa) FILTER (WHERE th = 2024)
                   / SUM(revenue_order_biasa) FILTER (WHERE th = 2023) - 100, 1) AS growth_order_biasa_pct
FROM (SELECT *, EXTRACT(YEAR FROM order_date) AS th FROM v_order_bersih) x
GROUP BY ROLLUP (channel)
ORDER BY GROUPING(channel), channel;

-- @C4 SOAL 4: conversion organic 2024 per channel_source
--     Dibaca sebagai "order per 100 event", bukan persentase orang yang membeli:
--     data ini hanya memuat perjalanan yang berakhir dengan pembelian.
SELECT COALESCE(channel_source, 'TOTAL') AS channel_source,
       SUM(event_tercatat)               AS total_events,
       SUM(order_masuk)                  AS total_orders,
       ROUND(100.0 * SUM(order_masuk) / SUM(event_tercatat), 2) AS conversion_pct,
       ROUND(100.0 * SUM(order_masuk) / SUM(event_unik), 2)     AS conversion_event_unik_pct
FROM v_funnel_organic_2024
GROUP BY ROLLUP (channel_source)
ORDER BY GROUPING(channel_source), channel_source;

-- @C5A SOAL 5: pelanggan baru dan rata-rata hari ke pembelian pertama
SELECT TO_CHAR(registration_date, 'YYYY-MM') AS bulan_registrasi, registration_channel,
       COUNT(DISTINCT customer_id)           AS pelanggan_baru,
       ROUND(AVG(hari_ke_pembelian), 1)      AS rata_hari_ke_pembelian
FROM v_onboarding_2024
GROUP BY 1, 2
ORDER BY 1, 2;

-- @C5B Sebaran waktu ke pembelian pertama
SELECT kelompok_waktu, COUNT(*) AS pelanggan,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct
FROM v_onboarding_2024
GROUP BY 1
ORDER BY 1;

-- @C6 TAMBAHAN: nilai order 2024 menurut status (berapa yang hilang?)
SELECT status_order, COUNT(*) AS jumlah_order, SUM(nilai_order) AS nilai
FROM v_order_bersih
WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01'
GROUP BY 1
ORDER BY 3 DESC;


-- #####################################################################
-- BAGIAN D. EKSPOR
--   Ketiga CSV sudah disiapkan di folder data-studio, jadi langkah ini
--   opsional. Bila ingin mengekspor sendiri, jalankan satu per satu, lalu
--   unduh hasilnya sebagai CSV. Pastikan batas baris (LIMIT) di SQL Editor
--   tidak memotong hasil: v_order_bersih harus 22.812 baris.
-- #####################################################################
SELECT * FROM v_order_bersih        ORDER BY order_date, order_id;
SELECT * FROM v_funnel_organic_2024 ORDER BY bulan, channel_source, tahap;
SELECT * FROM v_onboarding_2024     ORDER BY registration_date, customer_id;
