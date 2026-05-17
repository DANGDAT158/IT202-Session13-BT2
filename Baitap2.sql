-- Xóa database cũ nếu đã tồn tại
	DROP DATABASE IF EXISTS RikkeiClinicDB;

	-- Tạo database mới
	CREATE DATABASE RikkeiClinicDB;

	USE RikkeiClinicDB;

	-- Tạo bảng Appointments
	CREATE TABLE Appointments (
		appointment_id INT PRIMARY KEY,
		patient_name VARCHAR(100),
		appointment_date DATETIME,
		status VARCHAR(50)
	);

	-- Dữ liệu mẫu
	INSERT INTO Appointments
	VALUES
	(101, 'Nguyen Van A', '2026-06-20 09:00:00', 'Pending'),
	(102, 'Tran Thi B', '2026-06-21 10:00:00', 'Completed'),
	(103, 'Le Van C', '2026-06-22 14:00:00', 'Pending'),
	(104, 'Pham Thi D', '2026-06-23 15:00:00', 'Pending');

	-- =====================================
	-- Trigger cũ bị sai logic
	-- =====================================
	DELIMITER //

	CREATE TRIGGER PreventStatusRevert
	BEFORE UPDATE ON Appointments
	FOR EACH ROW
	BEGIN

		IF NEW.status = 'Completed' THEN
			SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Lỗi: Không được phép thao tác trên lịch khám này!';
		END IF;

	END //

	DELIMITER ;

	-- =====================================
	-- Test lỗi trigger cũ
	-- Chuyển Pending -> Completed
	-- Nhưng vẫn bị chặn sai
	-- =====================================
	UPDATE Appointments
	SET status = 'Completed'
	WHERE appointment_id = 104;

	-- Giải thích:
	-- Phải dùng OLD.status
	-- Vì OLD là trạng thái trước UPDATE
	-- Cần kiểm tra lịch khám trước đó đã Completed hay chưa

	-- =====================================
	-- Xóa trigger cũ
	-- =====================================
	DROP TRIGGER IF EXISTS PreventStatusRevert;

	-- =====================================
	-- Trigger mới đúng logic
	-- =====================================
	DELIMITER //

	CREATE TRIGGER PreventStatusRevert
	BEFORE UPDATE ON Appointments
	FOR EACH ROW
	BEGIN

		IF OLD.status = 'Completed' THEN
			SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Lỗi: Không thể thay đổi lịch khám đã Completed!';
		END IF;

	END //

	DELIMITER ;

	-- =====================================
	-- Test hợp lệ
	-- Pending -> Completed
	-- Được phép
	-- =====================================
	UPDATE Appointments
	SET status = 'Completed'
	WHERE appointment_id = 104;

	-- =====================================
	-- Test bị chặn
	-- Completed -> Pending
	-- Không được phép
	-- =====================================
	UPDATE Appointments
	SET status = 'Pending'
	WHERE appointment_id = 104;

	-- Xem kết quả
	SELECT * FROM Appointments;