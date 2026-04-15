package com.sms;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet(urlPatterns = "/student")
public class StudentServlet extends HttpServlet {
  private final Dao dao = new Dao();

  @Override
  protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
    try {
      String action = req.getParameter("action");
      if (action == null) action = "profile";
      req.setAttribute("view", action);

      HttpSession s = req.getSession(false);
      String username = (String) s.getAttribute("username");
      int studentId = dao.studentIdByUsername(username);

      switch (action) {
        case "profile" -> req.setAttribute("profile", dao.studentProfileByUsername(username));
        case "attendance" -> req.setAttribute("attendancePct", dao.attendancePct(studentId));
        case "marks" -> req.setAttribute("marks", dao.marksForStudent(studentId));
        case "applyLeave" -> { /* form only */ }
        case "fees" -> req.setAttribute("fees", dao.feesForStudent(studentId));
        case "library" -> req.setAttribute("library", dao.libraryForStudent(studentId));
        default -> req.setAttribute("profile", dao.studentProfileByUsername(username));
      }

      req.getRequestDispatcher("/student.jsp").forward(req, resp);
    } catch (Exception e) {
      throw new ServletException(e);
    }
  }

  @Override
  protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
    try {
      String action = req.getParameter("action");
      if ("applyLeave".equals(action)) {
        HttpSession s = req.getSession(false);
        String username = (String) s.getAttribute("username");
        int studentId = dao.studentIdByUsername(username);

        dao.applyLeave(studentId, req.getParameter("fromDate"), req.getParameter("toDate"), req.getParameter("reason"));
        req.setAttribute("msg", "Leave applied.");
        req.setAttribute("view", "applyLeave");
        req.getRequestDispatcher("/student.jsp").forward(req, resp);
        return;
      }
      resp.sendError(400);
    } catch (Exception e) {
      throw new ServletException(e);
    }
  }
}

