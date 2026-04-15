<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!doctype html>
<html>
<head>
  <meta charset="utf-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1"/>
  <title>SMS Login (JDBC)</title>
  <link rel="stylesheet" href="css/styles.css"/>
</head>
<body>
  <div class="topbar">
    <div><b>Student Management System</b> (Servlet + JDBC)</div>
  </div>

  <div class="content" style="max-width: 560px; margin: 24px auto;">
    <div class="card">
      <h2 style="margin-top: 0;">Login</h2>
      <p style="color:#374151;">
        Demo users: <b>admin/admin123</b>, <b>teacher1/teacher123</b>, <b>student1/student123</b>
      </p>

      <% String err = request.getParameter("err"); %>
      <% if (err != null) { %>
        <div class="error">Login failed. Check username/password.</div>
      <% } %>

      <form method="post" action="<%=request.getContextPath()%>/auth/login">
        <div class="row">
          <div>
            <label>Username</label>
            <input class="input" name="username" value="admin" required/>
          </div>
          <div>
            <label>Password</label>
            <input class="input" name="password" type="password" value="admin123" required/>
          </div>
        </div>
        <div style="margin-top: 12px;">
          <button class="btn" type="submit">Login</button>
        </div>
      </form>
    </div>

    <div class="card">
      <h3 style="margin-top:0;">What you will show in viva</h3>
      <ul>
        <li>DB schema + normalization + constraints</li>
        <li>CRUD via JDBC (PreparedStatement)</li>
        <li>Views, Stored procedure, Function+Trigger</li>
        <li>Transaction demo (commit/rollback)</li>
      </ul>
    </div>
  </div>
</body>
</html>

