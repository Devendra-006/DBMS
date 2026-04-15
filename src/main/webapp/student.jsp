<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*" %>
<!doctype html>
<html>
<head>
  <meta charset="utf-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1"/>
  <title>Student Dashboard</title>
  <link rel="stylesheet" href="css/styles.css"/>
</head>
<body>
  <%@ include file="WEB-INF/fragments/topbar.jspf" %>
  <div class="layout">
    <div class="sidebar">
      <ul>
        <li><a href="<%=request.getContextPath()%>/student?action=profile">My Profile</a></li>
        <li><a href="<%=request.getContextPath()%>/student?action=attendance">Attendance %</a></li>
        <li><a href="<%=request.getContextPath()%>/student?action=marks">My Marks</a></li>
        <li><a href="<%=request.getContextPath()%>/student?action=applyLeave">Apply Leave</a></li>
        <li><a href="<%=request.getContextPath()%>/student?action=fees">My Fees</a></li>
        <li><a href="<%=request.getContextPath()%>/student?action=library">My Library</a></li>
      </ul>
    </div>
    <div class="content">
      <div class="card">
        <h2 style="margin-top:0;">Student Dashboard</h2>
      </div>

      <% String msg = (String) request.getAttribute("msg"); %>
      <% if (msg != null) { %><div class="success"><%=msg%></div><% } %>
      <% String err = (String) request.getAttribute("error"); %>
      <% if (err != null) { %><div class="error"><%=err%></div><% } %>

      <% String view = (String) request.getAttribute("view"); %>

      <% if ("profile".equals(view)) { %>
        <div class="card">
          <h3 style="margin-top:0;">Profile</h3>
          <%
            Map<String,Object> s = (Map<String,Object>) request.getAttribute("profile");
            if (s != null) {
          %>
            <p><b>Name:</b> <%=s.get("name")%></p>
            <p><b>Roll:</b> <%=s.get("roll_no")%></p>
            <p><b>Email:</b> <%=s.get("email")%></p>
            <p><b>Course:</b> <%=s.get("course")%> (<%=s.get("batch_year")%>)</p>
          <% } %>
        </div>
      <% } %>

      <% if ("attendance".equals(view)) { %>
        <div class="card">
          <h3 style="margin-top:0;">Attendance</h3>
          <%
            Double pct = (Double) request.getAttribute("attendancePct");
          %>
          <p>Your attendance: <b><%=pct%>%</b></p>
        </div>
      <% } %>

      <% if ("marks".equals(view)) { %>
        <div class="card">
          <h3 style="margin-top:0;">Marks</h3>
          <table>
            <tr><th>Subject</th><th>Exam</th><th>Marks</th><th>Date</th></tr>
            <%
              List<Map<String,Object>> rows = (List<Map<String,Object>>) request.getAttribute("marks");
              if (rows != null) for (var r : rows) {
            %>
              <tr>
                <td><%=r.get("subject")%></td>
                <td><%=r.get("exam_type")%></td>
                <td><%=r.get("marks_obtained")%> / <%=r.get("max_marks")%></td>
                <td><%=r.get("exam_date")%></td>
              </tr>
            <% } %>
          </table>
        </div>
      <% } %>

      <% if ("applyLeave".equals(view)) { %>
        <div class="card">
          <h3 style="margin-top:0;">Apply Leave</h3>
          <form method="post" action="<%=request.getContextPath()%>/student">
            <input type="hidden" name="action" value="applyLeave"/>
            <div class="row">
              <div><label>From (yyyy-mm-dd)</label><input class="input" name="fromDate" required/></div>
              <div><label>To (yyyy-mm-dd)</label><input class="input" name="toDate" required/></div>
            </div>
            <div style="margin-top:10px;">
              <label>Reason</label>
              <input class="input" name="reason" required/>
            </div>
            <div style="margin-top:10px;">
              <button class="btn" type="submit">Submit</button>
            </div>
          </form>
        </div>
      <% } %>

      <% if ("fees".equals(view)) { %>
        <div class="card">
          <h3 style="margin-top:0;">Fees</h3>
          <table>
            <tr><th>Amount</th><th>Due</th><th>Status</th><th>Paid Date</th></tr>
            <%
              List<Map<String,Object>> rows = (List<Map<String,Object>>) request.getAttribute("fees");
              if (rows != null) for (var r : rows) {
            %>
              <tr>
                <td><%=r.get("amount")%></td>
                <td><%=r.get("due_date")%></td>
                <td><%=r.get("status")%></td>
                <td><%=r.get("paid_date")%></td>
              </tr>
            <% } %>
          </table>
        </div>
      <% } %>

      <% if ("library".equals(view)) { %>
        <div class="card">
          <h3 style="margin-top:0;">Library Records</h3>
          <table>
            <tr><th>Book</th><th>Issue</th><th>Due</th><th>Return</th><th>Fine</th><th>Fine Paid</th></tr>
            <%
              List<Map<String,Object>> rows = (List<Map<String,Object>>) request.getAttribute("library");
              if (rows != null) for (var r : rows) {
            %>
              <tr>
                <td><%=r.get("book_name")%></td>
                <td><%=r.get("issue_date")%></td>
                <td><%=r.get("due_date")%></td>
                <td><%=r.get("return_date")%></td>
                <td><%=r.get("fine_amount")%></td>
                <td><%=r.get("fine_paid")%></td>
              </tr>
            <% } %>
          </table>
        </div>
      <% } %>
    </div>
  </div>
</body>
</html>

