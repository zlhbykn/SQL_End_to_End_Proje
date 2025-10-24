--1. Veritabanı Tasarımı 
--2. Normalizasyon ve Tabloların Optimize Edilmesi 
--3. Relational (İlişkisel) Tabloların Oluşturulması 
--4. Veritabanı Şeması ve Tabloların Oluşturulması 
--5. Veri Tiplerinin Belirlenmesi ve Doldurulması 
--6. Veritabanı ve Tabloların Doğrulaması 
--7. Veritabanı İlişkilerinin Doğruluğunu Kontrol Etme 
--8. Projenin Teslimi 

----------------------------------------------------------------------------------------------------------------------------------

-- Customers(Müşteriler) table oluşturma

--1. Versiyon
--CREATE TABLE customers();

--ALTER TABLE customers 
--ADD customer_id SERIAL PRIMARY KEY;

--2. Versiyon
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name  VARCHAR(50) NOT NULL,
    email      VARCHAR(100) UNIQUE NOT NULL,
    phone      VARCHAR(20),
    address    TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Customers(Müşteriler) veri ekleme
INSERT INTO customers (first_name, last_name, email, phone, address) VALUES
('Ahmet', 'Yılmaz', 'ahmet.yilmaz@example.com', '05321234567', 'İstanbul, Türkiye'),
('Ayşe', 'Demir', 'ayse.demir@example.com', '05329876543', 'Ankara, Türkiye'),
('John', 'Doe', 'john.doe@example.com', '+1-555-1234', 'New York, USA');

-- Customers(Müşteriler) raporlama

SELECT * FROM customers c 

-- Orders(Siparişler) table oluşturma

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(50) DEFAULT 'Pending',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE CASCADE
);

-- Orders(Siparişler) veri ekleme
INSERT INTO orders (customer_id, status) VALUES
(1, 'Pending'),
(2, 'Completed'),
(3, 'Shipped');

-- Orders(Siparişler) raporlama

SELECT * FROM orders o 

-- Products(Ürünler) table oluşturma

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    description  TEXT,
    price NUMERIC(10,2) NOT NULL,
    stock_quantity INT DEFAULT 0,
    category_id INT NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE CASCADE
);

-- Products(Ürünler) veri ekleme
INSERT INTO products (product_name, description, price, stock_quantity, category_id) VALUES
('iPhone 15', 'Apple akıllı telefon', 45000.00, 10, 1),
('Dell XPS 13', 'Ultrabook laptop', 38000.00, 5, 1),
('Kot Pantolon', 'Mavi kot pantolon', 800.00, 50, 2),
('Python Programlama', 'Python öğrenme kitabı', 250.00, 100, 3);

-- Products(Ürünler) raporlama

SELECT * FROM products p 

-- Categories(Ürün Kategorileri) table oluşturma

CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description   TEXT
);

-- Categories(Ürün Kategorileri) veri ekleme
INSERT INTO categories (category_name, description) VALUES
('Elektronik', 'Elektronik ürünler: telefon, bilgisayar, tablet'),
('Giyim', 'Kadın ve erkek giyim ürünleri'),
('Kitap', 'Her türlü kitap ve dergi');

-- Categories(Ürün Kategorileri) raporlama

SELECT * FROM categories c 

-- Order_items table oluşturma
CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
);

-- Order Items(Sipariş ürünleri) veri ekleme
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 45000.00),
(1, 3, 2, 800.00),
(2, 2, 1, 38000.00),
(3, 4, 3, 250.00);

-- Order Items(Sipariş ürünleri) raporlama

SELECT * FROM order_items oi 

-- Peyments(Ödemeler) table oluşturma

CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    order_id INT NOT NULL,
    amount NUMERIC(10,2) NOT NULL,
    payment_method VARCHAR(50) NOT NULL, -- Kredi kartı, havale vs.
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
);

-- Payments(Ödemeler) veri ekleme
INSERT INTO payments (order_id, amount, payment_method) VALUES
(1, 46600.00, 'Kredi Kartı'),
(2, 38000.00, 'Havale'),
(3, 750.00, 'Kapıda Ödeme');

-- Payments(Ödemeler) raporlama

SELECT * FROM payments p 

-----------------------------------------------------------------------------------------------------------------------------------

-- Tablolar arasındaki ilişkilerin doğru şekilde kurulduğunu test edelim

-- Customers(Müşteriler) ve orders(Siparişler) tablolarını customer_id field üzerinden join ettik. iki tablonun düzgün bağlandığını gösterdik.

SELECT
	c.first_name ,
	c.last_name ,
	o.order_date ,
	o.status 
FROM customers c 
INNER JOIN orders o 
ON c.customer_id = o.customer_id 

-- Ordes_items(Sipariş ürünleri) ve orders(Siparişler) tablolarını order_id field üzerinden left join ettik. iki tablonun düzgün bağlandığını gösterdik.

SELECT 
	o.status ,
	o.order_date ,
	oi.quantity ,
	oi.unit_price 
FROM order_items oi 
LEFT JOIN orders o 
ON oi.order_id = o.order_id 

-- Ordes_items(Sipariş ürünleri) ve products(Ürünler) tablolarını pruduct_id field üzerinden right join ettik. iki tablonun düzgün bağlandığını gösterdik.

SELECT 
	p.product_name ,
	p.stock_quantity ,
	oi.quantity ,
	oi.unit_price 
FROM order_items oi 
RIGHT JOIN products p
ON p.product_id  = oi.product_id 

-- Categories(Ürün Kategorileri) ve products(Ürünler) tablolarını category_id field üzerinden full join ettik. iki tablonun düzgün bağlandığını gösterdik.

SELECT 
	c.category_name,
	p.product_name ,
	p.description 
FROM categories c 
FULL JOIN products p
ON c.category_id = p.category_id 


-- Orders(Siparişler) ve payments(Ödemeler) tablolarını order_id field üzerinden full join ettik. iki tablonun düzgün bağlandığını gösterdik.

SELECT 
	o.customer_id ,
	o.order_date ,
	p.payment_method ,
	p.amount 
FROM orders o 
FULL JOIN payments p 
ON o.order_id =p.order_id 









SELECT * FROM customers c ;
SELECT * FROM orders o ;
SELECT * FROM products p ;
SELECT * FROM categories c; 
SELECT * FROM order_items oi;
SELECT * FROM payments p ;




