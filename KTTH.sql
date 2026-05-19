
DROP DATABASE IF EXISTS StudentManagement;
CREATE DATABASE StudentManagement;
USE StudentManagement;

CREATE TABLE students (
    student_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    total_debt DECIMAL(10,2) DEFAULT 0
);

CREATE TABLE subjects (
    subject_id VARCHAR(5) PRIMARY KEY,
    subject_name VARCHAR(50) NOT NULL,
    credits INT CHECK (credits > 0)
);

CREATE TABLE grades (
    student_id VARCHAR(5),
    subject_id VARCHAR(5),
    score DECIMAL(4,2) CHECK (score BETWEEN 0 AND 10),
    PRIMARY KEY (student_id, subject_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
);

CREATE TABLE grade_log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(5),
    old_score DECIMAL(4,2),
    new_score DECIMAL(4,2),
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(student_id)
);

-- PHẦN A - CÂU 1: Trigger kiểm tra điểm hợp lệ
DELIMITER //
CREATE TRIGGER tg_check_score
BEFORE INSERT ON grades
FOR EACH ROW
BEGIN
    IF NEW.score < 0 THEN
        SET NEW.score = 0;
    ELSEIF NEW.score > 10 THEN
        SET NEW.score = 10;
    END IF;
END //
DELIMITER ;

-- PHẦN B - CÂU 3: Trigger lưu lịch sử sửa điểm
DELIMITER //
CREATE TRIGGER tg_log_grade_update
AFTER UPDATE ON grades
FOR EACH ROW
BEGIN
    IF OLD.score != NEW.score THEN
        INSERT INTO grade_log (student_id, old_score, new_score, change_date)
        VALUES (NEW.student_id, OLD.score, NEW.score, NOW());
    END IF;
END //
DELIMITER ;

-- PHẦN C - CÂU 5: Trigger ngăn sửa điểm khi đã qua môn
DELIMITER //
CREATE TRIGGER tg_prevent_pass_update
BEFORE UPDATE ON grades
FOR EACH ROW
BEGIN
    IF OLD.score >= 4.0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Loi: Sinh vien da qua mon, khong duoc phep sua diem!';
    END IF;
END //
DELIMITER ;

-- PHẦN B - CÂU 4: Procedure đóng học phí
DELIMITER //
CREATE PROCEDURE sp_pay_tuition()
BEGIN
    DECLARE current_debt DECIMAL(10,2);
    START TRANSACTION;

    UPDATE students 
    SET total_debt = total_debt - 2000000 
    WHERE student_id = 'SV01';

    SELECT total_debt INTO current_debt 
    FROM students 
    WHERE student_id = 'SV01';

    IF current_debt < 0 THEN
        ROLLBACK;
    ELSE
        COMMIT;
    END IF;
END //
DELIMITER ;

INSERT INTO students (student_id, full_name, total_debt) VALUES 
('SV01', 'Nguyen Van A', 5000000),
('SV03', 'Tran Thi C', 0),
('SV04', 'Le Van D', 1500000);


INSERT INTO subjects (subject_id, subject_name, credits) VALUES 
('IT01', 'Co So Du Lieu', 3),
('IT02', 'Lap Trinh C', 3),
('IT03', 'Ky Nang Mem', 2);

INSERT INTO grades (student_id, subject_id, score) VALUES 
('SV01', 'IT01', 3.5),
('SV03', 'IT02', 8.5),
('SV04', 'IT01', 9.0); 

-- Bảng grade_log (Giả lập sẵn 1 dòng lịch sử sửa điểm)
INSERT INTO grade_log (student_id, old_score, new_score, change_date) VALUES 
('SV01', 2.0, 3.5, '2026-05-18 10:00:00');

-- 4. THỰC THI SCRIPT CÂU 2 (TRANSACTION THÊM SV02)
START TRANSACTION;

INSERT INTO students (student_id, full_name, total_debt) 
VALUES ('SV02', 'Ha Bich Ngoc', 0);

UPDATE students 
SET total_debt = 5000000 
WHERE student_id = 'SV02';

COMMIT;