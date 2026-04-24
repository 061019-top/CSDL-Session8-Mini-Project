CREATE DATABASE IF NOT EXISTS SalesManagementDB;
USE SalesManagementDB;

DROP TABLE IF EXISTS Order_Details;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS Categories;
DROP TABLE IF EXISTS Customers;

CREATE TABLE Customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    fullname VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    gender VARCHAR(10),
    birthday DATE
);

CREATE TABLE Categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    price DECIMAL(15, 2) NOT NULL,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);

CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

CREATE TABLE Order_Details (
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK (quantity  0),
    unit_price DECIMAL(15, 2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

-- =========================================================================
-- PHẦN II NHẬP DỮ LIỆU BAN ĐẦU (DML)
-- =========================================================================
INSERT INTO Customers (fullname, email, gender, birthday) VALUES
('Phan Thanh Huyền', 'huyen.phan@gmail.com', 'Nữ', '2006-04-11'),
('Nguyễn Văn A', 'nva@gmail.com', 'Nam', '2004-05-15'),
('Trần Thị B', 'ttb@gmail.com', 'Nữ', '2005-08-20'),
('Lê Minh C', 'lmc@gmail.com', 'Nam', '1998-12-10'),
('Phạm Hoàng D', 'phd@gmail.com', 'Nam', '2000-01-25'),
('Khách Hàng Trống', 'trong@gmail.com', 'Nữ', '2002-02-02'); -- Để test câu 6

INSERT INTO Categories (category_name) VALUES
('Điện tử'),
('Gia dụng'),
('Sách'),
('Thời trang'),
('Thực phẩm');

INSERT INTO Products (product_name, price, category_id) VALUES
('Laptop Dell XPS', 35000000, 1),
('Bàn phím cơ', 1200000, 1),
('Nồi chiên không dầu', 2500000, 2),
('Clean Code', 450000, 3),
('Áo thun nam', 200000, 4),
('Sữa chua', 35000, 5),
('Chuột Logitech', 800000, 1);

INSERT INTO Orders (customer_id, order_date) VALUES
(1, '2025-10-01 100000'),
(1, '2025-10-05 143000'),
(2, '2025-11-12 091500'),
(3, '2025-12-20 164500'),
(4, '2026-01-10 112000');

INSERT INTO Order_Details (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 35000000),
(1, 7, 1, 800000),
(2, 4, 2, 450000),
(3, 3, 1, 2500000),
(4, 5, 3, 200000),
(5, 6, 10, 35000);

UPDATE Products SET price = 400000 WHERE product_id = 4;
UPDATE Customers SET email = 'huyen.phan.new@gmail.com' WHERE customer_id = 1;
DELETE FROM Order_Details WHERE order_id = 5 AND product_id = 6;

-- 1. CASE & AS Lấy danh sách khách hàng và hiển thị giới tính
SELECT 
    fullname, 
    email, 
    CASE 
        WHEN gender = 'Nam' THEN 'Nam' 
        ELSE 'Nữ' 
    END AS gioi_tinh 
FROM Customers;

-- 2. Tuổi tác, ORDER BY & LIMIT 3 khách hàng trẻ nhất
SELECT 
    fullname, 
    (YEAR(NOW()) - YEAR(birthday)) AS age 
FROM Customers 
ORDER BY age ASC 
LIMIT 3;

-- 3. INNER JOIN Đơn hàng và tên khách hàng
SELECT 
    o.order_id, 
    o.order_date, 
    c.fullname 
FROM Orders o
INNER JOIN Customers c ON o.customer_id = c.customer_id;

-- 4. GROUP BY & HAVING Đếm sản phẩm theo danh mục (= 2 sản phẩm)
SELECT 
    c.category_name, 
    COUNT(p.product_id) AS total_products
FROM Products p
INNER JOIN Categories c ON p.category_id = c.category_id
GROUP BY c.category_name
HAVING COUNT(p.product_id) = 2;

-- 5. Scalar Subquery Sản phẩm có giá lớn hơn giá trung bình
SELECT  FROM Products 
WHERE price  (SELECT AVG(price) FROM Products);

-- 6. Column Subquery Khách hàng chưa từng đặt hàng
SELECT  FROM Customers 
WHERE customer_id NOT IN (SELECT DISTINCT customer_id FROM Orders);

-- 7. Subquery hàm tổng hợp Danh mục có tổng doanh thu  120% doanh thu TB các danh mục
SELECT 
    c.category_name, 
    SUM(od.quantity  od.unit_price) AS category_revenue
FROM Categories c
JOIN Products p ON c.category_id = p.category_id
JOIN Order_Details od ON p.product_id = od.product_id
GROUP BY c.category_name
HAVING SUM(od.quantity  od.unit_price)  1.2  (
    SELECT SUM(quantity  unit_price)  (SELECT COUNT() FROM Categories) 
    FROM Order_Details
);

-- 8. Correlated Subquery Sản phẩm đắt nhất trong từng danh mục
SELECT p1.product_name, p1.price, p1.category_id 
FROM Products p1
WHERE price = (
    SELECT MAX(price) 
    FROM Products p2 
    WHERE p1.category_id = p2.category_id
);
