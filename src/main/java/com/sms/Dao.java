package com.sms;

import java.sql.*;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

public class Dao {
  public record UserRow(int userId, String username, String role) {}

  public Optional<UserRow> login(String username, String password) throws Exception {
    // NOTE: for simplicity, passwords are stored as plain text in this JDBC version.
    // (You can later replace with BCrypt if needed.)
    String sql = "SELECT user_id, username, role FROM users WHERE username=? AND password=?";
    try (Connection c = Db.getConnection();
         PreparedStatement ps = c.prepareStatement(sql)) {
      ps.setString(1, username);
      ps.setString(2, password);
      try (ResultSet rs = ps.executeQuery()) {
        if (!rs.next()) return Optional.empty();
        return Optional.of(new UserRow(rs.getInt("user_id"), rs.getString("username"), rs.getString("role")));
      }
    }
  }

  public List<Map<String,Object>> listStudents() throws Exception {
    String sql = "SELECT student_id, roll_no, name, email, batch_year FROM students ORDER BY student_id DESC";
    return query(sql);
  }

  public void addStudent(String name, String rollNo, String email, String course, int batchYear, String phone) throws Exception {
    String sql = "INSERT INTO students (name, roll_no, email, phone, course, batch_year) VALUES (?,?,?,?,?,?)";
    try (Connection c = Db.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
      ps.setString(1, name);
      ps.setString(2, rollNo);
      ps.setString(3, email);
      ps.setString(4, phone);
      ps.setString(5, course);
      ps.setInt(6, batchYear);
      ps.executeUpdate();
    }
  }

  public void deleteStudent(int studentId) throws Exception {
    String sql = "DELETE FROM students WHERE student_id=?";
    try (Connection c = Db.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
      ps.setInt(1, studentId);
      ps.executeUpdate();
    }
  }

  public List<Map<String,Object>> listTeachers() throws Exception {
    String sql = "SELECT teacher_id, name, email, department, subject FROM teachers ORDER BY teacher_id DESC";
    return query(sql);
  }

  public void addTeacher(String name, String email, String department, String subject) throws Exception {
    String sql = "INSERT INTO teachers (name, email, department, subject) VALUES (?,?,?,?)";
    try (Connection c = Db.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
      ps.setString(1, name);
      ps.setString(2, email);
      ps.setString(3, department);
      ps.setString(4, subject);
      ps.executeUpdate();
    }
  }

  public List<Map<String,Object>> overdueFees() throws Exception {
    String sql = "SELECT name, roll_no, amount, due_date, days_overdue FROM overdue_fees ORDER BY days_overdue DESC";
    return query(sql);
  }

  public List<Map<String,Object>> batchComparison() throws Exception {
    String sql = """
        SELECT s.batch_year,
          COUNT(DISTINCT s.student_id) AS total_students,
          ROUND(AVG(m.marks_obtained), 2) AS avg_marks,
          MAX(m.marks_obtained) AS top_marks,
          MIN(m.marks_obtained) AS lowest_marks
        FROM students s
        JOIN marks m ON s.student_id = m.student_id
        GROUP BY batch_year
        ORDER BY batch_year DESC
        """;
    return query(sql);
  }

  public List<Map<String,Object>> defaulters() throws Exception {
    // Uses the view student_performance; joins fees + library for flags.
    String sql = """
        SELECT s.student_id, s.name, s.roll_no,
          (sp.attendance_pct < 75) AS low_attendance_flag,
          (f.status = 'Overdue') AS fee_flag,
          (lib.fine_paid = FALSE AND lib.fine_amount > 0) AS library_flag,
          ((sp.attendance_pct < 75) + (f.status = 'Overdue') + (lib.fine_paid = FALSE AND lib.fine_amount > 0)) AS total_flags
        FROM student_performance sp
        JOIN students s ON sp.student_id = s.student_id
        LEFT JOIN fees f ON s.student_id = f.student_id
        LEFT JOIN library_records lib ON s.student_id = lib.student_id
        HAVING total_flags > 0
        ORDER BY total_flags DESC
        """;

    List<Map<String,Object>> rows = query(sql);
    for (var r : rows) {
      int flags = ((Number) r.get("total_flags")).intValue();
      String risk = flags == 1 ? "Warning" : (flags == 2 ? "At Risk" : "Critical");
      r.put("risk_level", risk);
    }
    return rows;
  }

  public void callUpdateOverdueFees() throws Exception {
    try (Connection c = Db.getConnection(); CallableStatement cs = c.prepareCall("{ call UpdateOverdueFees() }")) {
      cs.execute();
    }
  }

  public void payFeeTransaction(int feeId, String performedBy) throws Exception {
    // Transaction demo: mark fee paid + insert into activity_log_mysql.
    try (Connection c = Db.getConnection()) {
      c.setAutoCommit(false);
      try (PreparedStatement ps1 = c.prepareStatement("UPDATE fees SET status='Paid', paid_date=CURDATE() WHERE fee_id=?");
           PreparedStatement ps2 = c.prepareStatement("INSERT INTO activity_log_mysql (action, performed_by) VALUES (?, ?)")) {
        ps1.setInt(1, feeId);
        ps1.executeUpdate();

        ps2.setString(1, "Fee paid (fee_id=" + feeId + ")");
        ps2.setString(2, performedBy);
        ps2.executeUpdate();

        c.commit();
      } catch (Exception e) {
        c.rollback();
        throw e;
      } finally {
        c.setAutoCommit(true);
      }
    }
  }

  public void returnBookTriggerDemo(int recordId, String returnDate) throws Exception {
    // Trigger demo: setting return_date should auto-calc fine_amount via trigger.
    String sql = "UPDATE library_records SET return_date=? WHERE record_id=?";
    try (Connection c = Db.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
      ps.setDate(1, Date.valueOf(returnDate));
      ps.setInt(2, recordId);
      ps.executeUpdate();
    }
  }

  public void markAttendance(int studentId, int teacherId, String subject, String date, String status) throws Exception {
    String sql = "INSERT INTO attendance (student_id, teacher_id, subject, attendance_date, status) VALUES (?,?,?,?,?)";
    try (Connection c = Db.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
      ps.setInt(1, studentId);
      ps.setInt(2, teacherId);
      ps.setString(3, subject);
      ps.setDate(4, Date.valueOf(date));
      ps.setString(5, status);
      ps.executeUpdate();
    }
  }

  public void uploadMarks(int studentId, int teacherId, String subject, String examType, double marks, String examDate) throws Exception {
    String sql = "INSERT INTO marks (student_id, teacher_id, subject, exam_type, marks_obtained, max_marks, exam_date) VALUES (?,?,?,?,?,100,?)";
    try (Connection c = Db.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
      ps.setInt(1, studentId);
      ps.setInt(2, teacherId);
      ps.setString(3, subject);
      ps.setString(4, examType);
      ps.setDouble(5, marks);
      if (examDate == null || examDate.isBlank()) ps.setNull(6, Types.DATE);
      else ps.setDate(6, Date.valueOf(examDate));
      ps.executeUpdate();
    }
  }

  public List<Map<String,Object>> pendingLeaves() throws Exception {
    String sql = "SELECT leave_id, student_id, from_date, to_date, reason FROM student_leaves WHERE status='Pending' ORDER BY applied_on ASC";
    return query(sql);
  }

  public void applyLeave(int studentId, String fromDate, String toDate, String reason) throws Exception {
    String sql = "INSERT INTO student_leaves (student_id, from_date, to_date, reason, status) VALUES (?,?,?,?, 'Pending')";
    try (Connection c = Db.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
      ps.setInt(1, studentId);
      ps.setDate(2, Date.valueOf(fromDate));
      ps.setDate(3, Date.valueOf(toDate));
      ps.setString(4, reason);
      ps.executeUpdate();
    }
  }

  public void reviewLeave(int leaveId, int teacherId, String decision) throws Exception {
    String sql = "UPDATE student_leaves SET status=?, reviewed_by=?, reviewed_on=NOW() WHERE leave_id=?";
    try (Connection c = Db.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
      ps.setString(1, decision);
      ps.setInt(2, teacherId);
      ps.setInt(3, leaveId);
      ps.executeUpdate();
    }
  }

  public Map<String,Object> studentProfileByUsername(String username) throws Exception {
    String sql = """
        SELECT s.student_id, s.name, s.roll_no, s.email, s.course, s.batch_year
        FROM students s
        JOIN users u ON s.user_id = u.user_id
        WHERE u.username = ?
        """;
    try (Connection c = Db.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
      ps.setString(1, username);
      try (ResultSet rs = ps.executeQuery()) {
        if (!rs.next()) return null;
        return rowToMap(rs);
      }
    }
  }

  public int studentIdByUsername(String username) throws Exception {
    String sql = "SELECT s.student_id FROM students s JOIN users u ON s.user_id=u.user_id WHERE u.username=?";
    try (Connection c = Db.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
      ps.setString(1, username);
      try (ResultSet rs = ps.executeQuery()) {
        if (!rs.next()) throw new IllegalStateException("No student for user " + username);
        return rs.getInt(1);
      }
    }
  }

  public double attendancePct(int studentId) throws Exception {
    String sql = """
        SELECT
          (SUM(CASE WHEN status='Present' THEN 1 ELSE 0 END) * 100.0) / NULLIF(COUNT(*),0) AS pct
        FROM attendance
        WHERE student_id = ?
        """;
    try (Connection c = Db.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
      ps.setInt(1, studentId);
      try (ResultSet rs = ps.executeQuery()) {
        if (!rs.next()) return 100.0;
        double pct = rs.getDouble("pct");
        if (rs.wasNull()) return 100.0;
        return Math.round(pct * 100.0) / 100.0;
      }
    }
  }

  public List<Map<String,Object>> marksForStudent(int studentId) throws Exception {
    String sql = "SELECT subject, exam_type, marks_obtained, max_marks, exam_date FROM marks WHERE student_id=? ORDER BY exam_date DESC";
    try (Connection c = Db.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
      ps.setInt(1, studentId);
      try (ResultSet rs = ps.executeQuery()) {
        return resultSetToList(rs);
      }
    }
  }

  public List<Map<String,Object>> feesForStudent(int studentId) throws Exception {
    String sql = "SELECT amount, due_date, status, paid_date FROM fees WHERE student_id=? ORDER BY due_date DESC";
    try (Connection c = Db.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
      ps.setInt(1, studentId);
      try (ResultSet rs = ps.executeQuery()) {
        return resultSetToList(rs);
      }
    }
  }

  public List<Map<String,Object>> libraryForStudent(int studentId) throws Exception {
    String sql = "SELECT book_name, issue_date, due_date, return_date, fine_amount, fine_paid FROM library_records WHERE student_id=? ORDER BY issue_date DESC";
    try (Connection c = Db.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
      ps.setInt(1, studentId);
      try (ResultSet rs = ps.executeQuery()) {
        return resultSetToList(rs);
      }
    }
  }

  private List<Map<String,Object>> query(String sql) throws Exception {
    try (Connection c = Db.getConnection();
         PreparedStatement ps = c.prepareStatement(sql);
         ResultSet rs = ps.executeQuery()) {
      return resultSetToList(rs);
    }
  }

  private List<Map<String,Object>> resultSetToList(ResultSet rs) throws Exception {
    List<Map<String,Object>> out = new ArrayList<>();
    while (rs.next()) out.add(rowToMap(rs));
    return out;
  }

  private Map<String,Object> rowToMap(ResultSet rs) throws Exception {
    Map<String,Object> m = new LinkedHashMap<>();
    ResultSetMetaData md = rs.getMetaData();
    for (int i = 1; i <= md.getColumnCount(); i++) {
      String key = md.getColumnLabel(i);
      Object val = rs.getObject(i);
      m.put(key, val);
    }
    return m;
  }
}

