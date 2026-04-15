## Student Management System (JDBC Edition)

Beginner-friendly DBMS mini project using:
- Java 17
- Jakarta Servlet + JSP
- JDBC
- MySQL 8
- Apache Tomcat 11

This version intentionally avoids Spring Boot to keep code easy to explain in viva.

---

## 1) Project Features

- Role-based login: `ADMIN`, `TEACHER`, `STUDENT`
- Student and teacher management
- Attendance and marks entry
- Leave apply/approve/reject flow
- Fee status tracking
- Library record tracking
- Smart defaulter report
- Advanced SQL artifacts:
  - Views
  - Indexes
  - Stored procedure
  - Function
  - Trigger
  - Transaction demo

---

## 2) Folder Structure

```text
StudentManagementSystem_JDBC/
├── database/
│   ├── schema.sql
│   └── seed.sql
├── src/main/java/com/sms/
│   ├── Db.java
│   ├── Dao.java
│   ├── AuthServlet.java
│   ├── AuthFilter.java
│   ├── AdminServlet.java
│   ├── TeacherServlet.java
│   └── StudentServlet.java
├── src/main/resources/
│   └── db.properties
├── src/main/webapp/
│   ├── index.jsp
│   ├── admin.jsp
│   ├── teacher.jsp
│   ├── student.jsp
│   ├── css/styles.css
│   └── WEB-INF/fragments/topbar.jspf
└── pom.xml
```

---

## 3) Software Requirements

Install these first:
- JDK 17 (or newer)
- Maven 3.9+
- MySQL Server 8
- MySQL Workbench
- Apache Tomcat 11

---

## 4) Database Setup (MySQL Workbench)

Open Workbench and execute in this exact order:

1. `database/schema.sql`
2. `database/seed.sql`

This creates:
- `sms_db` database
- all required tables
- views, procedure, function, trigger
- demo rows and login users

---

## 5) Configure DB Credentials

Edit:

- `src/main/resources/db.properties`

Example:

```properties
db.url=jdbc:mysql://localhost:3306/sms_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
db.user=root
db.password=your_mysql_password
```

---

## 6) Build WAR

From project root:

```powershell
cd c:\Users\pshin\CODEE\DBMS\StudentManagementSystem_JDBC
mvn clean package
```

Expected output:
- `target/student-management-system-jdbc-1.0.0.war`

---

## 7) Deploy on Tomcat

1. Stop Tomcat if running.
2. Delete old deployment (if present):
   - `webapps/student-management-system-jdbc-1.0.0.war`
   - `webapps/student-management-system-jdbc-1.0.0/`
3. Copy new WAR from `target/` to Tomcat `webapps/`.
4. Start Tomcat.

Open:
- `http://localhost:8080/student-management-system-jdbc-1.0.0/`

If you changed Tomcat port to `8081`, use:
- `http://localhost:8081/student-management-system-jdbc-1.0.0/`

---

## 8) Demo Login Accounts

- `admin / admin123`
- `teacher1 / teacher123`
- `student1 / student123`

---

## 9) Main Routes

### Auth
- `POST /auth/login`
- `GET /auth/logout`

### Admin
- `GET /admin?action=students`
- `GET /admin?action=teachers`
- `GET /admin?action=overdueFees`
- `GET /admin?action=defaulters`
- `GET /admin?action=batchReport`
- `GET /admin?action=sqlDemo`
- `POST /admin` with actions:
  - `addStudent`
  - `deleteStudent`
  - `addTeacher`
  - `callUpdateOverdueFees`
  - `payFee`
  - `returnBook`

### Teacher
- `GET /teacher?action=attendance|marks|leaves`
- `POST /teacher` with actions:
  - `markAttendance`
  - `uploadMarks`
  - `reviewLeave`

### Student
- `GET /student?action=profile|attendance|marks|applyLeave|fees|library`
- `POST /student` with action:
  - `applyLeave`

---

## 10) Troubleshooting

### `mvn` not recognized
- Add Maven `bin` to system `Path`.
- Reopen terminal/VS Code.
- Verify with `mvn -v`.

### Tomcat startup fails with port error
- `Address already in use: bind` means port conflict.
- Change Tomcat ports in `conf/server.xml`:
  - HTTP `8080 -> 8081`
  - shutdown `8005 -> 8006`

### `No suitable driver found for jdbc:mysql://...`
- Rebuild and redeploy WAR.
- Ensure `mysql-connector-j` is in `pom.xml`.
- `Db.java` already loads `com.mysql.cj.jdbc.Driver`.

### XML parse error in `server.xml`
- Fix invalid connector tag syntax.
- Example valid line:
  - `<Connector port="8081" protocol="HTTP/1.1" ... />`

---

## 11) Viva Preparation

Read this detailed manual:

- [`VIVA_MANUAL.md`](VIVA_MANUAL.md)


