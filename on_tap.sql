DROP DATABASE quanlybanhang;
CREATE DATABASE quanlybanhang;
USE quanlybanhang;

CREATE TABLE Customers(
	customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE, 
    address VARCHAR(255) 
);

CREATE TABLE Products(
	product_id  INT PRIMARY KEY AUTO_INCREMENT, 
    product_name VARCHAR(100) NOT NULL UNIQUE,
    price DECIMAL(10,2) NOT NULL,
    quantity INT NOT NULL CHECK(quantity >= 0),
    category VARCHAR(50) NOT NULL
);

CREATE TABLE Employees(
	employee_id INT PRIMARY KEY AUTO_INCREMENT,
    employee_name VARCHAR(100) NOT NULL,
    birthday DATE,
    position VARCHAR(50) NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    revenue DECIMAL(10,2) DEFAULT 0
);

CREATE TABLE Orders(
	order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    employee_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10,2) DEFAULT 0,
    FOREIGN KEY(customer_id) REFERENCES Customers(customer_id),
	FOREIGN KEY(employee_id) REFERENCES Employees(employee_id)
);

CREATE TABLE OrderDetails(
	order_detail_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK(quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY(order_id) REFERENCES Orders(order_id),
	FOREIGN KEY(product_id) REFERENCES Products(product_id)
);

 -- Câu 3 - Chỉnh sửa cấu trúc bảng
-- 3.1 Thêm cột email có kiểu dữ liệu varchar(100) not null unique vào bảng Customers
ALTER TABLE Customers ADD COLUMN email VARCHAR(100) NOT NULL UNIQUE;
-- 3.2 Xóa cột ngày sinh ra khỏi bảng Employees
ALTER TABLE Employees DROP COLUMN birthday;

-- Câu 4 - Chèn dữ liệu. Viết câu lệnh chèn dữ liệu vào bảng (mỗi bảng ít nhất 5 bản ghi phù hợp)
INSERT INTO Customers (customer_name, phone, address, email) VALUES
('Nguyễn Văn An', '0901000001', 'Hà Nội', 'an@gmail.com'),
('Trần Thị Bình', '0901000002', 'TP HCM', 'binh@gmail.com'),
('Lê Văn Cường', '0901000003', 'Đà Nẵng', 'cuong@gmail.com'),
('Phạm Thị Dung', '0901000004', 'Hải Phòng', 'dung@gmail.com'),
('Hoàng Văn Em', '0901000005', 'Cần Thơ', 'em@gmail.com');


INSERT INTO Products (product_name, price, quantity, category) VALUES
('Laptop Dell XPS', 15000000, 20, 'Electronics'),
('iPhone 14', 22000000, 15, 'Electronics'),
('Tai nghe Sony', 3000000, 50, 'Accessories'),
('Chuột Logitech', 800000, 40, 'Accessories'),
('Bàn phím cơ', 2000000, 30, 'Accessories');

INSERT INTO Employees (employee_name, position, salary, revenue) VALUES
('Nguyễn Minh Hùng', 'Sales', 10000000, 0),
('Trần Quốc Bảo', 'Sales', 12000000, 0),
('Lê Thị Mai', 'Accountant', 9000000, 0),
('Phạm Văn Long', 'Manager', 15000000, 0),
('Hoàng Thị Lan', 'Sales', 11000000, 0);


INSERT INTO Orders (customer_id, employee_id, order_date, total_amount) VALUES
(1, 1, '2026-01-05', 30000000),
(2, 2, '2026-02-10', 22000000),
(3, 1, '2026-03-15', 3800000),
(4, 5, '2026-04-20', 2800000),
(5, 4, '2026-05-01', 15000000);


INSERT INTO OrderDetails (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 2, 15000000),
(2, 2, 1, 22000000),
(3, 3, 1, 3000000),
(3, 4, 1, 800000),
(4, 5, 1, 2000000),
(4, 4, 1, 800000),
(5, 1, 1, 15000000);


-- Câu 5 - Truy vấn cơ bản
-- 5.1 Lấy danh sách tất cả khách hàng từ bảng Customers. Thông tin gồm : mã khách hàng, tên khách hàng, email, số điện thoại và địa chỉ
SELECT * FROM Customers;

-- 5.2 Sửa thông tin của sản phẩm có product_id = 1 theo yêu cầu : product_name= “Laptop Dell XPS” và price = 99.99

UPDATE Products 
SET product_name ='Laptop Dell XP', price = 99.99
WHERE product_id = 1;

-- 5.3 Lấy thông tin những đơn đặt hàng gồm : mã đơn hàng, tên khách hàng, tên nhân viên, tổng tiền và ngày đặt hàng
SELECT od.order_id ,c.customer_name, e.employee_name, od.order_date,od.total_amount  FROM Orders od
JOIN Customers c ON c.customer_id = od.customer_id
JOIN Employees e ON e.employee_id = od.employee_id
GROUP BY  od.order_id;

-- Câu 6 - Truy vấn đầy đủ
-- 6.1 Đếm số lượng đơn hàng của mỗi khách hàng. Thông tin gồm : mã khách hàng, tên khách hàng, tổng số đơn
SELECT c.customer_id, c.customer_name,COUNT( od.total_amount) FROM Customers c
JOIN Orders od ON c.customer_id = od.customer_id
GROUP BY c.customer_id, c.customer_name;

-- 6.2 Thống kê tổng doanh thu của từng nhân viên trong năm hiện tại. Thông tin gồm :mã nhân viên, tên nhân viên, doanh thu
SELECT e.employee_id,e.employee_name,SUM(od.total_amount) AS 'total_revenue' FROM Employees e
JOIN Orders od ON e.employee_id = od.employee_id
WHERE YEAR(od.order_date) = YEAR(CURDATE())
GROUP BY e.employee_id,e.employee_name;

-- 6.3 Thống kê những sản phẩm có số lượng đặt hàng lớn hơn 100 trong tháng hiện tại.
-- Thông tin gồm : mã sản phẩm, tên sản phẩm, số lượt đặt và sắp xếp theo số lượng giảm dần

SELECT p.product_id,p.product_name,SUM(od.quantity) AS 'Total_quantity' FROM Products p
JOIN OrderDetails od ON od.product_id = p.product_id
JOIN Orders o ON o.order_id = od.order_id 
where MONTH(o.order_date) = MONTH(CURDATE())
  AND YEAR(o.order_date) = YEAR(CURDATE())
GROUP BY p.product_id,p.product_name
HAVING SUM(od.quantity) > 100
ORDER BY SUM(od.quantity) DESC;

-- Câu 7 - Truy vấn nâng cao
-- 7.1 Lấy danh sách khách hàng chưa từng đặt hàng. Thông tin gồm : mã khách hàng và tên khách hàng
SELECT customer_id, customer_name FROM Customers 
WHERE customer_id NOT IN (SELECT DISTINCT customer_id from Orders);

-- 7.2 Lấy danh sách sản phẩm có giá cao hơn giá trung bình của tất cả sản phẩm
SELECT * from Products 
WHERE price > (SELECT AVG(price) FROM Products);

-- 7.3 Tìm những khách hàng có mức chi tiêu cao nhất. Thông tin gồm : mã khách hàng, tên khách hàng và tổng chi tiêu 
-- (Nếu các khách hàng có cùng mức chi tiêu thì lấy hết)
SELECT c.customer_id, c.customer_name,SUM(o.total_amount) AS total_spent
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING SUM(o.total_amount) = (
    SELECT MAX(total_spent)
    FROM (
        SELECT SUM(total_amount) AS total_spent
        FROM Orders
        GROUP BY customer_id
    ) t
);

-- Câu 8 - Tạo view
-- 8.1 Tạo view có tên view_order_list hiển thị thông tin đơn hàng gồm : mã đơn hàng, tên khách hàng, tên nhân viên, tổng tiền và ngày đặt.
-- Các bản ghi sắp xếp theo thứ tự ngày đặt mới nhất
CREATE OR REPLACE VIEW view_order_list AS
SELECT od.order_id,c.customer_name,e.employee_name,od.total_amount,od.order_date FROM Orders od
JOIN Customers c ON od.customer_id = c.customer_id
JOIN Employees e ON e.employee_id = od.employee_id
ORDER BY od.order_date DESC;

-- 8.2 Tạo view có tên view_order_detail_product hiển thị chi tiết đơn hàng gồm : Mã chi tiết đơn hàng, tên sản phẩm, số lượng và giá tại thời điểm mua.
-- Thông tin sắp xếp theo số lượng giảm dần

CREATE OR REPLACE VIEW view_order_detail_product AS 
SELECT od.order_detail_id,p.product_name,od.quantity,od.unit_price FROM OrderDetails od
JOIN Products p ON p.product_id = od.product_id
GROUP BY od.quantity DESC;

-- Câu 9 - Tạo thủ tục lưu trữ
-- 9.1 Tạo thủ tục có tên proc_insert_employee nhận vào các thông tin cần thiết (trừ mã nhân viên và tổng doanh thu) , 
-- thực hiện thêm mới dữ liệu vào bảng nhân viên và trả về mã nhân viên vừa mới thêm

DELIMITER $$
CREATE PROCEDURE proc_insert_employee(
    IN p_name VARCHAR(100),
    IN p_position VARCHAR(50),
    IN p_salary DECIMAL(10,2),
    OUT p_employee_id INT
)
BEGIN
    INSERT INTO Employees(employee_name, position, salary)
    VALUES (p_name, p_position, p_salary);

    SET p_employee_id = LAST_INSERT_ID();
END$$
DELIMITER ;

-- 9.2 Tạo thủ tục có tên proc_get_orderdetails lọc những chi tiết đơn hàng dựa theo mã đặt hàng
DELIMITER $$
CREATE PROCEDURE proc_get_orderdetails(IN p_order_id INT)
BEGIN
    SELECT * FROM OrderDetails
    WHERE order_id = p_order_id;
END$$
DELIMITER ;

-- 9.3 Tạo thủ tục có tên proc_cal_total_amount_by_order nhận vào tham số là mã đơn hàng và trả về số lượng loại sản phẩm trong đơn hàng đó
DELIMITER $$
CREATE PROCEDURE proc_cal_total_amount_by_order(
    IN p_order_id INT,
    OUT p_total_product INT
)
BEGIN
    SELECT COUNT(DISTINCT product_id)
    INTO p_total_product
    FROM OrderDetails
    WHERE order_id = p_order_id;
END$$
DELIMITER ;

-- Câu 10 - Tạo trigger
-- Tạo trigger có tên trigger_after_insert_order_details để tự động cập nhật số lượng
-- sản phẩm trong kho mỗi khi thêm một chi tiết đơn hàng mới. Nếu số lượng trong kho
-- không đủ thì ném ra thông báo lỗi “Số lượng sản phẩm trong kho không đủ” và hủy thao tác chèn

DELIMITER $$
CREATE TRIGGER trigger_after_insert_order_details
BEFORE INSERT ON OrderDetails
FOR EACH ROW
BEGIN
    DECLARE stock INT;

    SELECT quantity INTO stock
    FROM Products
    WHERE product_id = NEW.product_id;

    IF stock < NEW.quantity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Số lượng sản phẩm trong kho không đủ';
    ELSE
        UPDATE Products
        SET quantity = quantity - NEW.quantity
        WHERE product_id = NEW.product_id;
    END IF;
END$$
DELIMITER ;


-- Câu 11 - Quản lý transaction
-- Tạo một thủ tục có tên proc_insert_order_details nhận vào tham số là mã đơn hàng,
-- mã sản phẩm, số lượng và giá sản phẩm

DELIMITER $$
CREATE PROCEDURE proc_insert_order_details(
    IN p_order_id INT,
    IN p_product_id INT,
    IN p_quantity INT,
    IN p_price DECIMAL(10,2)
)
BEGIN
    START TRANSACTION;

    INSERT INTO OrderDetails(order_id, product_id, quantity, unit_price)
    VALUES (p_order_id, p_product_id, p_quantity, p_price);

    COMMIT;
END$$
DELIMITER ;
