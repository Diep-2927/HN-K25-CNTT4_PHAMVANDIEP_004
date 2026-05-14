CREATE DATABASE LIBRARY;
USE LIBRARY;

-- Bảng 1: Readers
CREATE TABLE Readers(
	reader_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL,
    phone_number VARCHAR(11) NOT NULL,
    created_at DATE DEFAULT (CURRENT_TIMESTAMP)
);

-- Bảng 2: Membership_Details (Chi tiết thẻ thành viên)

CREATE TABLE Membership_Details(
	card_id VARCHAR(10) PRIMARY KEY,
    reader_id INT NOT NULL UNIQUE,
    card_rank VARCHAR(10) CHECK(card_rank = 'Standard' OR card_rank = 'VIP'),
    expiry_date DATE NOT NULL,
    citizen_id VARCHAR(15) NOT NULL UNIQUE,
    FOREIGN KEY (reader_id) REFERENCES Readers(reader_id)
);

-- Bảng 3: Categories (Danh mục sách)
CREATE TABLE Categories(
	category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(15) NOT NULL,
    description TEXT NOT NULL
);

-- Bảng 4: Books (Sách)
CREATE TABLE Books(
	book_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(50) NOT NULL,
    author VARCHAR(50) NOT NULL,
    category_id INT NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK(price > 0),
    stock_quantity INT NOT NULL CHECK(stock_quantity >= 0),
    FOREIGN KEY (category_id) REFERENCES Categories(category_id) ON DELETE CASCADE
);

-- Bảng 5: Loan_Records (Hồ sơ mượn trả)
CREATE TABLE Loan_Records(
	loan_id INT PRIMARY KEY AUTO_INCREMENT,
    reader_id INT NOT NULL,
    book_id INT NOT NULL,
	borrow_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE,
    FOREIGN KEY (reader_id) REFERENCES Readers(reader_id),
	FOREIGN KEY (book_id) REFERENCES Books(book_id)
);

-- Thêm dữ liệu vào bảng Readers
INSERT INTO Readers(reader_id, full_name, email, phone_number, created_at)
VALUES 	(1, 'Nguyen Van A', 'anv@gmail.com', '901234567', '2022/1/15'),
		(2, 'Tran Thi B', 'btt@gmail.com', '912345678', '2022/5/20'),
		(3, 'Le Van C', 'cle@yahoo.com', '922334455', '2023/2/10'),
		(4, 'Pham Minh D', 'dpham@hotmail.com', '933445566', '2023/11/5'),
		(5, 'Hoang Anh E', 'ehoang@gmail.com', '944556677', '2023/1/12');
      
-- Thêm dữ liệu vào bảng Membership_Details
INSERT INTO Membership_Details(card_id, reader_id, card_rank, expiry_date, citizen_id)
VALUES 	('CARD-001', 1, 'Standard', '2025/1/15', '123456789'),
		('CARD-002', 2, 'VIP', '2025/5/20', '234567890'),
		('CARD-003', 3, 'Standard', '2024/2/10', '345678901'),
		('CARD-004', 4, 'VIP', '2025/11/5', '456789012'),
		('CARD-005', 5, 'Standard', '2026/1/12', '567890123');
        
-- Thêm dữ liệu vào bảng Categories
INSERT INTO Categories(category_id, category_name, description)
VALUES 	(1, 'IT', 'Sách về công nghệ thông tin và lập trình'),
		(2, 'Kinh Te', 'Sách kinh doanh, tài chính, khởi nghiệp'),
		(3, 'Van Hoc', 'Tiểu thuyết, truyện ngắn, thơ'),
		(4, 'Ngoai Ngu', 'Sách học tiếng Anh, Nhật, Hàn'),
		(5, 'Lich Su', 'Sách nghiên cứu lịch sử, văn hóa');
      
-- Thêm dữ liệu vào bảng Books
INSERT INTO Books(book_id, title, author, category_id, price, stock_quantity)
VALUES 	(1, 'Clean Code', 'Robert C. Martin', 1, 450000, 10),
		(2, 'Dac Nhan Tam', 'Dale Carnegie', 2, 150000, 50),
        (3, 'Harry Potter 1', 'J.K. Rowling', 3, 250000, 5),
        (4, 'IELTS Reading', 'Cambridge', 4, 180000, 0),
        (5, 'Dai Viet Su Ky', 'Le Van Huun', 5, 300000, 20);
        
-- Thêm dữ liệu vào bảng Loan_Records
INSERT INTO Loan_Records(loan_id, reader_id, book_id, borrow_date, due_date, return_date)
VALUES 	(101, 1, 1, '2023/11/15', '2023/11/22' , '2023/11/20'),
		(102, 2, 2, '2023/12/1', '2023/12/8' , '2023/12/5'),
        (103, 1, 3, '2024/1/10', '2024/1/17' , NULL),
        (104, 3, 4, '2023/5/20', '2023/5/27' , NULL),
        (105, 4, 1, '2023/1/18', '2024/1/25' , NULL);
	
-- Gia hạn thêm 7 ngày 
UPDATE Loan_Records
SET due_date = due_date + DAY('0000/00/07')
WHERE book_id = 3 AND return_date IS NULL;

DELETE FROM Loan_Records
WHERE return_date IS NOT NULL AND borrow_date < '2023/10/01';

-- PHẦN 2
-- Câu 1
SELECT book_id, title, price FROM Books
WHERE category_id = 1 AND price > 200000;

-- Câu 2
SELECT reader_id, full_name, email FROM Readers
WHERE (created_at BETWEEN '2022/01/01' AND '2022/12/31') AND email LIKE '%@gmail.com';

-- Câu 3
SELECT * FROM Books
ORDER BY price DESC
LIMIT 5 OFFSET 2;

-- PHẦN 3
-- Câu 1
SELECT l.loan_id, r.full_name, b.title, l.borrow_date, l.return_date FROM Loan_Records l
JOIN Readers r ON r.reader_id = l.reader_id
JOIN Books b ON b.book_id = l.book_id
WHERE l.return_date IS NULL;

-- Câu 2
SELECT c.category_id, c.category_name, SUM(b.stock_quantity) AS TOTAL_INVENTORY FROM Books b
JOIN Categories c ON c.category_id = b.category_id
GROUP BY c.category_id, c.category_name
HAVING TOTAL_INVENTORY > 10;

-- Câu 3
SELECT r.full_name FROM Readers r
JOIN Loan_Records l ON r.reader_id = l.reader_id
JOIN Membership_Details m ON m.reader_id = r.reader_id
JOIN Books b ON b.book_id = l.book_id
WHERE m.card_rank = 'VIP' AND b.price < 300000;

-- PHẦN 4
-- Câu 1
CREATE INDEX idx_loan_dates ON Loan_Records(borrow_date, return_date);

-- Câu 2
CREATE VIEW vw_overdue_loans AS
SELECT l.loan_id, r.full_name, b.title, l.borrow_date, l.due_date FROM Loan_Records l
JOIN Readers r ON r.reader_id = l.reader_id
JOIN Books b ON b.book_id = l.book_id
WHERE l.due_date < CURDATE() AND l.return_date IS NULL;

-- PHẦN 5
-- Câu 1
DELIMITER //

CREATE TRIGGER trg_after_loan_insert
AFTER INSERT ON Loan_Records
FOR EACH ROW
BEGIN
	UPDATE Books b
    SET b.stock_quantity = b.stock_quantity - 1
    WHERE b.book_id = NEW.book_id;
END //

DELIMITER ;