package com.sms;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebFilter(urlPatterns = {"/admin", "/teacher", "/student"})
public class AuthFilter extends HttpFilter {
  @Override
  protected void doFilter(HttpServletRequest req, HttpServletResponse res, FilterChain chain)
      throws IOException, ServletException {
    HttpSession s = req.getSession(false);
    if (s == null || s.getAttribute("role") == null) {
      res.sendRedirect(req.getContextPath() + "/index.jsp");
      return;
    }

    String role = (String) s.getAttribute("role");
    String path = req.getServletPath();
    boolean ok =
        ("/admin".equals(path) && "ADMIN".equals(role)) ||
        ("/teacher".equals(path) && "TEACHER".equals(role)) ||
        ("/student".equals(path) && "STUDENT".equals(role));

    if (!ok) {
      res.sendError(403);
      return;
    }

    chain.doFilter(req, res);
  }
}

