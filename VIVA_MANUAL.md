## Student Management System - Viva Manual (JDBC Edition)

This guide is designed so you can confidently explain architecture, SQL, code flow, and answer examiner questions.

---

## 1) One-line Project Summary

"This is a role-based Student Management System built using Java Servlets, JSP, and JDBC with MySQL. It implements academic operations like attendance, marks, leaves, fees, library tracking, and advanced DBMS concepts such as views, procedure, function, trigger, indexes, and transactions."

---

## 2) Why this technology stack?

### Why Servlet + JSP + JDBC?
- Matches syllabus strongly: Java OOP + JDBC + SQL.
- Easy to understand request-response cycle.
- Good for viva because every query is visible in code.
- No framework magic; direct explanation possible.

### Why MySQL?
- Widely used RDBMS.
- Supports all required advanced SQL objects.

---

## 3) High-Level Architecture

1. Browser sends request to servlet (`/admin`, `/teacher`, `/student`, `/auth/*`).
2. Servlet checks role (via `AuthFilter` + session).
3. Servlet calls `Dao` method.
4. `Dao` executes JDBC query using `Db.getConnection()`.
5. Result mapped to `List<Map<String,Object>>`.
6. Servlet sets request attributes and forwards to JSP.
7. JSP renders plain HTML table/form output.

---

## 4) Key Java Files and what they do

### `Db.java`
- Reads DB credentials from `db.properties`.
- Loads MySQL driver (`Class.forName(...)`).
- Returns JDBC connection object.

### `Dao.java`
- Central data access class.
- Contains SQL for login, CRUD, reports, procedure call, transaction demo, trigger demo.
- Uses `PreparedStatement` to reduce SQL injection risk.

### `AuthServlet.java`
- Handles login/logout.
- On login success, writes:
  - `session.userId`
  - `session.username`
  - `session.role`
- Redirects by role to dashboard.

### `AuthFilter.java`
- Protects `/admin`, `/teacher`, `/student`.
- Rejects user if not logged in or wrong role.

### `AdminServlet.java`
- Student/teacher operations.
- Report endpoints:
  - overdue fees
  - defaulter report
  - batch comparison
- SQL demo actions:
  - call procedure
  - fee payment transaction
  - trigger demo

### `TeacherServlet.java`
- Mark attendance
- Upload marks
- Review leave requests

### `StudentServlet.java`
- View profile/marks/attendance
- Apply leave
- View fees/library records

---

## 5) Database Objects (what to explain in DBMS viva)

### Core tables
- `users`, `students`, `teachers`, `attendance`, `marks`, `student_leaves`, `fees`, `library_records`

### Views
- `student_performance`: average marks + attendance percentage
- `overdue_fees`: unpaid fees with overdue days

### Indexes
- `idx_student_batch`
- `idx_marks_subject`
- `idx_attendance_date`

### Stored procedure
- `UpdateOverdueFees()`
- Marks unpaid overdue fee rows as `Overdue`.

### Function
- `CalculateFine(due, returned)` returns fine = late days * 5.

### Trigger
- `after_book_return`
- On library return update, computes and writes fine automatically.

### Transaction demo
- Fee payment:
  - Update fee status to Paid
  - Insert activity log row
  - Commit both or rollback both on failure

---

## 6) Normalization points (ready answer)

### 1NF
- No repeating groups; all fields atomic.

### 2NF
- Non-key attributes depend on full primary key in each table context.

### 3NF
- No transitive dependency (for example, `marks` stores `student_id` not student name).

---

## 7) Role-wise module explanation

### Admin
- Manage students and teachers.
- Monitor fees, defaulters, batch performance.
- Run SQL feature demos.

### Teacher
- Enter attendance and marks.
- Approve/reject leave requests.

### Student
- View personal academics and records.
- Apply leave.

---

## 8) Security explanation (short and practical)

- Session-based authentication.
- Role authorization using servlet filter.
- Parameterized SQL via `PreparedStatement`.
- Password currently plain text in seed data for demo simplicity (state as improvement area).

---

## 9) Likely viva questions + ideal answers

### Q1: Why not Spring Boot?
**A:** To keep project beginner-friendly and aligned with JDBC fundamentals in syllabus. This version exposes full SQL and servlet lifecycle clearly.

### Q2: How is authentication implemented?
**A:** Login checks `users` table. On success, role and user info are stored in `HttpSession`. `AuthFilter` restricts route access by role.

### Q3: How did you prevent SQL injection?
**A:** All dynamic values use `PreparedStatement` placeholders instead of string concatenation.

### Q4: Where is transaction used?
**A:** In fee payment demo (`payFeeTransaction`): update fee + insert log in one transaction with commit/rollback.

### Q5: How do you demonstrate trigger?
**A:** Update `library_records.return_date`; trigger auto-calculates `fine_amount` using `CalculateFine()`.

### Q6: How do you calculate defaulters?
**A:** Using attendance view + fee overdue status + unpaid library fine flags. Total flags classify risk levels.

### Q7: Which OOP concepts are used?
**A:** Encapsulation through classes (`Db`, `Dao`, servlets), abstraction through dedicated methods, modular responsibilities per servlet and DAO.

### Q8: What improvements would you do next?
**A:**
- Hash passwords (BCrypt)
- Better validation and exception handling
- Pagination and search
- Service layer separation
- Unit/integration tests

---

## 10) Demo script (2-3 minute viva flow)

1. Login as **admin**.
2. Show students list and add one student.
3. Show defaulter report.
4. Open SQL demo:
   - Call procedure `UpdateOverdueFees`
   - Run fee payment transaction action
   - Run trigger demo with return book
5. Logout and login as **teacher**.
   - Approve one pending leave.
6. Logout and login as **student**.
   - Apply leave
   - View marks and attendance.

---

## 11) Common runtime issues and precise fixes

### Issue: Tomcat port already in use
- Change `8080 -> 8081` and shutdown port `8005 -> 8006` in `server.xml`.

### Issue: XML parse error in `server.xml`
- Ensure connector line is valid XML:
  - `<Connector port="8081" protocol="HTTP/1.1" ... />`

### Issue: No suitable JDBC driver
- Ensure WAR rebuilt and redeployed.
- Ensure `mysql-connector-j` present in `pom.xml`.
- `Db.java` loads `com.mysql.cj.jdbc.Driver`.

### Issue: Login fails
- Re-run `seed.sql`.
- Verify `db.properties` password matches MySQL password.

---

## 12) Final viva closing statement

"This project demonstrates complete DBMS application development in Java using JDBC, with role-based modules, normalized relational schema, and practical usage of advanced SQL objects including views, procedure, function, trigger, and transactions."

