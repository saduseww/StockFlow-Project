<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login — StockFlow</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/bootstrap.min.css">

    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        :root {
            --bg:        #0D1117;
            --surface:   #161B22;
            --surface-2: #1C2330;
            --border:    #30363D;
            --accent:    #2F81F7;
            --accent-glow: rgba(47, 129, 247, 0.18);
            --success:   #3FB950;
            --warning:   #D29922;
            --danger:    #F85149;
            --text:      #E6EDF3;
            --muted:     #8B949E;
            --radius:    10px;
        }

        body {
            font-family: 'Inter', sans-serif;
            background: var(--bg);
            color: var(--text);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 24px;
            position: relative;
            overflow: hidden;
        }

        /* soft ambient glow behind the card */
        body::before {
            content: "";
            position: absolute;
            top: -20%;
            left: 50%;
            transform: translateX(-50%);
            width: 700px;
            height: 700px;
            background: radial-gradient(circle, rgba(47,129,247,0.16) 0%, rgba(47,129,247,0) 70%);
            pointer-events: none;
        }

        .login-wrap {
            position: relative;
            z-index: 1;
            width: 100%;
            max-width: 380px;
            display: flex;
            flex-direction: column;
            gap: 22px;
        }

        .brand {
            text-align: center;
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 6px;
        }

        .brand-mark {
            width: 52px;
            height: 52px;
            border-radius: 14px;
            background: var(--accent-glow);
            color: var(--accent);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
            margin-bottom: 4px;
        }

        .brand-title {
            font-size: 22px;
            font-weight: 700;
            letter-spacing: -0.4px;
        }
        .brand-title span { color: var(--accent); }

        .brand-sub {
            font-size: 13px;
            color: var(--muted);
        }

        .panel {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 14px;
            padding: 28px 26px;
            display: flex;
            flex-direction: column;
            gap: 16px;
        }

        .panel-heading {
            font-size: 16px;
            font-weight: 600;
            margin-bottom: 2px;
        }

        .panel-heading small {
            display: block;
            font-size: 12.5px;
            font-weight: 400;
            color: var(--muted);
            margin-top: 3px;
        }

        /* ── ERROR / SUCCESS MESSAGE ── */
        .form-msg {
            display: flex;
            align-items: flex-start;
            gap: 9px;
            border-radius: 9px;
            padding: 11px 13px;
            font-size: 13px;
            line-height: 1.45;
        }

        .form-msg.error {
            background: rgba(248,81,73,.10);
            border: 1px solid rgba(248,81,73,.28);
            color: #FFA8A3;
        }

        .form-msg.success {
            background: rgba(63,185,80,.10);
            border: 1px solid rgba(63,185,80,.28);
            color: #8FE0A0;
        }

        .form-msg .msg-icon { font-size: 14px; line-height: 1.45; }

        .form-group { display: flex; flex-direction: column; gap: 6px; }

        .form-label {
            font-size: 12px;
            font-weight: 500;
            color: var(--muted);
            text-transform: uppercase;
            letter-spacing: .06em;
        }

        .input-wrap { position: relative; }

        .input-icon {
            position: absolute;
            left: 13px;
            top: 50%;
            transform: translateY(-50%);
            font-size: 14px;
            color: var(--muted);
            pointer-events: none;
        }

        .form-input {
            width: 100%;
            background: var(--surface-2);
            border: 1px solid var(--border);
            border-radius: var(--radius);
            padding: 11px 14px 11px 38px;
            color: var(--text);
            font-family: inherit;
            font-size: 14px;
            outline: none;
            transition: border-color .2s, box-shadow .2s;
        }

        .form-input:focus {
            border-color: var(--accent);
            box-shadow: 0 0 0 3px var(--accent-glow);
        }

        .form-input::placeholder { color: var(--muted); }

        .form-row-between {
            display: flex;
            align-items: center;
            justify-content: space-between;
            font-size: 12.5px;
        }

        .remember-me {
            display: flex;
            align-items: center;
            gap: 7px;
            color: var(--muted);
        }

        .remember-me input[type="checkbox"] {
            width: 14px;
            height: 14px;
            accent-color: var(--accent);
        }

        .forgot-link {
            color: var(--accent);
            text-decoration: none;
            font-weight: 500;
        }
        .forgot-link:hover { text-decoration: underline; }

        .btn-login {
            width: 100%;
            padding: 12px;
            background: var(--accent);
            border: none;
            border-radius: var(--radius);
            color: #fff;
            font-family: inherit;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            margin-top: 4px;
            transition: opacity .2s, transform .1s;
        }
        .btn-login:hover  { opacity: .88; }
        .btn-login:active { transform: scale(.98); }

        .footer-note {
            text-align: center;
            font-size: 12px;
            color: var(--muted);
        }
    </style>
</head>
<body>

<%
/* ── FRONT-END ONLY: reads ?error= / ?msg= query params so a backend
     LoginServlet can redirect back here with a reason. No auth logic
     lives in this page yet — wire your servlet to POST to whatever
     action you choose and redirect with one of these params. ── */
String error = request.getParameter("error");
String msg   = request.getParameter("msg");

String errorText = null;
if ("invalid".equals(error)) {
    errorText = "Incorrect username or password. Please try again.";
} else if ("empty".equals(error)) {
    errorText = "Please enter both a username and password.";
} else if ("session".equals(error)) {
    errorText = "Your session expired. Please log in again.";
} else if (error != null) {
    errorText = "Something went wrong. Please try again.";
}

String successText = null;
if ("loggedout".equals(msg)) {
    successText = "You've been logged out successfully.";
}
%>

<div class="login-wrap">

    <div class="brand">
        <div class="brand-mark">📦</div>
        <div class="brand-title">Stock<span>Flow</span></div>
        <div class="brand-sub">Inventory &amp; Sales Management</div>
    </div>

    <div class="panel">
        <div class="panel-heading">
            Welcome back
            <small>Sign in to access your dashboard</small>
        </div>

        <% if (errorText != null) { %>
        <div class="form-msg error">
            <span class="msg-icon">⚠️</span>
            <span><%= errorText %></span>
        </div>
        <% } %>

        <% if (successText != null) { %>
        <div class="form-msg success">
            <span class="msg-icon">✅</span>
            <span><%= successText %></span>
        </div>
        <% } %>

        <form action="LoginServlet" method="post">
            <div class="form-group" style="margin-bottom:14px;">
                <label class="form-label">Username</label>
                <div class="input-wrap">
                    <span class="input-icon">👤</span>
                    <input class="form-input" type="text" name="username"
                           placeholder="Enter your username" required autofocus>
                </div>
            </div>

            <div class="form-group" style="margin-bottom:10px;">
                <label class="form-label">Password</label>
                <div class="input-wrap">
                    <span class="input-icon">🔒</span>
                    <input class="form-input" type="password" name="password"
                           placeholder="Enter your password" required>
                </div>
            </div>

            <div class="form-row-between" style="margin-bottom:6px;">
                <label class="remember-me">
                    <input type="checkbox" name="remember">
                    Remember me
                </label>
                <a class="forgot-link" href="#">Forgot password?</a>
            </div>

            <button class="btn-login" type="submit">Sign In</button>
        </form>
    </div>

    <div class="footer-note">© 2026 StockFlow. All rights reserved.</div>
</div>

</body>
</html>