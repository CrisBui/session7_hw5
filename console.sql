-- 1

CREATE TABLE customers (
                           customer_id SERIAL PRIMARY KEY,
                           full_name VARCHAR(100),
                           email VARCHAR(100) UNIQUE,
                           city VARCHAR(50)
);

CREATE TABLE products (
                          product_id SERIAL PRIMARY KEY,
                          product_name VARCHAR(100),
                          category TEXT[], -- Kiểu mảng lưu nhiều thể loại/thẻ của sản phẩm
                          price NUMERIC(10,2)
);

CREATE TABLE orders (
                        order_id SERIAL PRIMARY KEY,
                        customer_id INT REFERENCES customers(customer_id) ON DELETE CASCADE,
                        product_id INT REFERENCES products(product_id) ON DELETE CASCADE,
                        order_date DATE,
                        quantity INT
);



INSERT INTO customers (full_name, email, city) VALUES
   ('Nguyễn Văn An', 'an.nguyen@gmail.com', 'Hà Nội'),
   ('Trần Thị Bình', 'binh.tran@gmail.com', 'TP. Hồ Chí Minh'),
   ('Lê Hoàng Công', 'cong.le@gmail.com', 'Đà Nẵng'),
   ('Phạm Minh Đức', 'duc.pham@gmail.com', 'Hải Phòng'),
   ('Vũ Hồng Hạnh', 'hanh.vu@gmail.com', 'Cần Thơ');

INSERT INTO products (product_name, category, price) VALUES
     ('Bàn phím cơ AKKO', ARRAY['Công nghệ', 'Gaming', 'Phụ kiện'], 1250000.00),
     ('Chuột không dây Logitech', ARRAY['Công nghệ', 'Văn phòng'], 650000.00),
     ('Sách Tư Duy Lập Trình', ARRAY['Giáo dục', 'Sách'], 150000.00),
     ('Bình nước giữ nhiệt Lock&Lock', ARRAY['Gia dụng', 'Đời sống'], 320000.00),
     ('Tai nghe Sony WH-1000XM4', ARRAY['Công nghệ', 'Âm thanh', 'Cao cấp'], 6850000.00);

INSERT INTO orders (customer_id, product_id, order_date, quantity) VALUES
   (1, 1, '2026-05-10', 1),
   (1, 3, '2026-05-12', 2),
   (2, 2, '2026-05-15', 3),
   (2, 5, '2026-05-16', 2),
   (3, 4, '2026-05-20', 3),
   (3, 1, '2026-05-22', 1),
   (4, 2, '2026-05-25', 2),
   (4, 3, '2026-05-26', 1),
   (5, 5, '2026-05-28', 1),
   (5, 4, '2026-05-30', 2);

-- 2
 --a
    CREATE INDEX idx_customers_email ON customers(email);
 --b
    CREATE INDEX idx_customers_city ON customers USING hash (city);
 --c
    CREATE INDEX idx_products_category ON products USING gin (category);
 --d
CREATE EXTENSION IF NOT EXISTS btree_gist;
    CREATE INDEX idx_products_price ON products USING gist (price);

-- 3
-- a
SELECT * FROM customers WHERE email = 'binh.tran@gmail.com';
EXPLAIN ANALYSE SELECT * FROM customers WHERE email =  'binh.tran@gmail.com';
-- b
SELECT *
FROM products p
WHERE p.category @> ARRAY['Electronics'::text];
EXPLAIN ANALYSE (SELECT *
                 FROM products p
                 WHERE p.category @> ARRAY['Electronics'::text]);
-- c
SELECT *
FROM products p
WHERE p.price BETWEEN 500 AND 1000;
EXPLAIN ANALYSE (SELECT *
                 FROM products p
                 WHERE p.price BETWEEN 500 AND 1000);

--4
CREATE INDEX idx_orders_order_date ON orders(order_date);
CLUSTER orders USING idx_orders_order_date;

--5
-- 5.1
CREATE VIEW v_1 AS
SELECT c.full_name "Khách hàng", sum(o.quantity) "Số lượng sản phẩm đã mua"
FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
GROUP BY c.customer_id
ORDER BY sum(o.quantity) DESC
LIMIT 3;
SELECT * FROM v_1;

-- 5.2
CREATE VIEW v_2 AS
SELECT p.product_id, p.product_name, p.price * sum(o.quantity) "Doanh thu"
FROM products p
    JOIN orders o
        ON p.product_id = o.product_id
GROUP BY  p.product_id;

SELECT * FROM v_2;

--6
CREATE VIEW v_customer_city AS
SELECT customer_id, full_name, city FROM customers
WITH CHECK OPTION;

SELECT * FROM v_customer_city WHERE customer_id = 1;

UPDATE v_customer_city
SET city = 'THai Binh'
WHERE customer_id = '1';
