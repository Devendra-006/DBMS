package com.sms;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(urlPatterns = "/admin")
public class AdminServlet extends HttpServlet {
  private final Dao dao = new Dao();

  @Override
  protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
    try {
      String action = req.getParameter("action");
      if (action == null) action = "students";

      req.setAttribute("view", action);

      switch (action) {
        case "students" -> req.setAttribute("students", dao.listStudents());
        case "teachers" -> req.setAttribute("teachers", dao.listTeachers());
        case "overdueFees" -> req.setAttribute("overdue", dao.overdueFees());
        case "defaulters" -> req.setAttribute("defaulters", dao.defaulters());
        case "batchReport" -> req.setAttribute("batch", dao.batchComparison());
        case "sqlDemo" -> { /* no data */ }
        default -> req.setAttribute("view", "students");
      }

      req.getRequestDispatcher("/admin.jsp").forward(req, resp);
    } catch (Exception e) {
      throw new ServletException(e);
    }
  }

  @Override
  protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
    try {
      String action = req.getParameter("action");
      if ("addStudent".equals(action)) {
        dao.addStudent(
            req.getParameter("name"),
            req.getParameter("rollNo"),
            req.getParameter("email"),
            req.getParameter("course"),
            Integer.parseInt(req.getParameter("batchYear")),
            req.getParameter("phone"));
        req.setAttribute("msg", "Student added.");
        doGet(req, resp);
        return;
      }
      if ("deleteStudent".equals(action)) {
        dao.deleteStudent(Integer.parseInt(req.getParameter("studentId")));
        req.setAttribute("msg", "Student deleted.");
        doGet(req, resp);
        return;
      }
      if ("addTeacher".equals(action)) {
        dao.addTeacher(
            req.getParameter("name"),
            req.getParameter("email"),
            req.getParameter("department"),
            req.getParameter("subject"));
        req.setAttribute("msg", "Teacher added.");
        doGet(req, resp);
        return;
      }
      if ("callUpdateOverdueFees".equals(action)) {
        dao.callUpdateOverdueFees();
        req.setAttribute("msg", "Stored procedure called: UpdateOverdueFees()");
        req.setAttribute("view", "sqlDemo");
        req.getRequestDispatcher("/admin.jsp").forward(req, resp);
        return;
      }

      if ("payFee".equals(action)) {
        int feeId = Integer.parseInt(req.getParameter("feeId"));
        String performedBy = (String) req.getSession().getAttribute("username");
        dao.payFeeTransaction(feeId, performedBy);
        req.setAttribute("msg", "Transaction success: fee marked Paid + activity log inserted.");
        req.setAttribute("view", "sqlDemo");
        req.getRequestDispatcher("/admin.jsp").forward(req, resp);
        return;
      }

      if ("returnBook".equals(action)) {
        int recordId = Integer.parseInt(req.getParameter("recordId"));
        String returnDate = req.getParameter("returnDate");
        dao.returnBookTriggerDemo(recordId, returnDate);
        req.setAttribute("msg", "Book return updated. Trigger should auto-calculate fine_amount.");
        req.setAttribute("view", "sqlDemo");
        req.getRequestDispatcher("/admin.jsp").forward(req, resp);
        return;
      }
      resp.sendError(400);
    } catch (Exception e) {
      throw new ServletException(e);
    }
  }
}

