<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*" %>
<!doctype html>
<html>
<head>
  <meta charset="utf-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1"/>
  <title>Admin Dashboard</title>
  <link rel="stylesheet" href="css/styles.css"/>
</head>
<body>
  <%@ include file="WEB-INF/fragments/topbar.jspf" %>
  <div class="layout">
    <div class="sidebar">
      <ul>
        <li><a href="<%=request.getContextPath()%>/admin?action=students">Students (CRUD)</a></li>
        <li><a href="<%=request.getContextPath()%>/admin?action=teachers">Teachers</a></li>
        <li><a href="<%=request.getContextPath()%>/admin?action=overdueFees">Overdue Fees</a></li>
        <li><a href="<%=request.getContextPath()%>/admin?action=defaulters">Defaulter Report</a></li>
        <li><a href="<%=request.getContextPath()%>/admin?action=batchReport">Batch Comparison</a></li>
        <li><a href="<%=request.getContextPath()%>/admin?action=sqlDemo">SQL Demo (Proc/Tx)</a></li>
      </ul>
    </div>
    <div class="content">
      <div class="card">
        <h2 style="margin-top:0;">Admin Dashboard</h2>
        <p style="color:#374151;">Use the left menu. This UI is intentionally minimal for easy viva/demo.</p>
      </div>

      <% String msg = (String) request.getAttribute("msg"); %>
      <% if (msg != null) { %><div class="success"><%=msg%></div><% } %>
      <% String err = (String) request.getAttribute("error"); %>
      <% if (err != null) { %><div class="error"><%=err%></div><% } %>

      <% String view = (String) request.getAttribute("view"); %>
      <% if ("students".equals(view)) { %>
        <div class="card">
          <h3 style="margin-top:0;">Add Student</h3>
          <form method="post" action="<%=request.getContextPath()%>/admin">
            <input type="hidden" name="action" value="addStudent"/>
            <div class="row">
              <div><label>Name</label><input class="input" name="name" required/></div>
              <div><label>Roll No</label><input class="input" name="rollNo" required/></div>
            </div>
            <div class="row" style="margin-top:10px;">
              <div><label>Email</label><input class="input" name="email" required/></div>
              <div><label>Course</label><input class="input" name="course" required/></div>
            </div>
            <div class="row" style="margin-top:10px;">
              <div><label>Batch Year</label><input class="input" name="batchYear" required/></div>
              <div><label>Phone</label><input class="input" name="phone"/></div>
            </div>
            <div style="margin-top:10px;">
              <button class="btn" type="submit">Add</button>
            </div>
          </form>
        </div>
        <div class="card">
          <h3 style="margin-top:0;">Students List</h3>
          <table>
            <tr><th>ID</th><th>Roll</th><th>Name</th><th>Email</th><th>Batch</th><th>Action</th></tr>
            <%
              List<Map<String,Object>> students = (List<Map<String,Object>>) request.getAttribute("students");
              if (students != null) for (var s : students) {
            %>
              <tr>
                <td><%=s.get("student_id")%></td>
                <td><%=s.get("roll_no")%></td>
                <td><%=s.get("name")%></td>
                <td><%=s.get("email")%></td>
                <td><%=s.get("batch_year")%></td>
                <td>
                  <form method="post" action="<%=request.getContextPath()%>/admin" style="display:inline;">
                    <input type="hidden" name="action" value="deleteStudent"/>
                    <input type="hidden" name="studentId" value="<%=s.get("student_id")%>"/>
                    <button class="btn danger" type="submit">Delete</button>
                  </form>
                </td>
              </tr>
            <% } %>
          </table>
        </div>
      <% } %>

      <% if ("teachers".equals(view)) { %>
        <div class="card">
          <h3 style="margin-top:0;">Add Teacher</h3>
          <form method="post" action="<%=request.getContextPath()%>/admin">
            <input type="hidden" name="action" value="addTeacher"/>
            <div class="row">
              <div><label>Name</label><input class="input" name="name" required/></div>
              <div><label>Email</label><input class="input" name="email" required/></div>
            </div>
            <div class="row" style="margin-top:10px;">
              <div><label>Department</label><input class="input" name="department"/></div>
              <div><label>Subject</label><input class="input" name="subject"/></div>
            </div>
            <div style="margin-top:10px;">
              <button class="btn" type="submit">Add</button>
            </div>
          </form>
        </div>
        <div class="card">
          <h3 style="margin-top:0;">Teachers List</h3>
          <table>
            <tr><th>ID</th><th>Name</th><th>Email</th><th>Dept</th><th>Subject</th></tr>
            <%
              List<Map<String,Object>> teachers = (List<Map<String,Object>>) request.getAttribute("teachers");
              if (teachers != null) for (var t : teachers) {
            %>
              <tr>
                <td><%=t.get("teacher_id")%></td>
                <td><%=t.get("name")%></td>
                <td><%=t.get("email")%></td>
                <td><%=t.get("department")%></td>
                <td><%=t.get("subject")%></td>
              </tr>
            <% } %>
          </table>
        </div>
      <% } %>

      <% if ("overdueFees".equals(view)) { %>
        <div class="card">
          <h3 style="margin-top:0;">Overdue Fees</h3>
          <table>
            <tr><th>Name</th><th>Roll</th><th>Amount</th><th>Due</th><th>Days Overdue</th></tr>
            <%
              List<Map<String,Object>> rows = (List<Map<String,Object>>) request.getAttribute("overdue");
              if (rows != null) for (var r : rows) {
            %>
              <tr>
                <td><%=r.get("name")%></td>
                <td><%=r.get("roll_no")%></td>
                <td><%=r.get("amount")%></td>
                <td><%=r.get("due_date")%></td>
                <td><%=r.get("days_overdue")%></td>
              </tr>
            <% } %>
          </table>
        </div>
      <% } %>

      <% if ("defaulters".equals(view)) { %>
        <div class="card">
          <h3 style="margin-top:0;">Smart Defaulter Report</h3>
          <table>
            <tr><th>Roll</th><th>Name</th><th>Flags</th><th>Risk</th></tr>
            <%
              List<Map<String,Object>> rows = (List<Map<String,Object>>) request.getAttribute("defaulters");
              if (rows != null) for (var r : rows) {
            %>
              <tr>
                <td><%=r.get("roll_no")%></td>
                <td><%=r.get("name")%></td>
                <td><%=r.get("total_flags")%></td>
                <td><%=r.get("risk_level")%></td>
              </tr>
            <% } %>
          </table>
        </div>
      <% } %>

      <% if ("batchReport".equals(view)) { %>
        <div class="card">
          <h3 style="margin-top:0;">Batch-wise Performance Comparison</h3>
          <table>
            <tr><th>Batch</th><th>Total Students</th><th>Avg Marks</th><th>Top</th><th>Lowest</th></tr>
            <%
              List<Map<String,Object>> rows = (List<Map<String,Object>>) request.getAttribute("batch");
              if (rows != null) for (var r : rows) {
            %>
              <tr>
                <td><%=r.get("batch_year")%></td>
                <td><%=r.get("total_students")%></td>
                <td><%=r.get("avg_marks")%></td>
                <td><%=r.get("top_marks")%></td>
                <td><%=r.get("lowest_marks")%></td>
              </tr>
            <% } %>
          </table>
        </div>
      <% } %>

      <% if ("sqlDemo".equals(view)) { %>
        <div class="card">
          <h3 style="margin-top:0;">SQL Demo Buttons</h3>
          <form method="post" action="<%=request.getContextPath()%>/admin" style="display:inline;">
            <input type="hidden" name="action" value="callUpdateOverdueFees"/>
            <button class="btn secondary" type="submit">Call Stored Procedure: UpdateOverdueFees()</button>
          </form>
          <hr style="border:none;border-top:1px solid #e5e7eb;margin:14px 0;">

          <h4 style="margin:0 0 8px 0;">Transaction Demo (Fee Payment)</h4>
          <form method="post" action="<%=request.getContextPath()%>/admin" class="row" style="grid-template-columns: 1fr 180px;">
            <input type="hidden" name="action" value="payFee"/>
            <div>
              <label>Fee ID</label>
              <input class="input" name="feeId" value="1" required/>
            </div>
            <div style="align-self:end;">
              <button class="btn" type="submit">Pay Fee (TX)</button>
            </div>
          </form>
          <p style="color:#374151;margin-bottom:0;">This runs a JDBC transaction: update `fees` + insert into `activity_log_mysql`, with commit/rollback.</p>

          <hr style="border:none;border-top:1px solid #e5e7eb;margin:14px 0;">

          <h4 style="margin:0 0 8px 0;">Trigger Demo (Book Return → Fine)</h4>
          <form method="post" action="<%=request.getContextPath()%>/admin" class="row">
            <input type="hidden" name="action" value="returnBook"/>
            <div>
              <label>Library Record ID</label>
              <input class="input" name="recordId" value="1" required/>
            </div>
            <div>
              <label>Return Date (yyyy-mm-dd)</label>
              <input class="input" name="returnDate" value="<%=new java.sql.Date(System.currentTimeMillis())%>" required/>
            </div>
            <div style="margin-top:10px;">
              <button class="btn" type="submit">Return Book</button>
            </div>
          </form>
          <p style="color:#374151;margin-bottom:0;">After update, MySQL trigger should set `fine_amount` using `CalculateFine()`.</p>
        </div>
      <% } %>
    </div>
  </div>
</body>
</html>

