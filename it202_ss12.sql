CREATE DATABASE Hotel_Management;
USE Hotel_Management;

CREATE TABLE Guests (
    guest_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(15),
    points INT DEFAULT 0 CHECK (points >= 0)
);

CREATE TABLE Guest_Profiles (
    profile_id INT PRIMARY KEY,
    guest_id INT NOT NULL,
    address VARCHAR(255),
    birthday DATE,
    national_id VARCHAR(20) UNIQUE NOT NULL,
	FOREIGN KEY (guest_id) REFERENCES Guests(guest_id)
);

CREATE TABLE Rooms (
    room_id INT PRIMARY KEY,
    room_name VARCHAR(50) NOT NULL,
    room_type VARCHAR(50),
    price_per_night DECIMAL(12,2) CHECK (price_per_night > 0),
    room_status VARCHAR(30)
);

CREATE TABLE Bookings (
    booking_id INT PRIMARY KEY,
    guest_id INT NOT NULL,
    room_id INT NOT NULL,
    check_in_date DATETIME,
    check_out_date DATETIME,
    total_charge DECIMAL(15,2),
    booking_status VARCHAR(30),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
	FOREIGN KEY (guest_id) REFERENCES Guests(guest_id),
	FOREIGN KEY (room_id) REFERENCES Rooms(room_id)
);

CREATE TABLE Room_Log (
    log_id INT PRIMARY KEY,
    room_id INT NOT NULL,
    action_type VARCHAR(50),
    change_note VARCHAR(255),
    logged_at DATETIME,
	FOREIGN KEY (room_id) REFERENCES Rooms(room_id)
);

INSERT INTO Guests (guest_id, full_name, email, phone, points)
VALUES
(1, 'Nguyen Van A', 'anv@gmail.com', '901234567', 150),
(2, 'Tran Thi B', 'btt@gmail.com', '912345678', 500),
(3, 'Le Van C', 'cle@yahoo.com', '922334455', 0),
(4, 'Pham Minh D', 'dpham@hotmail.com', '933445566', 1000),
(5, 'Hoang Anh E', 'ehoang@gmail.com', '944556677', 20);

INSERT INTO Guest_Profiles
(profile_id, guest_id, address, birthday, national_id)
VALUES
(101, 1, '123 Le Loi, Q1, HCM', '1990-05-15', '1234'),
(102, 2, '456 Nguyen Hue, Q1, HCM', '1985-10-20', '2345'),
(103, 3, '789 Phan Chu Trinh, Da Nang', '1995-12-17', '3456'),
(104, 4, '101 Hoang Hoa Tham, Ha Noi', '1988-03-25', '4567'),
(105, 5, '202 Tran Hung Dao, Can Tho', '2000-10-07', '5678');

INSERT INTO Rooms
(room_id, room_name, room_type, price_per_night, room_status)
VALUES
(1, 'Room 101', 'Standard', 1000000, 'Available'),
(2, 'Room 202', 'Deluxe', 5000000, 'Occupied'),
(3, 'Room 303', 'Suite', 50000000, 'Available'),
(4, 'Room 104', 'Standard', 0.01, 'Occupied'),
(5, 'Room 205', 'Deluxe', 20, 'Maintenance');


INSERT INTO Bookings
(booking_id, guest_id, room_id, check_in_date,
 check_out_date, total_charge, booking_status)
VALUES
(1001, 1, 1, '2023-11-15 10:30:00',
 '2023-11-18 12:00:00', 35500000, 'Completed'),
(1002, 2, 2, '2023-12-01 14:20:00',
 '2023-12-04 12:00:00', 28000000, 'Completed'),
(1003, 1, 3, '2024-01-10 09:15:00',
 '2024-01-11 12:00:00', 5000000, 'Pending'),
(1004, 3, 4, '2023-05-20 16:45:00',
 '2023-05-22 12:00:00', 7000000, 'Cancelled'),
(1005, 4, 2, '2024-01-18 11:00:00',
 '2024-01-20 12:00:00', 1200000, 'Completed');

INSERT INTO Room_Log
(log_id, room_id, action_type, change_note, logged_at)
VALUES
(1, 1, 'Check-in', 'Guest checked in', '2023-10-01 08:00:00'),
(2, 1, 'Check-out', 'Guest checked out', '2023-11-15 12:00:00'),
(3, 4, 'Maintenance', 'Room reported as damaged', '2023-11-20 09:00:00'),
(4, 2, 'Check-in', 'New guest arrival', '2023-11-25 14:00:00'),
(5, 3, 'Maintenance', 'Scheduled maintenance', '2023-12-01 10:00:00');
SET SQL_SAFE_UPDATES = 0;
update Guests
set points = points + 200
where email like "%@gmail.com";


DELETE FROM Room_Log
WHERE logged_at < '2023-11-10';

-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN
-- cau 1
select  r.room_name,r.price_per_night, r.room_status
from rooms r
where r.price_per_night > 1000000 or r.room_status = 'Maintenance' or r.room_type = 'Suite';

-- cau 2
select g.full_name,g.email
from guests g
where g.email like "%@gmail.com" and g.points between 50 and 300;


-- cau 3
select b.booking_id, b.guest_id, b.room_id, b.check_in_date,
 b.check_out_date, b.total_charge, b.booking_status
from bookings b
order by total_charge desc
limit 3 offset 1;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO
-- cau 1
select g.full_name, gp.national_id, b.booking_id, b.check_in_date,b.total_charge
from guests g join Guest_Profiles gp on g.guest_id = gp.guest_id 
	              join bookings b on g.guest_id = b.guest_id;

-- cau 2
select g.full_name,g.email
from guests g join bookings b on g.guest_id =b.guest_id 
where b.total_charge > 20000000 and b.booking_status like 'Completed';

-- cau 3
SELECT r.room_id,
       r.room_name,
       r.room_type,
       r.price_per_night,
       r.room_status
FROM Rooms r JOIN Bookings b ON r.room_id = b.room_id
WHERE b.booking_status = 'Completed'
AND r.price_per_night = (
    SELECT MAX(r2.price_per_night)  
    FROM Rooms r2 JOIN Bookings b2 ON r2.room_id = b2.room_id
    WHERE b2.booking_status = 'Completed'
);

-- PHẦN 4: INDEX VÀ VIEW 
-- cau 1
CREATE INDEX idx_booking_status_date on bookings(booking_status,created_at);

-- cau 2 
CREATE VIEW vw_guest_booking_stats AS
SELECT g.full_name AS guest_name,COUNT(b.booking_id),SUM(b.total_charge) 
FROM Guests g JOIN Bookings b ON g.guest_id = b.guest_id
WHERE b.booking_status like 'Completed' or b.booking_status like 'Pending'
GROUP BY g.guest_id, g.full_name;

-- PHẦN 5: STORED PROCEDURE 
-- cau 1
-- Lấy thông tin tất cả các phòng
delimiter //
CREATE PROCEDURE select_room ()
	begin
		select * from rooms ;
	end //
delimiter ;

call select_room();

-- Lấy thông tin phòng theo mã phòng
DELIMITER //
CREATE PROCEDURE select_room_id(p_room_id INT)
BEGIN
	SELECT * FROM rooms WHERE room_id = p_room_id;
END //
DELIMITER ;

call select_room_id(1);

-- Thêm mới một phòng
DELIMITER //
CREATE PROCEDURE insert_rooms(
    p_room_id INT ,
    p_room_name VARCHAR(50) ,
    p_room_type VARCHAR(50),
    p_price_per_night DECIMAL(12,2),
    p_room_status VARCHAR(30)
)
BEGIN
	INSERT INTO rooms(room_id, room_name, room_type, price_per_night, room_status)
    VALUES(p_room_id, p_room_name, p_room_type, p_price_per_night, p_room_status);
END //
DELIMITER ;


-- Cập nhật thông tin một phòng 

DELIMITER //
CREATE PROCEDURE update_rooms(
	p_room_id INT	,
    p_room_name VARCHAR(50) ,
    p_room_type VARCHAR(50),
    p_price_per_night DECIMAL(12,2),
    p_room_status VARCHAR(30)
)
BEGIN
	update rooms
    set room_name =p_room_name,
        room_type = p_room_type,
        price_per_night = p_price_per_night,
        room_status = p_room_status 
	where room_id = p_room_id ;
END //
DELIMITER ;

call update_rooms(1,'phong vip','phong type','12345678','veres');


-- Xóa một phòng, trưrước khi xóa cần kiểm tra phòng có xóa được không, nếu không xóa được thì không thực hiện xóa

DELIMITER //

CREATE PROCEDURE delete_room(p_room_id INT)
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Bookings
        WHERE room_id = p_room_id
        AND booking_status IN ('Pending', 'Completed')
    ) THEN
        SELECT 'Khong the xoa phong vi phong dang duoc su dung hoac da co lich dat.' AS message;
    ELSE
        DELETE FROM Rooms
        WHERE room_id = p_room_id;
        SELECT 'Xoa phong thanh cong.' AS message;
    END IF;
END //
DELIMITER ;

-- cau 2

DELIMITER //
CREATE PROCEDURE sp_get_room_status(
    IN p_room_id INT
)
BEGIN
    DECLARE v_status VARCHAR(30);
    SELECT room_status
    INTO v_status
    FROM Rooms
    WHERE room_id = p_room_id;
    IF v_status = 'Available' THEN
        SELECT 'Phong trong' AS message;
    ELSEIF v_status = 'Occupied' THEN
        SELECT 'Dang co khach' AS message;
    ELSEIF v_status = 'Maintenance' THEN
        SELECT 'Bao tri' AS message;
    ELSE
        SELECT 'Khong tim thay phong' AS message;
    END IF;
END //
DELIMITER ;

CALL sp_get_room_status(1);

-- cau 3

DELIMITER //
CREATE PROCEDURE sp_cancel_booking(
    IN p_booking_id INT
)
BEGIN
    DECLARE v_room_id INT;
    
    SELECT room_id
    INTO v_room_id
    FROM Bookings
    WHERE booking_id = p_booking_id;

    UPDATE Bookings
    SET booking_status = 'Cancelled'
    WHERE booking_id = p_booking_id;

    UPDATE Rooms
    SET room_status = 'Available'
    WHERE room_id = v_room_id;

    INSERT INTO Room_Log(
        log_id,
        room_id,
        action_type,
        change_note,
        logged_at
    )
    VALUES (
        FLOOR(RAND() * 10000),
        v_room_id,
        'Cancelled',
        'Booking cancelled',
        NOW()
    );
END //
DELIMITER ;

CALL sp_cancel_booking(1001);