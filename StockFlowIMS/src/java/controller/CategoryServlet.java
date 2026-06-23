package controller;

import model.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.WebServlet;

@WebServlet("/CategoryServlet")
public class CategoryServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        doPost(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");

        if (action == null) {
            resp.getWriter().println("Action missing");
            return;
        }

        switch (action) {
            case "add":
                addCategory(req, resp);
                break;

            case "delete":
                deleteCategory(req, resp);
                break;

            case "update":
                updateCategory(req, resp);
                break;

            default:
                resp.getWriter().println("Invalid action");
        }
    }

    // ADD CATEGORY
    private void addCategory(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        try {
            Connection con = DBConnection.getConnection();

            String sql = "INSERT INTO category(name, description) VALUES(?,?)";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, req.getParameter("name"));
            ps.setString(2, req.getParameter("description"));

            ps.executeUpdate();

            resp.sendRedirect(req.getContextPath() + "/categories.jsp?msg=added");

        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().println("ADD ERROR: " + e.getMessage());
        }
    }

    // DELETE CATEGORY
    private void deleteCategory(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        try {
            Connection con = DBConnection.getConnection();

            String sql = "DELETE FROM category WHERE id=?";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, Integer.parseInt(req.getParameter("id")));

            ps.executeUpdate();

            resp.sendRedirect(req.getContextPath() + "/categories.jsp?msg=deleted");

        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().println("DELETE ERROR: " + e.getMessage());
        }
    }

    // UPDATE CATEGORY
    private void updateCategory(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        try {
            Connection con = DBConnection.getConnection();

            String sql = "UPDATE category SET name=?, description=? WHERE id=?";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, req.getParameter("name"));
            ps.setString(2, req.getParameter("description"));
            ps.setInt(3, Integer.parseInt(req.getParameter("id")));

            ps.executeUpdate();

            resp.sendRedirect(req.getContextPath() + "/categories.jsp?msg=updated");

        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().println("UPDATE ERROR: " + e.getMessage());
        }
    }
}