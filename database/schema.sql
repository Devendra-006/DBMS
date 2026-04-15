-- Submission SQL (MySQL 8) - includes advanced SQL requirements

CREATE DATABASE IF NOT EXISTS sms_db;
USE sms_db;

CREATE TABLE IF NOT EXISTS users (
  user_id INT PRIMARY KEY AUTO_INCREMENT,
  username VARCHAR(50) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,  -- JDBC version uses plain text for simplicity
  role ENUM('ADMIN', 'TEACHER', 'STUDENT') NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS students (
  student_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT UNIQUE,
  name VARCHAR(100) NOT NULL,
  roll_no VARCHAR(20) UNIQUE NOT NULL,
  email VARCHAR(80) UNIQUE NOT NULL,
  phone VARCHAR(15),
  course VARCHAR(50) NOT NULL,
  batch_year INT NOT NULL,
  blood_group VARCHAR(5),
  date_of_birth DATE,
  FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE IF NOT EXISTS teachers (
  teacher_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT UNIQUE,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(80) UNIQUE NOT NULL,
  department VARCHAR(50),
  subject VARCHAR(50),
  FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE IF NOT EXISTS attendance (
  attendance_id INT PRIMARY KEY AUTO_INCREMENT,
  student_id INT NOT NULL,
  teacher_id INT,
  subject VARCHAR(50),
  attendance_date DATE NOT NULL,
  status ENUM('Present', 'Absent') NOT NULL,
  FOREIGN KEY (student_id) REFERENCES students(student_id),
  FOREIGN KEY (teacher_id) REFERENCES teachers(teacher_id)
);

CREATE TABLE IF NOT EXISTS marks (
  mark_id INT PRIMARY KEY AUTO_INCREMENT,
  student_id INT NOT NULL,
  teacher_id INT,
  subject VARCHAR(50) NOT NULL,
  exam_type ENUM('Internal', 'Midterm', 'Final') NOT NULL,
  marks_obtained DECIMAL(5,2) CHECK (marks_obtained BETWEEN 0 AND 100),
  max_marks DECIMAL(5,2) DEFAULT 100,
  exam_date DATE,
  FOREIGN KEY (student_id) REFERENCES students(student_id),
  FOREIGN KEY (teacher_id) REFERENCES teachers(teacher_id)
);

CREATE TABLE IF NOT EXISTS student_leaves (
  leave_id INT PRIMARY KEY AUTO_INCREMENT,
  student_id INT NOT NULL,
  from_date DATE NOT NULL,
  to_date DATE NOT NULL,
  reason VARCHAR(300) NOT NULL,
  status ENUM('Pending', 'Approved', 'Rejected') DEFAULT 'Pending',
  reviewed_by INT,
  applied_on TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  reviewed_on TIMESTAMP NULL,
  FOREIGN KEY (student_id) REFERENCES students(student_id),
  FOREIGN KEY (reviewed_by) REFERENCES teachers(teacher_id)
);

CREATE TABLE IF NOT EXISTS fees (
  fee_id INT PRIMARY KEY AUTO_INCREMENT,
  student_id INT NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  due_date DATE NOT NULL,
  paid_date DATE NULL,
  status ENUM('Paid', 'Unpaid', 'Overdue') DEFAULT 'Unpaid',
  semester INT NOT NULL,
  FOREIGN KEY (student_id) REFERENCES students(student_id)
);

CREATE TABLE IF NOT EXISTS library_records (
  record_id INT PRIMARY KEY AUTO_INCREMENT,
  student_id INT NOT NULL,
  book_name VARCHAR(150) NOT NULL,
  book_isbn VARCHAR(30),
  issue_date DATE NOT NULL,
  due_date DATE NOT NULL,
  return_date DATE NULL,
  fine_amount DECIMAL(6,2) DEFAULT 0.00,
  fine_paid BOOLEAN DEFAULT FALSE,
  FOREIGN KEY (student_id) REFERENCES students(student_id)
);

-- (Optional) Activity log table for transaction demo
CREATE TABLE IF NOT EXISTS activity_log_mysql (
  id INT PRIMARY KEY AUTO_INCREMENT,
  action VARCHAR(200) NOT NULL,
  performed_by VARCHAR(50),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Views
CREATE OR REPLACE VIEW student_performance AS
SELECT s.student_id, s.name, s.roll_no, s.course, s.batch_year,
  AVG(m.marks_obtained) AS avg_marks,
  COUNT(CASE WHEN a.status='Present' THEN 1 END) * 100.0 / NULLIF(COUNT(a.attendance_id), 0) AS attendance_pct
FROM students s
LEFT JOIN marks m ON s.student_id = m.student_id
LEFT JOIN attendance a ON s.student_id = a.student_id
GROUP BY s.student_id;

CREATE OR REPLACE VIEW overdue_fees AS
SELECT s.name, s.roll_no, f.amount, f.due_date, DATEDIFF(CURDATE(), f.due_date) AS days_overdue
FROM fees f
JOIN students s ON f.student_id = s.student_id
WHERE f.status = 'Unpaid' AND f.due_date < CURDATE();

-- Indexes
CREATE INDEX idx_student_batch ON students(batch_year);
CREATE INDEX idx_marks_subject ON marks(subject);
CREATE INDEX idx_attendance_date ON attendance(attendance_date);

-- Stored Procedure
DROP PROCEDURE IF EXISTS UpdateOverdueFees;
DELIMITER //
CREATE PROCEDURE UpdateOverdueFees()
BEGIN
  UPDATE fees
  SET status = 'Overdue'
  WHERE status = 'Unpaid' AND due_date < CURDATE();
END //
DELIMITER ;

-- Function
DROP FUNCTION IF EXISTS CalculateFine;
DELIMITER //
CREATE FUNCTION CalculateFine(due DATE, returned DATE)
RETURNS DECIMAL(6,2) DETERMINISTIC
BEGIN
  DECLARE days_late INT;
  IF returned > due THEN
    SET days_late = DATEDIFF(returned, due);
    RETURN days_late * 5.00;
  ELSE
    RETURN 0.00;
  END IF;
END //
DELIMITER ;

-- Trigger
DROP TRIGGER IF EXISTS after_book_return;
DELIMITER //
CREATE TRIGGER after_book_return
AFTER UPDATE ON library_records
FOR EACH ROW
BEGIN
  IF NEW.return_date IS NOT NULL AND OLD.return_date IS NULL THEN
    UPDATE library_records
    SET fine_amount = CalculateFine(NEW.due_date, NEW.return_date)
    WHERE record_id = NEW.record_id;
  END IF;
END //
DELIMITER ;

