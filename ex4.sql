-- ==================================================
-- PHẦN 1: KHỞI TẠO DATABASE VÀ CẤU TRÚC BẢNG HỆ THỐNG
-- ==================================================

DROP DATABASE IF EXISTS RikkeiClinicDB;
CREATE DATABASE RikkeiClinicDB;
USE RikkeiClinicDB;

-- 1. Bảng Bệnh nhân (Patients)
CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    date_of_birth DATE
);

-- 2. Bảng Nhân sự / Bác sĩ (Employees)
CREATE TABLE Employees (
    employee_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    position VARCHAR(50) NOT NULL,
    salary DECIMAL(18,2) NOT NULL
);

-- 3. Bảng Khoa (Departments)
CREATE TABLE Departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL
);

-- 4. Bảng Giường bệnh (Beds)
CREATE TABLE Beds (
    bed_id INT PRIMARY KEY,
    dept_id INT NOT NULL,
    patient_id INT DEFAULT NULL,
    FOREIGN KEY (dept_id) REFERENCES Departments(dept_id),
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

-- 5. Bảng Lịch khám (Appointments)
CREATE TABLE Appointments (
    appointment_id INT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Employees(employee_id)
);

-- 6. Bảng Kho Vật tư Y tế (Inventory)
CREATE TABLE Inventory (
    item_id INT PRIMARY KEY,
    item_name VARCHAR(100) NOT NULL,
    stock_quantity INT NOT NULL DEFAULT 0
);

-- 7. Bảng Kho Thuốc (Medicines)
CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(18,2) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

-- 8. Bảng Công nợ Bệnh nhân (Patient_Invoices)
CREATE TABLE Patient_Invoices (
    patient_id INT PRIMARY KEY,
    total_due DECIMAL(18,2) NOT NULL DEFAULT 0,
    last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

-- 9. Bảng Sản phẩm (Products)
CREATE TABLE Products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    price DECIMAL(18,2) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

-- 10. Bảng Dịch vụ khám (Services) 
CREATE TABLE Services (
    service_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(18,2) NOT NULL
);

-- 11. Bảng Ví điện tử (Wallets) 
CREATE TABLE Wallets (
    patient_id INT PRIMARY KEY,
    balance DECIMAL(18,2) NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'Active',
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

-- 12. Bảng Lịch sử sử dụng dịch vụ (Service_Usages) 
CREATE TABLE Service_Usages (
    usage_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    service_id INT NOT NULL,
    actual_price DECIMAL(18,2) DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (service_id) REFERENCES Services(service_id)
);

-- 13. Bảng Nhật ký biến động giá thuốc (Bổ sung từ bài trước)
CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(18,2) NOT NULL,
    new_price DECIMAL(18,2) NOT NULL,
    change_type VARCHAR(20) NOT NULL,
    price_difference DECIMAL(18,2) NOT NULL,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (medicine_id) REFERENCES Medicines(medicine_id) ON DELETE CASCADE
);


-- ==================================================
-- PHẦN 2: CHÈN DỮ LIỆU MẪU BAN ĐẦU
-- ==================================================

INSERT INTO Patients (patient_id, full_name, phone, date_of_birth) VALUES
(1, 'Nguyen Van An', '0901111222', '1990-05-15'),
(2, 'Tran Thi Binh', '0912222333', '1985-08-20'),
(3, 'Le Hoang Cuong', '0923333444', '2000-12-01');

INSERT INTO Employees (employee_id, full_name, position, salary) VALUES
(101, 'Dr. Hoang Minh', 'Doctor', 20000.00),
(102, 'Dr. Lan Anh', 'Doctor', 25000.00),
(103, 'Nurse Thu Ha', 'Nurse', 12000.00);

INSERT INTO Departments (dept_id, dept_name) VALUES
(1, 'Khoa Ngoai'), (2, 'Khoa Noi'), (3, 'Khoa ICU');

INSERT INTO Beds (bed_id, dept_id, patient_id) VALUES
(101, 1, 1), (201, 2, NULL), (301, 3, 2);

-- GỐC DỮ LIỆU APPOINTMENTS:
-- Bác sĩ 101 có lịch bận vào lúc: '2026-06-10 08:30:00' (Trạng thái: Pending)
-- Bác sĩ 101 có lịch đã hủy vào lúc: '2026-05-02 10:00:00' (Trạng thái: Cancelled)
INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status) VALUES
(104, 1, 101, '2026-06-10 08:30:00', 'Pending'),
(105, 2, 102, '2026-05-01 09:00:00', 'Completed'),
(106, 3, 101, '2026-05-02 10:00:00', 'Cancelled');

INSERT INTO Inventory (item_id, item_name, stock_quantity) VALUES
(10, 'Khau trang y te N95', 1000), (11, 'Gang tay vo trung', 500), (12, 'Dung dich sat khuan', 200);

INSERT INTO Medicines (medicine_id, name, price, stock) VALUES
(1, 'Amoxicillin 500mg', 15000.00, 100), (2, 'Panadol Extra', 5000.00, 50);

INSERT INTO Patient_Invoices (patient_id, total_due) VALUES (1, 1500000.00), (2, 0), (3, 0);
INSERT INTO Products (name, price, stock) VALUES ('May do huyet ap Omron', 850000.00, 20), ('May do duong huyet', 450000.00, 15);
INSERT INTO Services (service_id, name, price) VALUES (1, 'Sieu am o bung', 200000.00), (2, 'Xet nghiem mau', 150000.00), (3, 'Chup X-Quang', 250000.00);
INSERT INTO Wallets (patient_id, balance, status) VALUES (1, 500000.00, 'Active'), (2, 50000.00, 'Active'), (3, 1000000.00, 'Inactive');


-- ==================================================
-- PHẦN 3: ĐỊNH NGHĨA CÁC TRIGGER ĐÃ CÓ TRƯỚC ĐÓ
-- ==================================================

DELIMITER //
-- Chặn dời lịch về quá khứ
CREATE TRIGGER PreventPastAppointments BEFORE UPDATE ON Appointments FOR EACH ROW
BEGIN
    IF NEW.appointment_date < NOW() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: Không thể đặt lịch khám vào thời điểm trong quá khứ!';
    END IF;
END //

-- Khóa dữ liệu lịch đã khám xong
CREATE TRIGGER PreventStatusRevert BEFORE UPDATE ON Appointments FOR EACH ROW
BEGIN
    IF OLD.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: Hồ sơ lịch khám đã hoàn thành (Completed), không được phép chỉnh sửa dữ liệu!';
    END IF;
END //

-- Theo dõi biến động giá thuốc
CREATE TRIGGER TrackMedicinePriceChanges BEFORE UPDATE ON Medicines FOR EACH ROW
BEGIN
    DECLARE diff DECIMAL(18,2); DECLARE v_type VARCHAR(20);
    IF NEW.price <= 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: Trị giá thuốc mới không hợp lệ'; END IF;
    IF NEW.price <> OLD.price THEN
        IF NEW.price > OLD.price THEN SET diff = NEW.price - OLD.price, v_type = 'TĂNG GIÁ';
        ELSE SET diff = OLD.price - NEW.price, v_type = 'GIẢM GIÁ'; END IF;
        INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, change_type, price_difference)
        VALUES (OLD.medicine_id, OLD.price, NEW.price, v_type, diff);
    END IF;
END //
DELIMITER ;


-- ==================================================
-- CẬP NHẬT MỚI: CÁC TRIGGER CHỐNG TRÙNG LỊCH BÁC SĨ
-- ==================================================

DROP TRIGGER IF EXISTS PreventDoubleBookingInsert;
DROP TRIGGER IF EXISTS PreventDoubleBookingUpdate;

DELIMITER //

-- 1. Xử lý khi thêm mới lịch khám (INSERT)
CREATE TRIGGER PreventDoubleBookingInsert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN
    DECLARE v_count INT;

    -- Đếm số ca khám trùng lịch của cùng bác sĩ (Bỏ qua các ca đã hủy)
    SELECT COUNT(*) INTO v_count
    FROM Appointments
    WHERE doctor_id = NEW.doctor_id
      AND appointment_date = NEW.appointment_date
      AND status <> 'Cancelled';

    IF v_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này!';
    END IF;
END //


-- 2. Xử lý khi điều chỉnh lịch khám cũ (UPDATE)
CREATE TRIGGER PreventDoubleBookingUpdate
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    DECLARE v_count INT;

    -- Đếm số ca khám trùng lịch (Bỏ qua ca đã hủy VÀ bỏ qua chính nó - Ngoại lệ 2)
    SELECT COUNT(*) INTO v_count
    FROM Appointments
    WHERE doctor_id = NEW.doctor_id
      AND appointment_date = NEW.appointment_date
      AND status <> 'Cancelled'
      AND appointment_id <> OLD.appointment_id;

    IF v_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này!';
    END IF;
END //

DELIMITER ;


-- ==================================================
-- PHẦN 4: KỊCH BẢN KIỂM THỬ (TEST CASES)
-- ==================================================

-- [Kịch bản 1]: Thêm lịch mới vào khung giờ hoàn toàn trống -> THÀNH CÔNG
-- Bác sĩ 101 trống lịch lúc 14:00 ngày 15/06/2026
INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status)
VALUES (107, 2, 101, '2026-06-15 14:00:00', 'Pending');


-- [Kịch bản 2]: Thêm lịch mới trùng vào giờ đang có ca 'Pending' -> BỊ CHẶN & BÁO LỖI
-- Thử thêm ca 108 cho Bác sĩ 101 vào lúc 08:30 ngày 10/06/2026 (Trùng lịch với ca 104 đang Pending)
-- Câu lệnh dưới đây sẽ bị hệ thống báo lỗi: "Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này!"
-- INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status) VALUES (108, 3, 101, '2026-06-10 08:30:00', 'Pending');


-- [Kịch bản 3]: Thêm lịch mới trùng vào giờ đang có ca 'Cancelled' -> THÀNH CÔNG
-- Ca 106 của Bác sĩ 101 vào ngày '2026-05-02 10:00:00' đã hủy, giờ này được coi là trống.
INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status)
VALUES (109, 3, 101, '2026-05-02 10:00:00', 'Pending');


-- [Kịch bản 4]: Cập nhật trạng thái của chính ca khám đó -> THÀNH CÔNG (Vượt qua ngoại lệ 2)
-- Sửa ca 104 (đang lúc 08:30) từ 'Pending' sang 'Completed' mà không lo bị nhận diện nhầm là trùng với chính nó.
UPDATE Appointments 
SET status = 'Completed' 
WHERE appointment_id = 104;


-- ==================================================
-- CÂU LỆNH KIỂM TRA TOÀN BỘ KẾT QUẢ DỮ LIỆU
-- ==================================================
SELECT * FROM Appointments;