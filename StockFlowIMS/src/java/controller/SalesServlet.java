package controller;

import model.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.WebServlet;

@WebServlet("/SalesServlet")
public class SalesServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");

        if ("sell".equals(action)) {
            sellProduct(req, resp);
        }
    }

    private void sellProduct(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        try {
            Connection con = DBConnection.getConnection();

            int productId = Integer.parseInt(req.getParameter("product_id"));
            int qty = Integer.parseInt(req.getParameter("qty"));

            // 1. Get product price + stock
            PreparedStatement ps1 = con.prepareStatement("SELECT * FROM product WHERE id=?");
            ps1.setInt(1, productId);

            ResultSet rs = ps1.executeQuery();

            if (rs.next()) {

                double price = rs.getDouble("price");
                int stock = rs.getInt("qty");
                // CHECK STOCK
                if (qty > stock) {
                    resp.getWriter().println("Not enough stock!");
                    return;
                }

                double total = price * qty;

                // 2. Insert into sales table
                PreparedStatement ps2 = con.prepareStatement(
                        "INSERT INTO sales(product_id, qty, total) VALUES(?,?,?)"
                );

                ps2.setInt(1, productId);
                ps2.setInt(2, qty);
                ps2.setDouble(3, total);

                ps2.executeUpdate();

                // 3. Update stock
                PreparedStatement ps3 = con.prepareStatement(
                        "UPDATE product SET qty = qty - ? WHERE id=?"
                );

                ps3.setInt(1, qty);
                ps3.setInt(2, productId);

                ps3.executeUpdate();

                resp.sendRedirect(req.getContextPath() + "/sales.jsp?msg=sold");
            }

        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().println("SALE ERROR: " + e.getMessage());
        }
    }
}