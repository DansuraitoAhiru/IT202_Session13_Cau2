USE RikkeiClinicDB;

CREATE TABLE Appointments (
    appointment_id INT PRIMARY KEY,
    patient_id INT NOT NULL,
    appointment_date DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending', -- 'Pending', 'Completed', 'Cancelled'
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

INSERT INTO Appointments (appointment_id, patient_id, appointment_date, status) 
VALUES
	(104, 1, '2026-06-10 08:30:00', 'Pending'),
	(105, 2, '2026-05-01 09:00:00', 'Completed'),
	(106, 3, '2026-05-02 10:00:00', 'Cancelled');

-- code gốc
DELIMITER //

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    -- Lỗi logic: Dùng NEW thay vì OLD khiến toàn bộ hệ thống bị "tê liệt"
    IF NEW.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Không được phép thao tác trên lịch khám này!';
    END IF;
END //

DELIMITER ;

-- phần A
-- test lỗi
update Appointments
set status = 'COMPLETED'
where appointment_id = 104;
-- sau khi chạy, trả về tb: Error Code: 1644. Lỗi: Không thể đặt lịch khám vào thời điểm trong quá khứ!

-- lỗi ở đây là dùng NEW.status sẽ lấy dữ liệu mới nhập vào để so sánh trong khi ta cần ktra trạng thái cũ và đổi trạng thái cũ thành trạng thái mới

-- phần B: sửa
drop trigger if exists PreventStatusRevert;

DELIMITER //

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    IF OLD.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Không được phép thao tác trên lịch khám này!';
    END IF;
END //

DELIMITER ;

update Appointments
set status = 'Completed'
where appointment_id = 104;
select * from Appointments;
-- lệnh thực thi bth
