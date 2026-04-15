USE sms_db;

-- Users (plain-text passwords for simple JDBC demo)
INSERT IGNORE INTO users (user_id, username, password, role) VALUES
  (1, 'admin', 'admin123', 'ADMIN'),
  (2, 'teacher1', 'teacher123', 'TEACHER'),
  (3, 'student1', 'student123', 'STUDENT');

INSERT IGNORE INTO teachers (teacher_id, user_id, name, email, department, subject) VALUES
  (1, 2, 'Anita Verma', 'anita.verma@example.com', 'CSE', 'DBMS');

INSERT IGNORE INTO students (student_id, user_id, name, roll_no, email, phone, course, batch_year, blood_group, date_of_birth) VALUES
  (1, 3, 'Rahul Sharma', 'CS2024001', 'rahul.sharma@example.com', '9999999999', 'B.Tech CSE', 2024, 'O+', '2005-03-12');

INSERT IGNORE INTO attendance (attendance_id, student_id, teacher_id, subject, attendance_date, status) VALUES
  (1, 1, 1, 'DBMS', CURDATE() - INTERVAL 2 DAY, 'Present'),
  (2, 1, 1, 'DBMS', CURDATE() - INTERVAL 1 DAY, 'Absent');

INSERT IGNORE INTO marks (mark_id, student_id, teacher_id, subject, exam_type, marks_obtained, max_marks, exam_date) VALUES
  (1, 1, 1, 'DBMS', 'Internal', 78.00, 100.00, CURDATE() - INTERVAL 7 DAY);

INSERT IGNORE INTO fees (fee_id, student_id, amount, due_date, paid_date, status, semester) VALUES
  (1, 1, 25000.00, CURDATE() - INTERVAL 10 DAY, NULL, 'Overdue', 1);

INSERT IGNORE INTO library_records (record_id, student_id, book_name, book_isbn, issue_date, due_date, return_date, fine_amount, fine_paid) VALUES
  (1, 1, 'Database System Concepts', '9780073523323', CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 5 DAY, NULL, 0.00, FALSE);

