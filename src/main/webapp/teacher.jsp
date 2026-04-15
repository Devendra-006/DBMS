<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*" %>
<!doctype html>
<html>
<head>
  <meta charset="utf-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1"/>
  <title>Teacher Dashboard</title>
  <link rel="stylesheet" href="css/styles.css"/>
</head>
<body>
  <%@ include file="WEB-INF/fragments/topbar.jspf" %>
  <div class="layout">
    <div class="sidebar">
      <ul>
        <li><a href="<%=request.getContextPath()%>/teacher?action=attendance">Mark Attendance</a></li>
        <li><a href="<%=request.getContextPath()%>/teacher?action=marks">Upload Marks</a></li>
        <li><a href="<%=request.getContextPath()%>/teacher?action=leaves">Pending Leaves</a></li>
      </ul>
    </div>
    <div class="content">
      <div class="card">
        <h2 style="margin-top:0;">Teacher Dashboard</h2>
      </div>

      <% String msg = (String) request.getAttribute("msg"); %>
      <% if (msg != null) { %><div class="success"><%=msg%></div><% } %>
      <% String err = (String) request.getAttribute("error"); %>
      <% if (err != null) { %><div class="error"><%=err%></div><% } %>

      <% String view = (String) request.getAttribute("view"); %>

      <% if ("attendance".equals(view)) { %>
        <div class="card">
          <h3 style="margin-top:0;">Mark Attendance</h3>
          <form method="post" action="<%=request.getContextPath()%>/teacher">
            <input type="hidden" name="action" value="markAttendance"/>
            <div class="row">
              <div><label>Student ID</label><input class="input" name="studentId" required/></div>
              <div><label>Teacher ID</label><input class="input" name="teacherId" required/></div>
            </div>
            <div class="row" style="margin-top:10px;">
              <div><label>Subject</label><input class="input" name="subject" required/></div>
              <div><label>Date (yyyy-mm-dd)</label><input class="input" name="date" required/></div>
            </div>
            <div style="margin-top:10px;">
              <label>Status</label>
              <select class="input" name="status">
                <option>Present</option>
                <option>Absent</option>
              </select>
            </div>
            <div style="margin-top:10px;">
              <button class="btn" type="submit">Submit</button>
            </div>
          </form>
        </div>
      <% } %>

      <% if ("marks".equals(view)) { %>
        <div class="card">
          <h3 style="margin-top:0;">Upload Marks</h3>
          <form method="post" action="<%=request.getContextPath()%>/teacher">
            <input type="hidden" name="action" value="uploadMarks"/>
            <div class="row">
              <div><label>Student ID</label><input class="input" name="studentId" required/></div>
              <div><label>Teacher ID</label><input class="input" name="teacherId" required/></div>
            </div>
            <div class="row" style="margin-top:10px;">
              <div><label>Subject</label><input class="input" name="subject" required/></div>
              <div>
                <label>Exam Type</label>
                <select class="input" name="examType">
                  <option>Internal</option>
                  <option>Midterm</option>
                  <option>Final</option>
                </select>
              </div>
            </div>
            <div class="row" style="margin-top:10px;">
              <div><label>Marks Obtained</label><input class="input" name="marks" required/></div>
              <div><label>Exam Date (yyyy-mm-dd)</label><input class="input" name="examDate"/></div>
            </div>
            <div style="margin-top:10px;">
              <button class="btn" type="submit">Submit</button>
            </div>
          </form>
        </div>
      <% } %>

      <% if ("leaves".equals(view)) { %>
        <div class="card">
          <h3 style="margin-top:0;">Pending Leaves</h3>
          <table>
            <tr><th>Leave ID</th><th>Student ID</th><th>From</th><th>To</th><th>Reason</th><th>Action</th></tr>
            <%
              List<Map<String,Object>> rows = (List<Map<String,Object>>) request.getAttribute("leaves");
              if (rows != null) for (var r : rows) {
            %>
              <tr>
                <td><%=r.get("leave_id")%></td>
                <td><%=r.get("student_id")%></td>
                <td><%=r.get("from_date")%></td>
                <td><%=r.get("to_date")%></td>
                <td><%=r.get("reason")%></td>
                <td>
                  <form method="post" action="<%=request.getContextPath()%>/teacher" style="display:inline;">
                    <input type="hidden" name="action" value="reviewLeave"/>
                    <input type="hidden" name="leaveId" value="<%=r.get("leave_id")%>"/>
                    <input type="hidden" name="teacherId" value="1"/>
                    <input type="hidden" name="decision" value="Approved"/>
                    <button class="btn" type="submit">Approve</button>
                  </form>
                  <form method="post" action="<%=request.getContextPath()%>/teacher" style="display:inline;">
                    <input type="hidden" name="action" value="reviewLeave"/>
                    <input type="hidden" name="leaveId" value="<%=r.get("leave_id")%>"/>
                    <input type="hidden" name="teacherId" value="1"/>
                    <input type="hidden" name="decision" value="Rejected"/>
                    <button class="btn danger" type="submit">Reject</button>
                  </form>
                </td>
              </tr>
            <% } %>
          </table>
          <p style="color:#374151;">(Teacher ID is hardcoded to 1 here for demo. We’ll wire it from session later.)</p>
        </div>
      <% } %>
    </div>
  </div>
</body>
</html>

