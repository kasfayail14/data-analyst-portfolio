-- Jalankan sekali sebelum mengimpor CSV.
CREATE TABLE customer_detail (customer_id text PRIMARY KEY, registration_date date, customer_type text, province text, registration_channel text);
CREATE TABLE product_detail (sku_id text PRIMARY KEY, category text, brand text, product text, variant text, sku_name text, price int, cogs int);
CREATE TABLE payment_detail (id text PRIMARY KEY, payment_method text);
CREATE TABLE transaction_detail (transaction_id text PRIMARY KEY, transaction_date timestamp, customer_id text, payment_method text, before_tax numeric, tax numeric, after_tax numeric, shipping_cost numeric, transaction_discount numeric, total_paid numeric);
CREATE TABLE order_detail (transaction_id text, order_id text PRIMARY KEY, order_date timestamp, customer_id text, channel_type text, sku_id text, quantity int, price int, before_discount bigint, discount_item bigint, after_discount bigint, is_gross int, is_valid int, is_net int);
CREATE TABLE funnel_detail_2024 (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, channel_source text, sku_id text, funnel_date timestamp, status text, event text, order_id text);

-- Tutup akses publik lewat API. Anda tetap bisa membaca tabel dari SQL Editor.
ALTER TABLE customer_detail ENABLE ROW LEVEL SECURITY;
ALTER TABLE product_detail ENABLE ROW LEVEL SECURITY;
ALTER TABLE payment_detail ENABLE ROW LEVEL SECURITY;
ALTER TABLE transaction_detail ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_detail ENABLE ROW LEVEL SECURITY;
ALTER TABLE funnel_detail_2024 ENABLE ROW LEVEL SECURITY;
