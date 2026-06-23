package controller;

import model.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.WebServlet;

@WebServlet("/PurchaseServlet")
public class PurchaseServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");

        if ("buy".equals(action)) {
            addPurchase(req, resp);
        }
    }

    private void addPurchase(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        try {
            Connection con = DBConnection.getConnection();

            int productId = Integer.parseInt(req.getParameter("product_id"));
            int qty = Integer.parseInt(req.getParameter("qty"));
            double cost = Double.parseDouble(req.getParameter("cost"));

            double total = qty * cost;

            // 1. INSERT INTO PURCHASES TABLE
            String sql1 = "INSERT INTO purchases(product_id, qty, cost, total) VALUES(?,?,?,?)";
            PreparedStatement ps1 = con.prepareStatement(sql1);

            ps1.setInt(1, productId);
            ps1.setInt(2, qty);
            ps1.setDouble(3, cost);
            ps1.setDouble(4, total);

            ps1.executeUpdate();

            // 2. UPDATE PRODUCT STOCK (INCREASE)
            String sql2 = "UPDATE product SET stock = stock + ? WHERE id=?";
            PreparedStatement ps2 = con.prepareStatement(sql2);

            ps2.setInt(1, qty);
            ps2.setInt(2, productId);

            ps2.executeUpdate();

            // SUCCESS REDIRECT
            resp.sendRedirect(req.getContextPath() + "/purchases.jsp?msg=added");

        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().println("PURCHASE ERROR: " + e.getMessage());
        }
    }
}