package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import model.DBConnection;

/**
 * Handles login form submissions from index.jsp.
 *
 * Expects POST params: username, password (and optional "remember" checkbox).
 *
 * On success  -> creates a session and redirects to dashboard.jsp
 * On failure  -> redirects back to index.jsp with an ?error=... param
 *                that index.jsp already knows how to display.
 *
 * NOTE: This checks against a table named "admin" with columns
 *       "username" and "password" (plain text, no hashing yet —
 *       see the security note at the bottom of this file).
 *       If your table/columns are named differently, change the
 *       SQL string in attemptLogin() below — that's the only place
 *       it needs to change.
 */
@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String contextPath = request.getContextPath();

        String username = request.getParameter("username");
        String password = request.getParameter("password");

        // ── Basic empty-field check ──
        if (isBlank(username) || isBlank(password)) {
            response.sendRedirect(contextPath + "/index.jsp?error=empty");
            return;
        }

        username = username.trim();

        try {
            String matchedUsername = attemptLogin(username, password);

            if (matchedUsername != null) {
                // ── Success: start a session and go to the dashboard ──
                HttpSession session = request.getSession(true);
                session.setAttribute("username", matchedUsername);
                session.setAttribute("loggedIn", true);

                // "Remember me" -> extend session timeout (in minutes).
                // This is a simple stand-in; a real "remember me" would
                // normally use a persistent cookie/token instead.
                String remember = request.getParameter("remember");
                if (remember != null) {
                    session.setMaxInactiveInterval(60 * 60 * 24 * 7); // 7 days
                } else {
                    session.setMaxInactiveInterval(60 * 30); // 30 minutes
                }

                response.sendRedirect(contextPath + "/dashboard.jsp");
            } else {
                // ── Wrong username/password ──
                response.sendRedirect(contextPath + "/index.jsp?error=invalid");
            }

        } catch (Exception e) {
            // ── DB connection/query failed: don't leak the stack trace,
            //    just tell the user something went wrong. ──
            e.printStackTrace();
            response.sendRedirect(contextPath + "/index.jsp?error=server");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Logging in via GET isn't supported; send them back to the form.
        response.sendRedirect(request.getContextPath() + "/index.jsp");
    }

    /**
     * Looks up the admin table for a matching username + password.
     * Returns the matched username on success, or null if no match
     * (or the table doesn't exist / query fails — caller decides
     * how to handle that).
     */
    private String attemptLogin(String username, String password) throws Exception {
        String sql = "SELECT username FROM admin WHERE username = ? AND password = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, username);
            ps.setString(2, password);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getString("username");
                }
            }
        }
        return null;
    }

    private boolean isBlank(String s) {
        return s == null || s.trim().isEmpty();
    }
}

/*
 * ───────────────────────────────────────────────────────────────
 * SECURITY NOTE (read this before this goes anywhere real):
 *
 * This checks the password as plain text, matching what's currently
 * in the "admin" table, because that's how the table was described.
 * That's fine to get the login flow working end-to-end for now, but
 * plain-text password storage is a real risk even for a small
 * student/business project — anyone with DB access (or a leaked
 * backup) can read every password directly.
 *
 * The standard fix is to store a hash instead of the raw password
 * (e.g. BCrypt via the jBCrypt library), and at login time hash the
 * submitted password and compare hashes — never compare plaintext.
 * That's a small, contained change (just attemptLogin() and however
 * you originally insert rows into "admin") whenever you're ready to
 * do it, and it doesn't require changing index.jsp at all.
 * ───────────────────────────────────────────────────────────────
 */