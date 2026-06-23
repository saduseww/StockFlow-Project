<%@page import="java.sql.*"%>
<%@page import="java.util.*"%>
<%@page import="model.DBConnection"%>
<%@page import="model.AIService"%>
<%@page import="model.AIService.Alert"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard — StockFlow</title>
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

        /* ── ERROR BANNER ── */
        .error-banner {
            display: flex;
            align-items: flex-start;
            gap: 12px;
            background: rgba(248,81,73,.10);
            border: 1px solid rgba(248,81,73,.25);
            border-left: 4px solid var(--danger);
            border-radius: 12px;
            padding: 16px 20px;
        }

        .error-icon { font-size: 20px; line-height: 1.3; }

        .error-body { font-size: 14px; line-height: 1.5; }
        .error-body .error-title { font-weight: 700; color: var(--danger); display: block; margin-bottom: 2px; }
        .error-body .error-detail { color: var(--muted); font-size: 13px; }

        /* ── STAT CARD GRID ── */
        .stat-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 20px;
        }

        .stat-grid.cols-3 { grid-template-columns: repeat(3, 1fr); }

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
        .stat-card.c-muted    { --accent-color: var(--border); opacity: .55; }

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
            font-size: 28px;
            font-weight: 700;
            letter-spacing: -0.5px;
            font-variant-numeric: tabular-nums;
        }

        .stat-value .currency {
            font-size: 15px;
            font-weight: 600;
            color: var(--muted);
            margin-right: 4px;
        }

        .stat-value.is-na { color: var(--muted); font-size: 18px; }

        .stat-sub { font-size: 12px; color: var(--muted); }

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

        /* ── CHART CARD ── */
        .chart-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 14px;
            padding: 24px;
            height: 400px;
            display: flex;
            flex-direction: column;
            gap: 16px;
        }

        .chart-card-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .chart-card-title { font-size: 15px; font-weight: 600; }
        .chart-card-title small {
            display: block;
            font-size: 12px;
            font-weight: 400;
            color: var(--muted);
            margin-top: 2px;
        }

        .chart-canvas-wrap { flex: 1; position: relative; }

        .chart-empty {
            flex: 1;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            color: var(--muted);
            gap: 8px;
        }
        .chart-empty .icon { font-size: 30px; }
        .chart-empty p { font-size: 13px; }

        /* ── AI ALERTS WIDGET ── */
        .ai-alerts-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 14px;
            padding: 20px 24px;
            display: flex;
            flex-direction: column;
            gap: 14px;
        }

        .ai-alert-row {
            display: flex;
            align-items: flex-start;
            gap: 10px;
            padding: 10px 14px;
            border-radius: 9px;
            font-size: 13px;
            border: 1px solid var(--border);
        }
        .ai-alert-row.sev-danger  { background: rgba(248,81,73,.08);  border-color: rgba(248,81,73,.22); }
        .ai-alert-row.sev-warning { background: rgba(210,153,34,.08); border-color: rgba(210,153,34,.22); }
        .ai-alert-row.sev-info    { background: rgba(163,113,247,.08); border-color: rgba(163,113,247,.22); }

        @media (max-width: 1100px) {
            .stat-grid { grid-template-columns: repeat(2, 1fr); }
        }
        @media (max-width: 640px) {
            .stat-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>

<%
boolean dbError = false;
String dbErrorMessage = null;

int products = 0, customers = 0, suppliers = 0, lowStock = 0;
double sales = 0, purchases = 0, profit = 0;
List<Alert> aiAlerts = new ArrayList<>();

Connection con = null;
try {
    con = DBConnection.getConnection();

    ResultSet rs1 = con.prepareStatement("SELECT COUNT(*) FROM product").executeQuery();
    if (rs1.next()) products = rs1.getInt(1);

    ResultSet rs2 = con.prepareStatement("SELECT COUNT(*) FROM customer").executeQuery();
    if (rs2.next()) customers = rs2.getInt(1);

    ResultSet rs3 = con.prepareStatement("SELECT COUNT(*) FROM supplier").executeQuery();
    if (rs3.next()) suppliers = rs3.getInt(1);

    ResultSet rs4 = con.prepareStatement("SELECT SUM(total) FROM sales").executeQuery();
    if (rs4.next()) sales = rs4.getDouble(1);

    ResultSet rs5 = con.prepareStatement("SELECT SUM(total) FROM purchases").executeQuery();
    if (rs5.next()) purchases = rs5.getDouble(1);

    ResultSet rs6 = con.prepareStatement("SELECT COUNT(*) FROM product WHERE qty < 5").executeQuery();
    if (rs6.next()) lowStock = rs6.getInt(1);

    profit = sales - purchases;

    aiAlerts = AIService.getAlerts(con);

} catch (Exception e) {
    dbError = true;
    dbErrorMessage = e.getMessage();
} finally {
    if (con != null) { try { con.close(); } catch (Exception ignored) {} }
}

String profitColorClass = (profit >= 0) ? "c-success" : "c-danger";
boolean hasLowStock = lowStock > 0;
%>

<!-- SIDEBAR -->
<nav class="sidebar">
    <div class="sidebar-brand">Stock<span>Flow</span></div>
    <a href="dashboard.jsp" class="nav-item active"><span class="icon">🏠</span> Dashboard</a>
    <a href="products.jsp"  class="nav-item"><span class="icon">📦</span> Products</a>
    <a href="categories.jsp"class="nav-item"><span class="icon">📁</span> Categories</a>
    <a href="customers.jsp" class="nav-item"><span class="icon">👥</span> Customers</a>
    <a href="sales.jsp"     class="nav-item"><span class="icon">💰</span> Sales</a>
    <a href="purchases.jsp" class="nav-item"><span class="icon">🧾</span> Purchases</a>
    <a href="reports.jsp"   class="nav-item"><span class="icon">📊</span> Reports</a>
    <a href="analytics.jsp" class="nav-item"><span class="icon">🤖</span> AI Insights</a>
    <a href="index.jsp"     class="nav-item" style="margin-top:auto;"><span class="icon">🚪</span> Logout</a>
</nav>

<!-- MAIN -->
<div class="main">

    <!-- Page header -->
    <div class="page-header">
        <div class="page-title">
            Dashboard
            <small>Welcome back — here's what's happening</small>
        </div>
    </div>

    <!-- DB ERROR BANNER -->
    <% if (dbError) { %>
    <div class="error-banner">
        <span class="error-icon">⚠️</span>
        <div class="error-body">
            <span class="error-title">Couldn't load some dashboard data</span>
            We're having trouble reaching the database right now, so the figures below may be incomplete.
            <% if (dbErrorMessage != null) { %>
            <div class="error-detail">Details: <%= dbErrorMessage %></div>
            <% } %>
        </div>
    </div>
    <% } %>

    <!-- Row 1: counts + sales -->
    <div class="stat-grid">
        <div class="stat-card <%= dbError ? "c-muted" : "c-accent" %>">
            <div class="stat-top">
                <span class="stat-label">Total Products</span>
                <span class="stat-icon">📦</span>
            </div>
            <div class="stat-value <%= dbError ? "is-na" : "" %>"><%= dbError ? "—" : String.valueOf(products) %></div>
            <div class="stat-sub">Items in catalogue</div>
        </div>

        <div class="stat-card <%= dbError ? "c-muted" : "c-success" %>">
            <div class="stat-top">
                <span class="stat-label">Customers</span>
                <span class="stat-icon">👥</span>
            </div>
            <div class="stat-value <%= dbError ? "is-na" : "" %>"><%= dbError ? "—" : String.valueOf(customers) %></div>
            <div class="stat-sub">Registered customers</div>
        </div>

        <div class="stat-card <%= dbError ? "c-muted" : "c-warning" %>">
            <div class="stat-top">
                <span class="stat-label">Suppliers</span>
                <span class="stat-icon">🚚</span>
            </div>
            <div class="stat-value <%= dbError ? "is-na" : "" %>"><%= dbError ? "—" : String.valueOf(suppliers) %></div>
            <div class="stat-sub">Active suppliers</div>
        </div>

        <div class="stat-card <%= dbError ? "c-muted" : "c-accent" %>">
            <div class="stat-top">
                <span class="stat-label">Total Sales</span>
                <span class="stat-icon">💰</span>
            </div>
            <div class="stat-value <%= dbError ? "is-na" : "" %>">
                <% if (dbError) { %>—<% } else { %><span class="currency">Rs.</span><%= String.format("%,.2f", sales) %><% } %>
            </div>
            <div class="stat-sub">Revenue to date</div>
        </div>
    </div>

    <!-- Row 2: money -->
    <div class="stat-grid cols-3">
        <div class="stat-card <%= dbError ? "c-muted" : "c-danger" %>">
            <div class="stat-top">
                <span class="stat-label">Purchases</span>
                <span class="stat-icon">🧾</span>
            </div>
            <div class="stat-value <%= dbError ? "is-na" : "" %>">
                <% if (dbError) { %>—<% } else { %><span class="currency">Rs.</span><%= String.format("%,.2f", purchases) %><% } %>
            </div>
            <div class="stat-sub">Stock spend to date</div>
        </div>

        <div class="stat-card <%= dbError ? "c-muted" : profitColorClass %>">
            <div class="stat-top">
                <span class="stat-label">Profit</span>
                <span class="stat-icon"><%= dbError ? "❓" : (profit >= 0 ? "📈" : "📉") %></span>
            </div>
            <div class="stat-value <%= dbError ? "is-na" : "" %>">
                <% if (dbError) { %>—<% } else { %><span class="currency">Rs.</span><%= String.format("%,.2f", profit) %><% } %>
            </div>
            <div class="stat-sub">Sales minus purchases</div>
        </div>

        <div class="stat-card <%= dbError ? "c-muted" : "c-info" %>">
            <div class="stat-top">
                <span class="stat-label">Low Stock</span>
                <span class="stat-icon">⚠️</span>
            </div>
            <div class="stat-value <%= dbError ? "is-na" : "" %>"><%= dbError ? "—" : String.valueOf(lowStock) %></div>
            <div class="stat-sub">Products below 5 units</div>
        </div>
    </div>

    <!-- LOW STOCK ALERT -->
    <% if (!dbError) { %>
    <div class="<%= hasLowStock ? "alert-banner" : "alert-banner is-clear" %>">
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
    <% } %>

    <!-- AI ALERTS WIDGET -->
    <% if (!dbError && !aiAlerts.isEmpty()) { %>
    <div class="ai-alerts-card">
        <div class="chart-card-header">
            <div class="chart-card-title">
                🤖 AI Alerts
                <small>Auto-detected from recent stock &amp; sales activity</small>
            </div>
            <a class="alert-link" href="analytics.jsp">View all →</a>
        </div>
        <%
            int shown = 0;
            for (Alert a : aiAlerts) {
                if (shown >= 3) break;
                shown++;
                String aiIcon = a.severity.equals("danger") ? "⚠️" : a.severity.equals("warning") ? "🟡" : "ℹ️";
        %>
        <div class="ai-alert-row sev-<%= a.severity %>">
            <span><%= aiIcon %></span>
            <span><b><%= a.type %>:</b> <%= a.message %></span>
        </div>
        <% } %>
    </div>
    <% } %>

    <!-- CHART -->
    <div class="chart-card">
        <div class="chart-card-header">
            <div class="chart-card-title">
                Sales Overview
                <small>Monthly sales, purchases &amp; profit trend</small>
            </div>
        </div>
        <% if (dbError) { %>
        <div class="chart-empty">
            <span class="icon">📉</span>
            <p>Chart unavailable while the database is unreachable.</p>
        </div>
        <% } else { %>
        <div class="chart-canvas-wrap">
            <canvas id="salesChart"></canvas>
        </div>
        <% } %>
    </div>

</div>

<!-- ✅ FIXED: Chart.js from CDN (was 404 local file) -->
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>

<% if (!dbError) { %>
<script>
const ctx = document.getElementById('salesChart').getContext('2d');

new Chart(ctx, {
    type: 'line',
    data: {
        labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
        datasets: [
            {
                label: 'Sales',
                data: [12000, 19000, 15000, 22000, 28000, 30000],
                borderColor: '#2F81F7',
                backgroundColor: 'rgba(47,129,247,0.12)',
                pointBackgroundColor: '#2F81F7',
                pointBorderColor: '#0D1117',
                pointRadius: 3,
                borderWidth: 2,
                tension: 0.4,
                fill: true
            },
            {
                label: 'Purchases',
                data: [8000, 12000, 10000, 15000, 17000, 19000],
                borderColor: '#D29922',
                backgroundColor: 'rgba(210,153,34,0.08)',
                pointBackgroundColor: '#D29922',
                pointBorderColor: '#0D1117',
                pointRadius: 3,
                borderWidth: 2,
                tension: 0.4,
                fill: true
            },
            {
                label: 'Profit',
                data: [4000, 7000, 5000, 7000, 11000, 11000],
                borderColor: '#3FB950',
                backgroundColor: 'rgba(63,185,80,0.08)',
                pointBackgroundColor: '#3FB950',
                pointBorderColor: '#0D1117',
                pointRadius: 3,
                borderWidth: 2,
                tension: 0.4,
                fill: true
            }
        ]
    },
    options: {
        responsive: true,
        maintainAspectRatio: false,
        interaction: { mode: 'index', intersect: false },
        plugins: {
            legend: {
                labels: {
                    color: '#E6EDF3',
                    usePointStyle: true,
                    pointStyle: 'circle',
                    boxWidth: 8,
                    font: { family: 'Inter', size: 12 }
                }
            },
            tooltip: {
                backgroundColor: '#161B22',
                borderColor: '#30363D',
                borderWidth: 1,
                titleColor: '#E6EDF3',
                bodyColor: '#E6EDF3',
                padding: 10,
                cornerRadius: 8,
                titleFont: { family: 'Inter' },
                bodyFont: { family: 'Inter' }
            }
        },
        scales: {
            x: {
                ticks: { color: '#8B949E', font: { family: 'Inter', size: 11 } },
                grid: { color: '#21262D' }
            },
            y: {
                ticks: { color: '#8B949E', font: { family: 'Inter', size: 11 } },
                grid: { color: '#21262D' }
            }
        }
    }
});
</script>
<% } %>

<!-- ✅ FIXED: Bootstrap JS from CDN (was 404 local file) -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>