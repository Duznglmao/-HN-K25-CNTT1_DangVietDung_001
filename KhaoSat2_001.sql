-- 1. Tạo CSDL và các bảng
DROP DATABASE IF EXISTS De_001;
CREATE DATABASE De_001;
USE De_001;

CREATE TABLE Books (
	book_id VARCHAR(5) PRIMARY KEY,
    title VARCHAR(150) NOT NULL UNIQUE,
    author VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    status VARCHAR(20) NOT NULL CHECK(status IN('Available', 'Borrowed', 'Lost'))
);
 
CREATE TABLE Members (
	member_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15) NOT NULL,
    membership_type VARCHAR(50) NOT NULL CHECK(membership_type IN('Student', 'Teacher', 'Guest'))
);

CREATE TABLE Loans (
	loan_id INT PRIMARY KEY AUTO_INCREMENT,
    book_id VARCHAR(5) NOT NULL,
    member_id VARCHAR(5) NOT NULL,
    loan_date DATE NOT NULL,
    return_date DATE,
    FOREIGN KEY (book_id) REFERENCES Books(book_id),
    FOREIGN KEY (member_id) REFERENCES Members(member_id)
);

CREATE TABLE Fines (
	fine_id INT PRIMARY KEY AUTO_INCREMENT,
    loan_id INT NOT NULL,
    fine_amount DECIMAL(10, 2) NOT NULL CHECK(fine_amount >= 0),
    fine_reason VARCHAR(255) NOT NULL,
    FOREIGN KEY (loan_id) REFERENCES Loans(loan_id)
);

ALTER TABLE Books
MODIFY COLUMN price DECIMAL(10, 2) NOT NULL CHECK(price > 0);

ALTER TABLE Books
MODIFY COLUMN status VARCHAR(20) NOT NULL DEFAULT 'Available';

ALTER TABLE Books
ADD COLUMN published_year INT;

-- 2. Chèn dữ liệu và Thao tác 
INSERT INTO Books (book_id, title, author, category, price, status, published_year)
VALUES 	
	('B01', 'Đất rừng phương Nam', 'Đoàn Giỏi', 'Tiểu thuyết', 120000.00, 'Available', 2020),
	('B02', 'Lập trình Python', 'Nguyễn Anh', 'Công nghệ', 250000.00, 'Borrowed', 2022),
	('B03', 'Kỹ thuật lập trình C', 'Lê Nam', 'Công nghệ', 180000.00, 'Available', 2021),
	('B04', 'Số đỏ', 'Vũ Trọng Phụng', 'Tiểu thuyết', 85000.00, 'Borrowed', 2019),
	('B05', 'Tư duy logic', 'Phạm Minh', 'Kỹ năng', 150000.00, 'Available', 2023);

INSERT INTO Members (member_id, full_name, email, phone, membership_type)
VALUES 
	('M01', 'Trần Văn An', 'an.tv@gmail.com', '0912345678', 'Student'),
	('M02', 'Nguyễn Thị Bình', 'binh.nt@gmail.com', '0987654321', 'Teacher'),
	('M03', 'Nguyễn Minh Hiếu', 'hieu.nm@gmail.com', '0911223344', 'Student'),
	('M04', 'Phạm Bảo Ngọc', 'ngoc.pb@gmail.com', '0922334455', 'Guest'),
	('M05', 'Lê Hồng Anh', 'anh.lh@gmail.com', '0933445566', 'Student');
    
INSERT INTO Loans(loan_id, book_id, member_id, loan_date, return_date)
VALUES 	
	(1, 'B02', 'M01', '2025-11-10', '2025-11-20'),
	(2, 'B04', 'M03', '2025-11-12', NULL),
	(3, 'B01', 'M02', '2025-11-15', '2025-11-25'),
	(4, 'B02', 'M05', '2025-12-01', NULL),
	(5, 'B03', 'M01', '2025-12-05', '2025-12-15'),
	(6, 'B05', 'M03', '2025-12-10', NULL);

INSERT INTO Fines (fine_id, loan_id, fine_amount, fine_reason)
VALUES 
	(1, 1, 15000.00, 'Quá hạn 5 ngày'),
	(2, 3, 5000.00, 'Làm rách trang sách'),
	(3, 5, 20000.00, 'Quá hạn 7 ngày');
	
UPDATE Members
SET membership_type = 'Teacher'
WHERE member_id = 'M01';

UPDATE Books
SET price = price * 1.05
WHERE category = 'Công nghệ';

DELETE FROM Fines 
WHERE fine_amount < 10000;

UPDATE Books
SET status = 'Lost'
WHERE published_year < 2020;

UPDATE Loans
SET return_date = CURRENT_DATE
WHERE member_id = 'M01' AND return_date IS NULL;

-- 3. Truy vấn dữ liệu
-- 3.1. Liệt kê tất cả sách có giá từ 100,000 đến 500,000.
SELECT *
FROM Books
WHERE price BETWEEN 100000 AND 500000;

-- 3.2. Lấy thông tin full_name, email của độc giả có họ 'Nguyễn'.
SELECT full_name, email
FROM Members
WHERE full_name LIKE 'Nguyễn%';

-- 3.3. Hiển thị danh sách sách gồm title, author, sắp xếp theo price giảm dần.
SELECT title, author 
FROM Books
ORDER BY price DESC;

-- 3.4. Lấy ra 3 cuốn sách mới nhất (dựa trên published_year).
SELECT *
FROM Books
ORDER BY published_year DESC
LIMIT 3;

-- 3.5. Hiển thị thông tin mượn sách (Loans) diễn ra trong tháng 11/2025.
SELECT *
FROM Loans
WHERE MONTH(loan_date) = 11 AND YEAR(loan_date) = 2025; 

-- 3.6. Hiển thị danh sách các cuốn sách có tên (title) bắt đầu bằng chữ 'L' hoặc kết thúc bằng chữ 'n'
SELECT *
FROM Books
WHERE title LIKE 'L%' OR title LIKE '%n';
 
 -- 3.7. Lấy thông tin các đơn mượn sách có ngày mượn (loan_date) nằm trong khoảng từ '2025-11-01' đến '2025-12-15' .
SELECT *
FROM Loans
WHERE loan_date BETWEEN '2025-11-01' AND '2025-12-15';
 
 -- 3.8. Hiển thị danh sách độc giả gồm member_id, full_name, phone và sắp xếp theo tên độc giả (full_name) theo bảng chữ cái (A-Z)
SELECT member_id, full_name, phone
FROM Members
ORDER BY full_name ASC; 

-- Truy vấn nâng cao:
-- 1. Hiển thị loan_id, full_name (độc giả), title (sách), loan_date của các độc giả loại 'Student'.
SELECT loan_id, full_name, title, loan_date
FROM Members AS m
INNER JOIN Loans AS l
ON m.member_id = l.member_id
INNER JOIN Books AS b
ON l.book_id = b.book_id
WHERE membership_type = 'Student';

-- 2. Thống kê mỗi thể loại (category) có bao nhiêu cuốn sách.
SELECT category, COUNT(book_id) AS amount
FROM Books
GROUP BY category;
 
-- 3. Liệt kê danh sách độc giả và tổng số lần họ đã mượn sách. Hiển thị cả người chưa mượn lần nào.
SELECT full_name, COUNT(loan_id) AS So_lan_muon
FROM Members AS m
LEFT JOIN Loans AS l
ON l.member_id = m.member_id
GROUP BY full_name;

-- 4. Tìm các cuốn sách chưa từng được ai mượn.
SELECT *
FROM Books
WHERE book_id NOT IN (
	SELECT DISTINCT book_id 
    FROM Loans
);

-- 5. Tính tổng số tiền phạt mà mỗi độc giả phải trả (Hiển thị: full_name, total_fine).
SELECT full_name, SUM(fine_amount) AS So_tien_phat
FROM Members AS m
INNER JOIN Loans AS l
ON m.member_id = l.member_id
INNER JOIN Fines AS f
ON l.loan_id = f.loan_id
GROUP BY full_name;

-- 6. Hiển thị tên các độc giả đã mượn trên 2 cuốn sách khác nhau.
SELECT full_name, COUNT(loan_id) AS So_lan_muon
FROM Members AS m
INNER JOIN Loans AS l
ON m.member_id = l.member_id
GROUP BY full_name
HAVING COUNT(loan_id) > 2;

-- 7. Tìm độc giả đã mượn cuốn sách có giá cao nhất trong thư viện (Hiển thị: full_name, title, price).
SELECT full_name, title, price
FROM Members AS m
INNER JOIN Loans AS l
ON m.member_id = l.member_id
INNER JOIN Books AS b
ON l.book_id = b.book_id
WHERE price = (
	SELECT MAX(price)
    FROM Books
);

-- 8. Liệt kê thông tin các cuốn sách thuộc thể loại 'Tiểu thuyết' đã được mượn ít nhất một lần  
SELECT *
FROM Books
WHERE category = 'Tiểu thuyết' AND book_id IN (
	SELECT DISTINCT book_id 
    FROM Loans
);


