<%@page import="java.sql.*"%>
<%@page import="model.DBConnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Products — StockFlow</title>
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

        /* ── LAYOUT GRID ── */
        .layout {
            display: grid;
            grid-template-columns: 320px 1fr;
            gap: 24px;
            align-items: start;
        }

        /* ── FORM PANEL ── */
        .panel {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 14px;
            padding: 24px;
        }

        .panel-title {
            font-size: 13px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: .08em;
            color: var(--muted);
            margin-bottom: 20px;
        }

        .form-group { margin-bottom: 14px; }

        .form-label {
            display: block;
            font-size: 12px;
            font-weight: 500;
            color: var(--muted);
            margin-bottom: 6px;
            text-transform: uppercase;
            letter-spacing: .06em;
        }

        .form-input {
            width: 100%;
            background: var(--surface-2);
            border: 1px solid var(--border);
            border-radius: var(--radius);
            padding: 10px 14px;
            color: var(--text);
            font-family: inherit;
            font-size: 14px;
            transition: border-color .2s, box-shadow .2s;
            outline: none;
        }

        .form-input:focus {
            border-color: var(--accent);
            box-shadow: 0 0 0 3px var(--accent-glow);
        }

        .form-input::placeholder { color: var(--muted); }

        .btn-primary-custom {
            width: 100%;
            padding: 11px;
            background: var(--accent);
            border: none;
            border-radius: var(--radius);
            color: #fff;
            font-family: inherit;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            margin-top: 6px;
            transition: opacity .2s, transform .1s;
        }

        .btn-primary-custom:hover  { opacity: .88; }
        .btn-primary-custom:active { transform: scale(.98); }

        /* editing mode indicator */
        .edit-badge {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            background: rgba(210,153,34,.12);
            color: var(--warning);
            border: 1px solid rgba(210,153,34,.3);
            border-radius: 6px;
            font-size: 12px;
            font-weight: 600;
            padding: 4px 10px;
            margin-bottom: 16px;
        }

        /* ── TABLE CARD ── */
        .table-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 14px;
            overflow: hidden;
        }

        .table-header {
            padding: 18px 22px;
            border-bottom: 1px solid var(--border);
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .table-title {
            font-size: 15px;
            font-weight: 600;
        }

        .badge-count {
            background: var(--accent-glow);
            color: var(--accent);
            border-radius: 20px;
            padding: 3px 10px;
            font-size: 12px;
            font-weight: 600;
        }

        table { width: 100%; border-collapse: collapse; }

        thead th {
            padding: 11px 18px;
            text-align: left;
            font-size: 11px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: .08em;
            color: var(--muted);
            background: var(--surface-2);
            border-bottom: 1px solid var(--border);
        }

        tbody tr {
            border-bottom: 1px solid var(--border);
            transition: background .15s;
            animation: rowIn .3s ease both;
        }

        tbody tr:last-child { border-bottom: none; }
        tbody tr:hover { background: var(--surface-2); }

        @keyframes rowIn {
            from { opacity: 0; transform: translateY(6px); }
            to   { opacity: 1; transform: translateY(0); }
        }

        /* stagger each row */
        tbody tr:nth-child(1)  { animation-delay: .03s; }
        tbody tr:nth-child(2)  { animation-delay: .06s; }
        tbody tr:nth-child(3)  { animation-delay: .09s; }
        tbody tr:nth-child(4)  { animation-delay: .12s; }
        tbody tr:nth-child(5)  { animation-delay: .15s; }
        tbody tr:nth-child(n+6){ animation-delay: .18s; }

        td {
            padding: 13px 18px;
            font-size: 14px;
            vertical-align: middle;
        }

        td.id-cell {
            font-family: 'Courier New', monospace;
            font-size: 12px;
            color: var(--muted);
        }

        td.name-cell { font-weight: 500; }

        td.qty-cell  { font-weight: 600; font-variant-numeric: tabular-nums; }

        .qty-low  { color: var(--danger); }
        .qty-mid  { color: var(--warning); }
        .qty-ok   { color: var(--success); }

        .stock-dot {
            display: inline-block;
            width: 7px; height: 7px;
            border-radius: 50%;
            margin-right: 6px;
        }

        td.price-cell {
            font-family: 'Courier New', monospace;
            font-size: 13px;
            color: var(--text);
        }

        /* row left-border accent via box-shadow trick */
        .row-low  { box-shadow: inset 3px 0 0 var(--danger); }
        .row-mid  { box-shadow: inset 3px 0 0 var(--warning); }

        /* action buttons */
        .action-btn {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            padding: 5px 12px;
            border-radius: 7px;
            font-size: 12px;
            font-weight: 600;
            text-decoration: none;
            border: 1px solid transparent;
            transition: all .18s;
        }

        .btn-edit {
            background: rgba(210,153,34,.12);
            color: var(--warning);
            border-color: rgba(210,153,34,.25);
        }
        .btn-edit:hover {
            background: rgba(210,153,34,.22);
            color: var(--warning);
        }

        .btn-delete {
            background: rgba(248,81,73,.10);
            color: var(--danger);
            border-color: rgba(248,81,73,.22);
        }
        .btn-delete:hover {
            background: rgba(248,81,73,.20);
            color: var(--danger);
        }

        /* ── TOAST ── */
        .toast-container { z-index: 9999; }

        .toast.success-toast {
            background: var(--surface);
            border: 1px solid var(--success);
            border-left: 4px solid var(--success);
            border-radius: 10px;
            color: var(--text);
            box-shadow: 0 8px 24px rgba(0,0,0,.4);
        }

        /* ── EMPTY STATE ── */
        .empty-state {
            padding: 60px 20px;
            text-align: center;
            color: var(--muted);
        }

        .empty-state .icon { font-size: 38px; margin-bottom: 12px; }
        .empty-state p { font-size: 14px; }
    </style>
</head>
<body>

<%
Connection con = DBConnection.getConnection();
String msg    = request.getParameter("msg");
String editId = request.getParameter("editId");

String eName = "", eQty = "", ePrice = "", eCat = "";
if (editId != null) {
    try {
        PreparedStatement ps = con.prepareStatement("SELECT * FROM product WHERE id=?");
        ps.setInt(1, Integer.parseInt(editId));
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            eName  = rs.getString("name");
            eQty   = String.valueOf(rs.getInt("qty"));
            ePrice = String.valueOf(rs.getDouble("price"));
        }
    } catch (Exception e) { out.println(e.getMessage()); }
}

/* count for badge */
int total = 0;
try {
    ResultSet rc = con.prepareStatement("SELECT COUNT(*) FROM product").executeQuery();
    if (rc.next()) total = rc.getInt(1);
} catch (Exception ignored) {}
%>

<!-- SIDEBAR -->
<nav class="sidebar">
    <div class="sidebar-brand">Stock<span>Flow</span></div>
    <a href="dashboard.jsp" class="nav-item"><span class="icon">🏠</span> Dashboard</a>
    <a href="products.jsp"  class="nav-item active"><span class="icon">📦</span> Products</a>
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
            Products
            <small>Manage your product catalogue</small>
        </div>
    </div>

    <!-- Toast -->
    <% if ("added".equals(msg)) { %>
    <div class="toast-container position-fixed top-0 end-0 p-3">
        <div id="toastSuccess" class="toast success-toast">
            <div class="d-flex align-items-center gap-2 px-3 py-2">
                <span>✅</span>
                <div class="toast-body p-0 flex-grow-1">Product saved successfully!</div>
                <button class="btn-close btn-close-white" data-bs-dismiss="toast"></button>
            </div>
        </div>
    </div>
    <script>
        window.onload = () => new bootstrap.Toast(document.getElementById('toastSuccess')).show();
    </script>
    <% } %>

    <!-- Layout: form + table -->
    <div class="layout">

        <!-- FORM PANEL -->
        <div class="panel">
            <p class="panel-title">
                <%= (editId != null) ? "✏️ Edit Product" : "＋ New Product" %>
            </p>

            <% if (editId != null) { %>
            <div class="edit-badge">⚠️ Editing ID #<%= editId %></div>
            <% } %>

            <form action="ProductServlet" method="post">
                <input type="hidden" name="action" value="<%= (editId != null) ? "update" : "add" %>">
                <input type="hidden" name="id" value="<%= editId != null ? editId : "" %>">

                <div class="form-group">
                    <label class="form-label">Product Name</label>
                    <input class="form-input" name="name" value="<%= eName %>"
                           placeholder="e.g. Wireless Keyboard" required>
                </div>

                <div class="form-group">
                    <label class="form-label">Quantity</label>
                    <input class="form-input" name="qty" type="number"
                           value="<%= eQty %>" placeholder="0" min="0" required>
                </div>

                <div class="form-group">
                    <label class="form-label">Unit Price (Rs.)</label>
                    <input class="form-input" name="price" type="number"
                           step="0.01" value="<%= ePrice %>" placeholder="0.00" min="0" required>
                </div>

                <button class="btn-primary-custom" type="submit">
                    <%= (editId != null) ? "Update Product" : "Add Product" %>
                </button>

                <% if (editId != null) { %>
                <a href="products.jsp" style="display:block;text-align:center;margin-top:10px;
                   font-size:13px;color:var(--muted);text-decoration:none;">Cancel</a>
                <% } %>
            </form>
        </div>

        <!-- TABLE CARD -->
        <div class="table-card">
            <div class="table-header">
                <span class="table-title">All Products</span>
                <span class="badge-count"><%= total %> items</span>
            </div>

            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Product</th>
                        <th>Stock</th>
                        <th>Price</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
<%
try {
    Statement st = con.createStatement();
    ResultSet rs = st.executeQuery("SELECT * FROM product ORDER BY id DESC");
    int rowCount = 0;
    while (rs.next()) {
        rowCount++;
        int    id    = rs.getInt("id");
        String name  = rs.getString("name");
        int    qty   = rs.getInt("qty");
        double price = rs.getDouble("price");

        String rowClass  = qty < 5   ? "row-low"  : qty < 15 ? "row-mid" : "";
        String qtyClass  = qty < 5   ? "qty-low"  : qty < 15 ? "qty-mid" : "qty-ok";
        String dotColor  = qty < 5   ? "#F85149"  : qty < 15 ? "#D29922" : "#3FB950";
%>
                    <tr class="<%= rowClass %>">
                        <td class="id-cell">#<%= String.format("%04d", id) %></td>
                        <td class="name-cell"><%= name %></td>
                        <td class="qty-cell <%= qtyClass %>">
                            <span class="stock-dot" style="background:<%= dotColor %>"></span>
                            <%= qty %>
                        </td>
                        <td class="price-cell">Rs. <%= String.format("%,.2f", price) %></td>
                        <td>
                            <a class="action-btn btn-edit"
                               href="products.jsp?editId=<%= id %>">✏️ Edit</a>
                            <a class="action-btn btn-delete"
                               href="ProductServlet?action=delete&id=<%= id %>"
                               onclick="return confirm('Delete <%= name %>?')">🗑 Delete</a>
                        </td>
                    </tr>
<%
    }
    if (rowCount == 0) { %>
                    <tr>
                        <td colspan="5">
                            <div class="empty-state">
                                <div class="icon">📦</div>
                                <p>No products yet. Add your first product using the form.</p>
                            </div>
                        </td>
                    </tr>
<%  }
} catch (Exception e) { out.println(e.getMessage()); }
%>
                </tbody>
            </table>
        </div>
    </div>
</div>

<script src="${pageContext.request.contextPath}/js/bootstrap.bundle.min.js"></script>
</body>
</html>
