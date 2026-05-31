CREATE DATABASE hackathon_db;
USE hackathon_db;

-- phan 1: tao csdl va cac bang

-- bang creator
CREATE TABLE Creator (
    creator_id VARCHAR(5) PRIMARY KEY,
    creator_name VARCHAR(100),
    creator_email VARCHAR(100) UNIQUE,
    creator_phone VARCHAR(15) UNIQUE,
    creator_platform VARCHAR(50)
);

-- bang studio
CREATE TABLE Studio (
    studio_id VARCHAR(5) PRIMARY KEY,
    studio_name VARCHAR(100),
    studio_location VARCHAR(100),
    hourly_price DECIMAL(10,2),
    studio_status VARCHAR(20)
);

-- bang livesession
CREATE TABLE LiveSession (
    session_id INT PRIMARY KEY AUTO_INCREMENT,
    creator_id VARCHAR(5),
    studio_id VARCHAR(5),
    session_date DATE,
    duration_hours INT,
    FOREIGN KEY (creator_id) REFERENCES Creator(creator_id),
    FOREIGN KEY (studio_id) REFERENCES Studio(studio_id)
);

-- bang payment
CREATE TABLE Payment (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    session_id INT,
    payment_method VARCHAR(50),
    payment_amount DECIMAL(10,2),
    payment_date DATE,
    FOREIGN KEY (session_id) REFERENCES LiveSession(session_id)
);

-- chen du lieu vao bang
INSERT INTO Creator (creator_id, creator_name, creator_email, creator_phone, creator_platform) VALUES
('CR01', 'Nguyen Van A', 'a@live.com', '0901111111', 'Tiktok'),
('CR02', 'Tran Thi B', 'b@live.com', '0902222222', 'Youtube'),
('CR03', 'Le Minh C', 'c@live.com', '0903333333', 'Facebook'),
('CR04', 'Pham Thi D', 'd@live.com', '0904444444', 'Tiktok'),
('CR05', 'Vu Hoang E', 'e@live.com', '0905555555', 'Shopee live');

INSERT INTO Studio (studio_id, studio_name, studio_location, hourly_price, studio_status) VALUES
('ST01', 'Studio A', 'Ha Noi', 20.00, 'Available'),
('ST02', 'Studio B', 'HCM', 25.00, 'Available'),
('ST03', 'Studio C', 'Danang', 30.00, 'Booked'),
('ST04', 'Studio D', 'Ha Noi', 22.00, 'Available'),
('ST05', 'Studio E', 'Can Tho', 18.00, 'Maintenance');

INSERT INTO LiveSession (session_id, creator_id, studio_id, session_date, duration_hours) VALUES
(1, 'CR01', 'ST01', '2025-05-01', 3),
(2, 'CR02', 'ST02', '2025-05-02', 4),
(3, 'CR03', 'ST03', '2025-05-03', 2),
(4, 'CR01', 'ST04', '2025-05-04', 5),
(5, 'CR05', 'ST02', '2025-05-05', 1);

INSERT INTO Payment (payment_id, session_id, payment_method, payment_amount, payment_date) VALUES
(1, 1, 'Cash', 60.00, '2025-05-01'),
(2, 2, 'Credit Card', 100.00, '2025-05-02'),
(3, 3, 'Bank Transfer', 60.00, '2025-05-03'),
(4, 4, 'Credit Card', 110.00, '2025-05-04'),
(5, 5, 'Cash', 25.00, '2025-05-05');

-- 3. cap nhat creator_platform cua cr03
UPDATE Creator
SET creator_platform = 'YouTube'
WHERE creator_id = 'CR03';

-- 4. cap nhat trang thai va giam gia 10% cho studio st05
UPDATE Studio
SET studio_status = 'Available', hourly_price = hourly_price * 0.9
WHERE studio_id = 'ST05';

-- 5. xoa payment tien mat truoc ngay 2025-05-03
DELETE FROM Payment
WHERE payment_method = 'Cash' AND payment_date < '2025-05-03';

-- phan 2: truy van du lieu co ban

-- 6. liet ke studio available va gia > 20
SELECT * FROM Studio
WHERE studio_status = 'Available' AND hourly_price > 20;

-- 7. thong tin creator tiktok
SELECT creator_name, creator_phone FROM Creator
WHERE creator_platform = 'Tiktok';

-- 8. danh sach studio theo gia thue giam dan
SELECT studio_id, studio_name, hourly_price FROM Studio
ORDER BY hourly_price DESC;

-- 9. 3 payment the tin dung dau tien
SELECT * FROM Payment
WHERE payment_method = 'Credit Card'
LIMIT 3;

-- 10. bo qua 2 creator dau, lay 2 creator tiep theo
SELECT creator_id, creator_name FROM Creator
LIMIT 2 OFFSET 2;

-- phan 3: truy van du lieu nang cao

-- 1. danh sach livestream va payment
SELECT ls.session_id, c.creator_name, s.studio_name, ls.duration_hours, p.payment_amount
FROM LiveSession ls
JOIN Creator c ON ls.creator_id = c.creator_id
JOIN Studio s ON ls.studio_id = s.studio_id
LEFT JOIN Payment p ON ls.session_id = p.session_id;

-- 2. thong ke so lan su dung cua tat ca studio
SELECT s.studio_id, s.studio_name, COUNT(ls.session_id) AS usage_count
FROM Studio s
LEFT JOIN LiveSession ls ON s.studio_id = ls.studio_id
GROUP BY s.studio_id, s.studio_name;

-- 3. tong doanh thu theo phuong thuc thanh toan
SELECT payment_method, SUM(payment_amount) AS total_revenue
FROM Payment
GROUP BY payment_method;

-- 4. thong ke creator co tu 2 session tro len
SELECT c.creator_id, c.creator_name, COUNT(ls.session_id) AS total_sessions
FROM Creator c
JOIN LiveSession ls ON c.creator_id = ls.creator_id
GROUP BY c.creator_id, c.creator_name
HAVING COUNT(ls.session_id) >= 2;

-- 5. studio co gia cao hon trung binh
SELECT * FROM Studio
WHERE hourly_price > (SELECT AVG(hourly_price) FROM Studio);

-- 6. creator tung livestream tai studio b
SELECT DISTINCT c.creator_name, c.creator_email
FROM Creator c
JOIN LiveSession ls ON c.creator_id = ls.creator_id
JOIN Studio s ON ls.studio_id = s.studio_id
WHERE s.studio_name = 'Studio B';

-- 7. bao cao tong hop cuoi cung
SELECT ls.session_id, c.creator_name, s.studio_name, p.payment_method, p.payment_amount
FROM LiveSession ls
JOIN Creator c ON ls.creator_id = c.creator_id
JOIN Studio s ON ls.studio_id = s.studio_id
JOIN Payment p ON ls.session_id = p.session_id;