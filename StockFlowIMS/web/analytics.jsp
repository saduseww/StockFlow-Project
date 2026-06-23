<%@page import="java.sql.*"%>
<%@page import="java.util.*"%>
<%@page import="model.DBConnection"%>
<%@page import="model.AIService"%>
<%@page import="model.AIService.RestockItem"%>
<%@page import="model.AIService.MovementItem"%>
<%@page import="model.AIService.TrendPoint"%>
<%@page import="model.AIService.Alert"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>AI Insights — StockFlow</title>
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

        .page-header { display: flex; align-items: center; justify-content: space-between; }
        .page-title { font-size: 22px; font-weight: 700; letter-spacing: -0.4px; }
        .page-title small { display: block; font-size: 13px; font-weight: 400; color: var(--muted); margin-top: 2px; }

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

        /* ── SECTION CARD ── */
        .section-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 14px;
            padding: 24px;
            display: flex;
            flex-direction: column;
            gap: 18px;
        }

        .section-head { display: flex; align-items: flex-start; justify-content: space-between; gap: 16px; }
        .section-title { font-size: 16px; font-weight: 700; display: flex; align-items: center; gap: 8px; }
        .section-title small { display: block; font-size: 12px; font-weight: 400; color: var(--muted); margin-top: 3px; }

        .badge-pill {
            background: var(--accent-glow);
            color: var(--accent);
            border-radius: 20px;
            padding: 3px 10px;
            font-size: 12px;
            font-weight: 600;
            white-space: nowrap;
        }

        /* ── TABLE ── */
        table { width: 100%; border-collapse: collapse; }
        thead th {
            padding: 10px 14px;
            text-align: left;
            font-size: 11px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: .08em;
            color: var(--muted);
            background: var(--surface-2);
            border-bottom: 1px solid var(--border);
        }
        tbody tr { border-bottom: 1px solid var(--border); }
        tbody tr:last-child { border-bottom: none; }
        td { padding: 12px 14px; font-size: 13.5px; vertical-align: middle; }
        td.name-cell { font-weight: 500; }
        td.num-cell  { font-variant-numeric: tabular-nums; font-weight: 600; }

        .urgent-text  { color: var(--danger); }
        .soon-text    { color: var(--warning); }
        .fine-text    { color: var(--success); }
        .na-text      { color: var(--muted); }

        .tier-tag {
            display: inline-block;
            padding: 3px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
        }
        .tier-fast { background: rgba(63,185,80,.14);  color: var(--success); }
        .tier-slow { background: rgba(210,153,34,.14); color: var(--warning); }
        .tier-dead { background: rgba(248,81,73,.12);  color: var(--danger); }

        .empty-state { padding: 32px 20px; text-align: center; color: var(--muted); }
        .empty-state .icon { font-size: 30px; margin-bottom: 8px; }
        .empty-state p { font-size: 13px; }

        /* ── INSIGHT BOX ── */
        .insight-box {
            display: flex;
            align-items: center;
            gap: 12px;
            background: rgba(163,113,247,.10);
            border: 1px solid rgba(163,113,247,.25);
            border-left: 4px solid var(--info);
            border-radius: 12px;
            padding: 14px 18px;
            font-size: 13.5px;
        }
        .insight-box .icon { font-size: 18px; }

        /* ── CHART ── */
        .chart-wrap { position: relative; height: 280px; }

        /* two-up grid for feature 2 + 3 */
        .two-col { display: grid; grid-template-columns: 1.1fr 1fr; gap: 24px; align-items: start; }
        @media (max-width: 1100px) { .two-col { grid-template-columns: 1fr; } }

        /* ── ALERT LIST ── */
        .alert-row {
            display: flex;
            align-items: flex-start;
            gap: 12px;
            padding: 13px 16px;
            border-radius: 10px;
            font-size: 13.5px;
            border: 1px solid var(--border);
        }
        .alert-row + .alert-row { margin-top: 10px; }
        .alert-row.sev-danger  { background: rgba(248,81,73,.08);  border-color: rgba(248,81,73,.22); }
        .alert-row.sev-warning { background: rgba(210,153,34,.08); border-color: rgba(210,153,34,.22); }
        .alert-row.sev-info    { background: rgba(163,113,247,.08); border-color: rgba(163,113,247,.22); }
        .alert-icon { font-size: 16px; margin-top: 1px; }
        .alert-type { font-weight: 700; margin-right: 6px; }
        .sev-danger  .alert-type { color: var(--danger); }
        .sev-warning .alert-type { color: var(--warning); }
        .sev-info    .alert-type { color: var(--info); }
    </style>
</head>
<body>

<%
boolean dbError = false;
String dbErrorMessage = null;

List<RestockItem> restockList = new ArrayList<>();
List<MovementItem> movementList = new ArrayList<>();
Map<String, List<TrendPoint>> trends = new LinkedHashMap<>();
String weekendInsight = "";
List<Alert> alerts = new ArrayList<>();

Connection con = null;
try {
    con = DBConnection.getConnection();
    restockList    = AIService.getRestockPredictions(con);
    movementList   = AIService.getMovementAnalysis(con);
    trends         = AIService.getSalesTrends(con);
    weekendInsight = AIService.getWeekendInsight(con);
    alerts         = AIService.getAlerts(con);
} catch (Exception e) {
    dbError = true;
    dbErrorMessage = e.getMessage();
} finally {
    if (con != null) { try { con.close(); } catch (Exception ignored) {} }
}

List<TrendPoint> dailyTrend = trends.getOrDefault("daily", new ArrayList<>());

/* ── Pre-build JS data strings here so the scriptlet runs at page-render time ── */
StringBuilder mNames  = new StringBuilder();
StringBuilder mUnits  = new StringBuilder();
StringBuilder mColors = new StringBuilder();
for (int i = 0; i < movementList.size(); i++) {
    MovementItem m = movementList.get(i);
    if (i > 0) { mNames.append(","); mUnits.append(","); mColors.append(","); }
    mNames.append("\"").append(m.name.replace("\"", "'")).append("\"");
    mUnits.append(m.unitsSold);
    String color = m.tier.equals("Fast-Moving") ? "'#3FB950'"
                 : m.tier.equals("Dead Stock")   ? "'#F85149'"
                 :                                  "'#D29922'";
    mColors.append(color);
}

StringBuilder tLabels = new StringBuilder();
StringBuilder tAmts   = new StringBuilder();
for (int i = 0; i < dailyTrend.size(); i++) {
    TrendPoint p = dailyTrend.get(i);
    if (i > 0) { tLabels.append(","); tAmts.append(","); }
    tLabels.append("\"").append(p.label).append("\"");
    tAmts.append(p.total);
}
%>

<!-- SIDEBAR -->
<nav class="sidebar">
    <div class="sidebar-brand">Stock<span>Flow</span></div>
    <a href="dashboard.jsp"  class="nav-item"><span class="icon">🏠</span> Dashboard</a>
    <a href="products.jsp"   class="nav-item"><span class="icon">📦</span> Products</a>
    <a href="categories.jsp" class="nav-item"><span class="icon">📁</span> Categories</a>
    <a href="customers.jsp"  class="nav-item"><span class="icon">👥</span> Customers</a>
    <a href="sales.jsp"      class="nav-item"><span class="icon">💰</span> Sales</a>
    <a href="purchases.jsp"  class="nav-item"><span class="icon">🧾</span> Purchases</a>
    <a href="reports.jsp"    class="nav-item"><span class="icon">📊</span> Reports</a>
    <a href="analytics.jsp"  class="nav-item active"><span class="icon">🤖</span> AI Insights</a>
    <a href="index.jsp"      class="nav-item" style="margin-top:auto;"><span class="icon">🚪</span> Logout</a>
</nav>

<!-- MAIN -->
<div class="main">

    <div class="page-header">
        <div class="page-title">
            AI Insights
            <small>Rule-based demand forecasting, stock movement, sales trends &amp; alerts</small>
        </div>
    </div>

    <% if (dbError) { %>
    <div class="error-banner">
        <span class="error-icon">⚠️</span>
        <div class="error-body">
            <span class="error-title">Couldn't load AI insights</span>
            We're having trouble reaching the database, so analysis below may be incomplete.
            <% if (dbErrorMessage != null) { %>
            <div class="error-detail">Details: <%= dbErrorMessage %></div>
            <% } %>
        </div>
    </div>
    <% } %>

    <% if (!dbError) { %>

    <!-- ───────────── FEATURE 1: SMART RESTOCK PREDICTION ───────────── -->
    <div class="section-card">
        <div class="section-head">
            <div class="section-title">
                📦 Smart Restock Prediction
                <small>Based on average daily sales over the last 30 days</small>
            </div>
            <span class="badge-pill"><%= restockList.size() %> products</span>
        </div>

        <% if (restockList.isEmpty()) { %>
        <div class="empty-state"><div class="icon">📦</div><p>No products to analyze yet.</p></div>
        <% } else { %>
        <table>
            <thead>
                <tr>
                    <th>Product</th>
                    <th>Current Stock</th>
                    <th>Avg Daily Sales</th>
                    <th>Predicted Stockout</th>
                    <th>Suggested Restock</th>
                </tr>
            </thead>
            <tbody>
                <% for (RestockItem r : restockList) { %>
                <tr>
                    <td class="name-cell"><%= r.name %></td>
                    <td class="num-cell"><%= r.currentStock %></td>
                    <td class="num-cell"><%= String.format("%.2f", r.avgDailySales) %> units/day</td>
                    <td class="num-cell">
                        <% if (r.daysUntilStockout == null) { %>
                            <span class="na-text">No recent sales data</span>
                        <% } else {
                               double d = r.daysUntilStockout;
                               String cls = d <= 5 ? "urgent-text" : d <= 14 ? "soon-text" : "fine-text";
                        %>
                            <span class="<%= cls %>">
                                "<%= r.name %> may run out within <%= Math.max(0, Math.round(d)) %> day<%= Math.round(d) == 1 ? "" : "s" %>."
                            </span>
                        <% } %>
                    </td>
                    <td class="num-cell">
                        <% if (r.recommendedQty > 0) { %>
                            Recommended restock quantity: <b><%= r.recommendedQty %></b> units
                        <% } else { %>
                            <span class="na-text">—</span>
                        <% } %>
                    </td>
                </tr>
                <% } %>
            </tbody>
        </table>
        <% } %>
    </div>

    <div class="two-col">
        <!-- ───────────── FEATURE 2: FAST / SLOW / DEAD STOCK ───────────── -->
        <div class="section-card">
            <div class="section-head">
                <div class="section-title">
                    📊 Fast &amp; Slow Moving Product Analysis
                    <small>Units sold per product, last 30 days</small>
                </div>
            </div>

            <% if (movementList.isEmpty()) { %>
            <div class="empty-state"><div class="icon">📊</div><p>No products to analyze yet.</p></div>
            <% } else { %>
            <div class="chart-wrap"><canvas id="movementChart"></canvas></div>

            <table>
                <thead><tr><th>Product</th><th>Units Sold (30d)</th><th>Tier</th></tr></thead>
                <tbody>
                    <% for (MovementItem m : movementList) {
                           String tierClass = m.tier.equals("Fast-Moving") ? "tier-fast"
                                             : m.tier.equals("Dead Stock") ? "tier-dead" : "tier-slow";
                    %>
                    <tr>
                        <td class="name-cell"><%= m.name %></td>
                        <td class="num-cell"><%= m.unitsSold %></td>
                        <td><span class="tier-tag <%= tierClass %>"><%= m.tier %></span></td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
            <% } %>
        </div>

        <!-- ───────────── FEATURE 3: SALES TREND ANALYSIS ───────────── -->
        <div class="section-card">
            <div class="section-head">
                <div class="section-title">
                    📈 Sales Trend Analysis
                    <small>Daily totals, last 30 days</small>
                </div>
            </div>

            <% if (dailyTrend.isEmpty()) { %>
            <div class="empty-state"><div class="icon">📈</div><p>No sales recorded yet.</p></div>
            <% } else { %>
            <div class="chart-wrap"><canvas id="trendChart"></canvas></div>
            <% } %>

            <div class="insight-box">
                <span class="icon">💡</span>
                <span><%= weekendInsight %></span>
            </div>
        </div>
    </div>

    <!-- ───────────── FEATURE 4: INTELLIGENT ALERTS ───────────── -->
    <div class="section-card">
        <div class="section-head">
            <div class="section-title">
                🔔 Intelligent Alerts
                <small>Low stock, overstock, sudden sales drops &amp; expiry tracking</small>
            </div>
            <span class="badge-pill"><%= alerts.size() %> alerts</span>
        </div>

        <% if (alerts.isEmpty()) { %>
        <div class="empty-state"><div class="icon">✅</div><p>No alerts right now — everything looks healthy.</p></div>
        <% } else {
               for (Alert a : alerts) {
                   String icon = a.severity.equals("danger")  ? "⚠️"
                               : a.severity.equals("warning") ? "🟡" : "ℹ️";
        %>
        <div class="alert-row sev-<%= a.severity %>">
            <span class="alert-icon"><%= icon %></span>
            <span><span class="alert-type"><%= a.type %>:</span><%= a.message %></span>
        </div>
        <% } } %>
    </div>

    <% } // !dbError %>

</div><!-- /.main -->

<!-- ── Scripts at the very end so Chart.js is loaded before init code runs ── -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

<% if (!dbError) { %>
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.4/dist/chart.umd.min.js"></script>
<script>
document.addEventListener('DOMContentLoaded', function () {

    /* ── Movement / Fast-Slow-Dead bar chart ── */
    <% if (!movementList.isEmpty()) { %>
    new Chart(document.getElementById('movementChart').getContext('2d'), {
        type: 'bar',
        data: {
            labels: [<%= mNames %>],
            datasets: [{
                label: 'Units sold (30d)',
                data:  [<%= mUnits %>],
                backgroundColor: [<%= mColors %>],
                borderRadius: 4
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: { legend: { display: false } },
            scales: {
                x: {
                    ticks: { color: '#8B949E', font: { family: 'Inter', size: 10 }, maxRotation: 60, minRotation: 0 },
                    grid:  { display: false }
                },
                y: {
                    ticks: { color: '#8B949E', font: { family: 'Inter', size: 11 } },
                    grid:  { color: '#21262D' }
                }
            }
        }
    });
    <% } %>

    /* ── Daily sales trend line chart ── */
    <% if (!dailyTrend.isEmpty()) { %>
    new Chart(document.getElementById('trendChart').getContext('2d'), {
        type: 'line',
        data: {
            labels: [<%= tLabels %>],
            datasets: [{
                label: 'Sales',
                data:  [<%= tAmts %>],
                borderColor:     '#2F81F7',
                backgroundColor: 'rgba(47,129,247,0.12)',
                pointRadius: 2,
                borderWidth: 2,
                tension: 0.35,
                fill: true
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: { legend: { display: false } },
            scales: {
                x: {
                    ticks: { color: '#8B949E', font: { family: 'Inter', size: 10 }, maxRotation: 60 },
                    grid:  { display: false }
                },
                y: {
                    ticks: { color: '#8B949E', font: { family: 'Inter', size: 11 } },
                    grid:  { color: '#21262D' }
                }
            }
        }
    });
    <% } %>

}); // DOMContentLoaded
</script>
<% } %>

</body>
</html>