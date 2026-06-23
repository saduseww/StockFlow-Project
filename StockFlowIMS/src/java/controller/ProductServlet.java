package controller;

import model.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.WebServlet;

@WebServlet("/ProductServlet")
public class ProductServlet extends HttpServlet {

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
                addProduct(req, resp);
                break;
            case "delete":
                deleteProduct(req, resp);
                break;
            case "update":
                updateProduct(req, resp);
                break;
            default:
                resp.getWriter().println("Invalid action");
        }
    }

    private void addProduct(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        try {
            Connection con = DBConnection.getConnection();

            String sql = "INSERT INTO product(name, qty, price) VALUES(?,?,?)";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, req.getParameter("name"));
            ps.setInt(2, Integer.parseInt(req.getParameter("qty")));
            ps.setDouble(3, Double.parseDouble(req.getParameter("price")));

            ps.executeUpdate();

           resp.sendRedirect(req.getContextPath() + "/products.jsp?msg=added");

        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().println("ADD ERROR: " + e.getMessage());
        }
    }

    private void deleteProduct(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        try {
            Connection con = DBConnection.getConnection();

            String sql = "DELETE FROM product WHERE id=?";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, Integer.parseInt(req.getParameter("id")));

            ps.executeUpdate();

            resp.sendRedirect(req.getContextPath() + "/products.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().println("DELETE ERROR: " + e.getMessage());
        }
    }

    private void updateProduct(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        try {
            Connection con = DBConnection.getConnection();

            String sql = "UPDATE product SET name=?, qty=?, price=? WHERE id=?";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, req.getParameter("name"));
            ps.setInt(2, Integer.parseInt(req.getParameter("qty")));
            ps.setDouble(3, Double.parseDouble(req.getParameter("price")));
            ps.setInt(4, Integer.parseInt(req.getParameter("id")));

            ps.executeUpdate();

            resp.sendRedirect(req.getContextPath() + "/products.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().println("UPDATE ERROR: " + e.getMessage());
        }
    }
}