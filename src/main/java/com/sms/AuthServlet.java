package com.sms;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet(urlPatterns = {"/auth/login", "/auth/logout"})
public class AuthServlet extends HttpServlet {
  private final Dao dao = new Dao();

  @Override
  protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
    String path = req.getServletPath();
    if ("/auth/login".equals(path)) {
      try {
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        var userOpt = dao.login(username, password);
        if (userOpt.isEmpty()) {
          resp.sendRedirect(req.getContextPath() + "/index.jsp?err=1");
          return;
        }
        var u = userOpt.get();
        HttpSession session = req.getSession(true);
        session.setAttribute("userId", u.userId());
        session.setAttribute("username", u.username());
        session.setAttribute("role", u.role());

        if ("ADMIN".equals(u.role())) resp.sendRedirect(req.getContextPath() + "/admin");
        else if ("TEACHER".equals(u.role())) resp.sendRedirect(req.getContextPath() + "/teacher");
        else resp.sendRedirect(req.getContextPath() + "/student");
      } catch (Exception e) {
        throw new ServletException(e);
      }
      return;
    }
    resp.sendError(405);
  }

  @Override
  protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
    String path = req.getServletPath();
    if ("/auth/logout".equals(path)) {
      HttpSession s = req.getSession(false);
      if (s != null) s.invalidate();
      resp.sendRedirect(req.getContextPath() + "/index.jsp");
      return;
    }
    resp.sendError(404);
  }
}

