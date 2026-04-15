package com.sms;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(urlPatterns = "/teacher")
public class TeacherServlet extends HttpServlet {
  private final Dao dao = new Dao();

  @Override
  protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
    try {
      String action = req.getParameter("action");
      if (action == null) action = "attendance";
      req.setAttribute("view", action);

      if ("leaves".equals(action)) {
        req.setAttribute("leaves", dao.pendingLeaves());
      }

      req.getRequestDispatcher("/teacher.jsp").forward(req, resp);
    } catch (Exception e) {
      throw new ServletException(e);
    }
  }

  @Override
  protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
    try {
      String action = req.getParameter("action");
      if ("markAttendance".equals(action)) {
        dao.markAttendance(
            Integer.parseInt(req.getParameter("studentId")),
            Integer.parseInt(req.getParameter("teacherId")),
            req.getParameter("subject"),
            req.getParameter("date"),
            req.getParameter("status")
        );
        req.setAttribute("msg", "Attendance saved.");
        req.setAttribute("view", "attendance");
        req.getRequestDispatcher("/teacher.jsp").forward(req, resp);
        return;
      }

      if ("uploadMarks".equals(action)) {
        dao.uploadMarks(
            Integer.parseInt(req.getParameter("studentId")),
            Integer.parseInt(req.getParameter("teacherId")),
            req.getParameter("subject"),
            req.getParameter("examType"),
            Double.parseDouble(req.getParameter("marks")),
            req.getParameter("examDate")
        );
        req.setAttribute("msg", "Marks saved.");
        req.setAttribute("view", "marks");
        req.getRequestDispatcher("/teacher.jsp").forward(req, resp);
        return;
      }

      if ("reviewLeave".equals(action)) {
        dao.reviewLeave(
            Integer.parseInt(req.getParameter("leaveId")),
            Integer.parseInt(req.getParameter("teacherId")),
            req.getParameter("decision")
        );
        req.setAttribute("msg", "Leave " + req.getParameter("decision") + ".");
        req.setAttribute("view", "leaves");
        req.setAttribute("leaves", dao.pendingLeaves());
        req.getRequestDispatcher("/teacher.jsp").forward(req, resp);
        return;
      }

      resp.sendError(400);
    } catch (Exception e) {
      throw new ServletException(e);
    }
  }
}

