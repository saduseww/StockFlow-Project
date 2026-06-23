package controller;

import model.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.WebServlet;

@WebServlet("/CustomerServlet")
public class CustomerServlet extends HttpServlet {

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
                addCustomer(req, resp);
                break;

            case "delete":
                deleteCustomer(req, resp);
                break;

            case "update":
                updateCustomer(req, resp);
                break;

            default:
                resp.getWriter().println("Invalid action");
        }
    }

    // ADD CUSTOMER
    private void addCustomer(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        try {
            Connection con = DBConnection.getConnection();

            String sql = "INSERT INTO customer(name, phone, email, address) VALUES(?,?,?,?)";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, req.getParameter("name"));
            ps.setString(2, req.getParameter("phone"));
            ps.setString(3, req.getParameter("email"));
            ps.setString(4, req.getParameter("address"));

            ps.executeUpdate();

            resp.sendRedirect(req.getContextPath() + "/customers.jsp?msg=added");

        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().println("ADD ERROR: " + e.getMessage());
        }
    }

    // DELETE CUSTOMER
    private void deleteCustomer(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        try {
            Connection con = DBConnection.getConnection();

            String sql = "DELETE FROM customer WHERE id=?";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, Integer.parseInt(req.getParameter("id")));

            ps.executeUpdate();

            resp.sendRedirect(req.getContextPath() + "/customers.jsp?msg=deleted");

        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().println("DELETE ERROR: " + e.getMessage());
        }
    }

    // UPDATE CUSTOMER
    private void updateCustomer(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        try {
            Connection con = DBConnection.getConnection();

            String sql = "UPDATE customer SET name=?, phone=?, email=?, address=? WHERE id=?";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, req.getParameter("name"));
            ps.setString(2, req.getParameter("phone"));
            ps.setString(3, req.getParameter("email"));
            ps.setString(4, req.getParameter("address"));
            ps.setInt(5, Integer.parseInt(req.getParameter("id")));

            ps.executeUpdate();

            resp.sendRedirect(req.getContextPath() + "/customers.jsp?msg=updated");

        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().println("UPDATE ERROR: " + e.getMessage());
        }
    }
}