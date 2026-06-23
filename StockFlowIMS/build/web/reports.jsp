<%@page import="java.sql.*"%>
<%@page import="model.DBConnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reports — StockFlow</title>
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
            --info:      #A371F7;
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
        }

        /* ── SIDEBAR ── */
        .sidebar {
            width: 230px;
            min-height: 100vh;
            background: var(--surface);
            border-right: 1px solid var(--border);
            padding: 28px 16px;
            position: fixed;
            top: 0; left: 0;
            display: flex;
            flex-direction: column;
            gap: 8px;
        }

        .sidebar-brand {
            font-size: 20px;
            font-weight: 700;
            color: var(--text);
            letter-spacing: -0.5px;
            padding: 0 8px 20px;
            border-bottom: 1px solid var(--border);
            margin-bottom: 8px;
        }

        .sidebar-brand span { color: var(--accent); }

        .nav-item {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 9px 12px;
            border-radius: var(--radius);
            color: var(--muted);
            text-decoration: none;
            font-size: 14px;
            font-weight: 500;
            transition: all .18s ease;
        }

        .nav-item:hover, .nav-item.active {
            background: var(--accent-glow);
            color: var(--accent);
        }

        .nav-item .icon { width: 18px; text-align: center; }

        /* ── MAIN ── */
        .main {
            margin-left: 230px;
            flex: 1;
            padding: 32px 36px;
            display: flex;
            flex-direction: column;
            gap: 28px;
        }

        /* ── PAGE HEADER ── */
        .page-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .page-title { font-size: 22px; font-weight: 700; letter-spacing: -0.4px; }
        .page-title small { display: block; font-size: 13px; font-weight: 400; color: var(--muted); margin-top: 2px; }

        /* ── STAT CARD GRID ── */
        .stat-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 20px;
        }

        .stat-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 14px;
            padding: 22px 24px;
            display: flex;
            flex-direction: column;
            gap: 10px;
            position: relative;
            overflow: hidden;
            animation: cardIn .35s ease both;
        }

        .stat-grid .stat-card:nth-child(1) { animation-delay: .03s; }
        .stat-grid .stat-card:nth-child(2) { animation-delay: .07s; }
        .stat-grid .stat-card:nth-child(3) { animation-delay: .11s; }
        .stat-grid .stat-card:nth-child(4) { animation-delay: .15s; }
        .stat-grid .stat-card:nth-child(5) { animation-delay: .19s; }
        .stat-grid .stat-card:nth-child(6) { animation-delay: .23s; }

        @keyframes cardIn {
            from { opacity: 0; transform: translateY(8px); }
            to   { opacity: 1; transform: translateY(0); }
        }

        .stat-card::before {
            content: "";
            position: absolute;
            top: 0; left: 0;
            width: 100%;
            height: 3px;
            background: var(--accent-color, var(--accent));
        }

        .stat-card.c-accent   { --accent-color: var(--accent); }
        .stat-card.c-success  { --accent-color: var(--success); }
        .stat-card.c-warning  { --accent-color: var(--warning); }
        .stat-card.c-danger   { --accent-color: var(--danger); }
        .stat-card.c-info     { --accent-color: var(--info); }

        .stat-top {
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .stat-label {
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: .08em;
            color: var(--muted);
        }

        .stat-icon {
            width: 34px;
            height: 34px;
            border-radius: 9px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 16px;
            background: color-mix(in srgb, var(--accent-color, var(--accent)) 16%, transparent);
        }

        .stat-value {
            font-size: 30px;
            font-weight: 700;
            letter-spacing: -0.5px;
            font-variant-numeric: tabular-nums;
        }

        .stat-value .currency {
            font-size: 16px;
            font-weight: 600;
            color: var(--muted);
            margin-right: 4px;
        }

        .stat-sub {
            font-size: 12px;
            color: var(--muted);
        }

        /* profit card special-cases color based on sign via inline style */

        /* ── ALERT BANNER ── */
        .alert-banner {
            display: flex;
            align-items: center;
            gap: 12px;
            background: rgba(248,81,73,.10);
            border: 1px solid rgba(248,81,73,.25);
            border-left: 4px solid var(--danger);
            border-radius: 12px;
            padding: 16px 20px;
        }

        .alert-banner.is-clear {
            background: rgba(63,185,80,.10);
            border-color: rgba(63,185,80,.25);
            border-left-color: var(--success);
        }

        .alert-icon { font-size: 20px; }

        .alert-text { font-size: 14px; }
        .alert-text b { font-weight: 700; }

        .alert-text .danger-text { color: var(--danger); }
        .alert-text .clear-text  { color: var(--success); }

        .alert-link {
            margin-left: auto;
            font-size: 13px;
            font-weight: 600;
            color: var(--accent);
            text-decoration: none;
            white-space: nowrap;
        }
        .alert-link:hover { text-decoration: underline; }

        @media (max-width: 980px) {
            .stat-grid { grid-template-columns: repeat(2, 1fr); }
        }
        @media (max-width: 640px) {
            .stat-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>

<%
Connection con = DBConnection.getConnection();

/* ================= TOTAL PRODUCTS ================= */
int totalProducts = 0;
PreparedStatement ps1 = con.prepareStatement("SELECT COUNT(*) FROM product");
ResultSet rs1 = ps1.executeQuery();
if (rs1.next()) totalProducts = rs1.getInt(1);

/* ================= TOTAL CUSTOMERS ================= */
int totalCustomers = 0;
PreparedStatement ps2 = con.prepareStatement("SELECT COUNT(*) FROM customer");
ResultSet rs2 = ps2.executeQuery();
if (rs2.next()) totalCustomers = rs2.getInt(1);

/* ================= TOTAL SUPPLIERS ================= */
int totalSuppliers = 0;
PreparedStatement ps3 = con.prepareStatement("SELECT COUNT(*) FROM supplier");
ResultSet rs3 = ps3.executeQuery();
if (rs3.next()) totalSuppliers = rs3.getInt(1);

/* ================= TOTAL SALES ================= */
double totalSales = 0;
PreparedStatement ps4 = con.prepareStatement("SELECT SUM(total) FROM sales");
ResultSet rs4 = ps4.executeQuery();
if (rs4.next()) totalSales = rs4.getDouble(1);

/* ================= TOTAL PURCHASES ================= */
double totalPurchases = 0;
PreparedStatement ps5 = con.prepareStatement("SELECT SUM(total) FROM purchases");
ResultSet rs5 = ps5.executeQuery();
if (rs5.next()) totalPurchases = rs5.getDouble(1);

/* ================= PROFIT ================= */
double profit = totalSales - totalPurchases;

/* ================= LOW STOCK COUNT ================= */
int lowStock = 0;
PreparedStatement ps6 = con.prepareStatement("SELECT COUNT(*) FROM product WHERE stock < 5");
ResultSet rs6 = ps6.executeQuery();
if (rs6.next()) lowStock = rs6.getInt(1);

String profitColorClass = (profit >= 0) ? "c-success" : "c-danger";
%>

<!-- SIDEBAR -->
<nav class="sidebar">
    <div class="sidebar-brand">Stock<span>Flow</span></div>
    <a href="dashboard.jsp" class="nav-item"><span class="icon">🏠</span> Dashboard</a>
    <a href="products.jsp"  class="nav-item"><span class="icon">📦</span> Products</a>
    <a href="categories.jsp"class="nav-item"><span class="icon">📁</span> Categories</a>
  
    <a href="customers.jsp" class="nav-item"><span class="icon">👥</span> Customers</a>
    <a href="sales.jsp"     class="nav-item"><span class="icon">💰</span> Sales</a>
    <a href="purchases.jsp" class="nav-item"><span class="icon">🧾</span> Purchases</a>
    <a href="reports.jsp"   class="nav-item active"><span class="icon">📊</span> Reports</a>
    <a href="analytics.jsp" class="nav-item"><span class="icon">🤖</span> AI Insights</a>
    <a href="index.jsp"     class="nav-item" style="margin-top:auto;"><span class="icon">🚪</span> Logout</a>
</nav>

<!-- MAIN -->
<div class="main">

    <!-- Page header -->
    <div class="page-header">
        <div class="page-title">
            Reports
            <small>Business overview at a glance</small>
        </div>
    </div>

    <!-- Row 1: counts -->
    <div class="stat-grid">
        <div class="stat-card c-accent">
            <div class="stat-top">
                <span class="stat-label">Total Products</span>
                <span class="stat-icon">📦</span>
            </div>
            <div class="stat-value"><%= totalProducts %></div>
            <div class="stat-sub">Items in catalogue</div>
        </div>

        <div class="stat-card c-success">
            <div class="stat-top">
                <span class="stat-label">Total Customers</span>
                <span class="stat-icon">👥</span>
            </div>
            <div class="stat-value"><%= totalCustomers %></div>
            <div class="stat-sub">Registered customers</div>
        </div>

        <div class="stat-card c-warning">
            <div class="stat-top">
                <span class="stat-label">Total Suppliers</span>
                <span class="stat-icon">🚚</span>
            </div>
            <div class="stat-value"><%= totalSuppliers %></div>
            <div class="stat-sub">Active suppliers</div>
        </div>
    </div>

    <!-- Row 2: money -->
    <div class="stat-grid">
        <div class="stat-card c-accent">
            <div class="stat-top">
                <span class="stat-label">Total Sales</span>
                <span class="stat-icon">💰</span>
            </div>
            <div class="stat-value"><span class="currency">Rs.</span><%= String.format("%,.2f", totalSales) %></div>
            <div class="stat-sub">Revenue to date</div>
        </div>

        <div class="stat-card c-danger">
            <div class="stat-top">
                <span class="stat-label">Total Purchases</span>
                <span class="stat-icon">🧾</span>
            </div>
            <div class="stat-value"><span class="currency">Rs.</span><%= String.format("%,.2f", totalPurchases) %></div>
            <div class="stat-sub">Stock spend to date</div>
        </div>

        <div class="stat-card <%= profitColorClass %>">
            <div class="stat-top">
                <span class="stat-label">Profit</span>
                <span class="stat-icon"><%= (profit >= 0) ? "📈" : "📉" %></span>
            </div>
            <div class="stat-value"><span class="currency">Rs.</span><%= String.format("%,.2f", profit) %></div>
            <div class="stat-sub">Sales minus purchases</div>
        </div>
    </div>

    <!-- LOW STOCK ALERT -->
    <%
    boolean hasLowStock = lowStock > 0;
    String alertClass = hasLowStock ? "alert-banner" : "alert-banner is-clear";
    %>
    <div class="<%= alertClass %>">
        <span class="alert-icon"><%= hasLowStock ? "⚠️" : "✅" %></span>
        <span class="alert-text">
            <% if (hasLowStock) { %>
                <span class="danger-text">Low Stock Alert</span> — <b><%= lowStock %></b> product<%= lowStock == 1 ? "" : "s" %> below 5 units in stock.
            <% } else { %>
                <span class="clear-text">All Clear</span> — no products are currently low on stock.
            <% } %>
        </span>
        <% if (hasLowStock) { %>
        <a class="alert-link" href="products.jsp">View Products →</a>
        <% } %>
    </div>

</div>

<script src="${pageContext.request.contextPath}/js/bootstrap.bundle.min.js"></script>
</body>
</html>
