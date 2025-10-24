--1. Veri Setini PostgreSQL Sunucusuna Bağlanarak Çekme

-- Önce tablo isimlerini alter table ile düzenleyelim

ALTER TABLE public.olist_customers_dataset RENAME TO customers;

SELECT * FROM customers c;

ALTER TABLE public.olist_order_items_dataset RENAME TO order_items;

SELECT * FROM order_items oi;

ALTER TABLE public.olist_orders_dataset  RENAME TO orders;

SELECT * FROM orders o;

ALTER TABLE public.olist_products_dataset  RENAME TO products;

SELECT * FROM products p;

-- 2. SQL Sorgularının Yazılması ve Analizler 

-- customers tablosunda fazla fieldları silelim 
ALTER TABLE customers 
DROP customer_zip_code_prefix;

-- order_items tablosunda fazladan fieldları silelim
ALTER TABLE order_items 
DROP order_item_id, DROP shipping_limit_date;

-- orders tablosundaki fazladan fieldları silelim 
ALTER TABLE orders 
DROP order_approved_at,
DROP order_delivered_carrier_date,
DROP order_estimated_delivery_date;

-- orders tablosunda order_purchase_timestamp ve order_delivered_customer_date fieldlarının type bilgisini değiştirelim 
ALTER TABLE orders
ALTER COLUMN order_delivered_customer_date TYPE TIMESTAMP
USING TO_TIMESTAMP(order_delivered_customer_date, 'YYYY-MM-DD HH24:MI:SS');

ALTER TABLE orders
ALTER COLUMN order_purchase_timestamp TYPE TIMESTAMP
USING TO_TIMESTAMP(order_purchase_timestamp, 'YYYY-MM-DD HH24:MI:SS');

-- products tablosundaki fazladan fieldları silelim 

ALTER TABLE products 
DROP product_name_lenght,
DROP product_description_lenght,
DROP product_photos_qty,
DROP product_weight_g,
DROP product_length_cm,
DROP product_height_cm,
DROP product_width_cm;

------------------------------------------------------------------------------------------------------------

-- Soru 1
-- Olist’in aylık toplam gelirini hesaplayın.

SELECT 
    DATE_TRUNC('month', o.order_purchase_timestamp) AS month,
    SUM(oi.price + oi.freight_value) AS total_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY month
ORDER BY month;

-- Soru 2
-- En çok satılan 10 ürün kategorisini bulun.  

SELECT 
    p.product_category_name,
    COUNT(*) AS total_orders,
    SUM(oi.price) AS total_sales
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY total_orders DESC
LIMIT 10;

-- Soru 3
-- Müşterileri toplam harcamalarına göre segmentlere ayırın (>1000 BRL = Premium, 500-1000 BRL = Regular, <500 BRL = Low). 

SELECT 
    c.customer_unique_id,
    c.customer_state,
    SUM(oi.price + oi.freight_value) AS total_spent,
    CASE
        WHEN SUM(oi.price + oi.freight_value) > 1000 THEN 'Premium'
        WHEN SUM(oi.price + oi.freight_value) BETWEEN 500 AND 1000 THEN 'Regular'
        ELSE 'Low'
    END AS customer_segment
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id, c.customer_state
ORDER BY total_spent DESC;

-- Soru 4
-- Her ürün kategorisi için ortalama sipariş değerini (AOV) hesaplayın. 

SELECT 
    p.product_category_name,
    AVG(oi.price + oi.freight_value) AS average_order_value
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
JOIN products p
    ON oi.product_id = p.product_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY average_order_value DESC;

-- Soru 5
-- Tekrar alım yapan müşterilerin sayısını ve toplam satışlara katkısını (%) hesaplayın. 

WITH customer_orders AS (
    SELECT 
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price + oi.freight_value) AS total_spent
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
total_revenue AS (
    SELECT SUM(total_spent) AS revenue
    FROM customer_orders
)
SELECT 
    COUNT(*) AS repeat_customers_count,
    SUM(co.total_spent) AS repeat_customers_revenue,
    ROUND(SUM(co.total_spent) * 100.0 / tr.revenue, 2) AS revenue_percentage
FROM customer_orders co
JOIN total_revenue tr
    ON TRUE
WHERE co.total_orders > 1;

-- customer_orders CTE → her müşterinin toplam sipariş sayısı ve harcaması

-- total_revenue CTE → tüm müşterilerden gelen toplam gelir

-- WHERE co.total_orders > 1 → tekrar alım yapan müşteriler

-- COUNT(*) → tekrar alım yapan müşteri sayısı

-- SUM(co.total_spent) → tekrar alım yapan müşterilerin toplam harcaması

-- revenue_percentage → toplam satışa katkı (%)



































































