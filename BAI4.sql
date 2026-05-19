
-- BÀI NÀY PHẢI TẠO 2 TRIGGER


-- 1. Trigger cho thao tác THÊM MỚI (INSERT)
DELIMITER //
CREATE TRIGGER trg_Check_DoubleBooking_Insert
BEFORE INSERT ON appointments
FOR EACH ROW
BEGIN
	-- kiểm tra xem bác sĩ CÓ LỊCH TRÙNG GIỜ MÀ CHƯA BỊ HỦY KHÔNG
    IF EXISTS (
		SELECT 1 
        FROM appointments 
        WHERE	doctor_id = NEW.doctor_id
        AND appointment_date = NEW.appointment_date
        AND status <> 'Cancelled'
    ) THEN
		SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
	END IF;
END //


-- 2. TRIGGER UPDATE GIỜ VÀ STATUS
CREATE TRIGGER trg_Check_DoubleBooking_Update
BEFORE UPDATE ON appointments
FOR EACH ROW
BEGIN
	
    IF EXISTS(
		SELECT 1 
        FROM appointments 
        WHERE doctor_id = NEW.doctor_id
        AND appointment_date = NEW.appointment_date
        AND appointment_id <> OLD.appointment_id
        AND status <> 'Cancelled'
    ) THEN
		SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
	END IF;
END //
DELIMITER ;


-- Kịch bản 1: Lịch mới vào khung giờ hoàn toàn trống -> THÀNH CÔNG
INSERT INTO Appointments (appointment_id, doctor_id, patient_id, appointment_date, status) 
VALUES (107, 101, 'BN002', '2026-06-15 10:00:00', 'Pending');

-- Kịch bản 2: Lịch mới trùng giờ với ca 'Pending' của cùng bác sĩ đó -> BỊ CHẶN & BÁO LỖI
INSERT INTO Appointments (appointment_id, doctor_id, patient_id, appointment_date, status) 
VALUES (108, 102, 'BN003', '2026-06-15 10:00:00', 'Pending');

-- Kịch bản 3: Lịch mới vào khung giờ đã có ca 'Cancelled' -> THÀNH CÔNG (Ngoại lệ 1)
-- (Giả sử lúc 08:00 đã có 1 ca bị hủy)
INSERT INTO Appointments (appointment_id, doctor_id, patient_id, appointment_date, status) 
VALUES (107, 103, 'BN004', '2026-06-15 08:00:00', 'Pending');

-- Kịch bản 4: Cập nhật trạng thái ca khám từ 'Pending' sang 'Completed' -> THÀNH CÔNG (Ngoại lệ 2)
UPDATE Appointments 
SET status = 'Completed' 
WHERE appointment_id = 105; 
-- (Chỗ này update thẳng cái ID 105 vừa thêm ở kịch bản 1 cho nó gọn nhẹ ông nhé)