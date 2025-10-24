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
DROP shipping_limit_date;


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
    EXTRACT(YEAR FROM o.order_purchase_timestamp) AS order_year,
    EXTRACT(MONTH FROM o.order_purchase_timestamp) AS order_month,
    SUM(oi.price + oi.freight_value) AS total_revenue
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY order_year, order_month
ORDER BY order_year, order_month;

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

-- Oğuz hocam kod
--order item id ile neden çarptık
SELECT
	p.product_category_name,
	COUNT(oi.order_item_id) AS total_ordered_items,
	ROUND(SUM(oi.price * oi.order_item_id)::NUMERIC,2) AS total_price
FROM order_items oi 
JOIN products p ON p.product_id = oi.product_id 
JOIN orders o ON o.order_id = oi.order_id 
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY total_ordered_items DESC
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
    ROUND(AVG(oi.price + oi.freight_value)::numeric,2) AS average_order_value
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
        SUM(oi.price + oi.freight_value) AS total_spending
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) FILTER (WHERE total_orders > 1) AS repeat_customers,
    ROUND(
        (SUM(CASE WHEN total_orders > 1 THEN total_spending ELSE 0 END)::numeric 
        / SUM(total_spending)::numeric) * 100,2) 
        AS repeat_customers_ratio
FROM customer_orders;

-- 6.Soru:  
-- En yüksek gelir getiren 10 eyaleti bulun.

SELECT 
    c.customer_state,
    COUNT(DISTINCT c.customer_unique_id) AS total_customers,
    SUM(oi.price + oi.freight_value) AS total_revenue
FROM customers c
JOIN orders o 
    ON c.customer_id = o.customer_id
JOIN order_items oi 
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_revenue DESC
LIMIT 10;

-- 7.Soru:  
-- Kategori bazında ortalama teslimat süresini (gün cinsinden) hesaplayın. 

SELECT 
    p.product_category_name,
    ROUND(AVG(DATE_PART('day', o.order_delivered_customer_date - o.order_purchase_timestamp))::numeric,2) AS avg_delivery_days
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY p.product_category_name
ORDER BY avg_delivery_days DESC;

-- 8.Soru:  
-- En yüksek iade oranına sahip ürün kategorilerini bulun.  

SELECT 
    p.product_category_name,
    ROUND(100 * COUNT(CASE WHEN o.order_status IN ('canceled', 'unavailable') THEN 1 END) / COUNT(*),2) AS return_ratio
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY return_ratio DESC;

-- 9.Soru:  
-- En yüksek satış yapan 10 satıcıyı ve kategorilerini bulun. 

SELECT 
    oi.seller_id,
    p.product_category_name,
    SUM(oi.price + oi.freight_value) AS total_revenue
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
JOIN products p
    ON oi.product_id = p.product_id
WHERE o.order_status = 'delivered'
GROUP BY oi.seller_id, p.product_category_name
ORDER BY total_revenue DESC
LIMIT 10;


-- 10.Soru:  
-- Hafta içi ve hafta sonu sipariş sayılarını ve gelirlerini karşılaştırın.  


SELECT
    CASE 
        WHEN EXTRACT(DOW FROM o.order_purchase_timestamp) IN (0, 6) THEN 'Weekend' ELSE 'Weekday'
    END AS day_type,
    COUNT(*) AS order_count,
    SUM(oi.price + oi.freight_value) AS total_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY day_type
ORDER BY day_type;




















































