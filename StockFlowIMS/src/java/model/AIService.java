package model;

import java.sql.*;
import java.util.*;

/**
 * AIService — rule-based / statistical "AI" logic for StockFlow.
 *
 * This is intentionally NOT a black-box ML model. Every number here comes
 * from simple, explainable arithmetic over your existing `product` and
 * `sales` tables (averages, ratios, week-over-week comparisons). That is
 * the right approach for this kind of system: the suggestions can be
 * justified line-by-line, and there's no model file, training step, or
 * extra dependency to manage.
 *
 * Place this file in the same package/folder as DBConnection.java.
 */
public class AIService {

    /* ───────────────────────── shared helpers ───────────────────────── */

    /**
     * Your product table has been referenced as both `stock` (dashboard.jsp,
     * sales.jsp) and `qty` (products.jsp) in different pages. Rather than
     * hard-code one and risk breaking on the other schema, we ask the JDBC
     * driver which column actually exists and use that everywhere below.
     */
    private static String detectStockColumn(Connection con) throws SQLException {
        DatabaseMetaData meta = con.getMetaData();
        // `qty` is checked first: it's the column your Products page actually
        // reads and writes to, so it holds the real, current stock numbers.
        // A separate `stock` column also exists in the table but isn't kept
        // up to date (it sits at 0), so it's only used as a last-resort fallback.
        try (ResultSet rs = meta.getColumns(null, null, "product", "qty")) {
            if (rs.next()) return "qty";
        }
        try (ResultSet rs = meta.getColumns(null, null, "product", "stock")) {
            if (rs.next()) return "stock";
        }
        return "qty"; // sensible default if metadata lookup fails
    }

    /* ───────────────────────── simple data holders ───────────────────────── */

    public static class RestockItem {
        public int id;
        public String name;
        public int currentStock;
        public double avgDailySales;     // units/day, last 30 days
        public Double daysUntilStockout; // null = not enough sales history
        public int recommendedQty;       // suggested restock quantity
    }

    public static class MovementItem {
        public String name;
        public int unitsSold; // last 30 days
        public String tier;   // "Fast-Moving" | "Slow-Moving" | "Dead Stock"
    }

    public static class TrendPoint {
        public String label;
        public double total;
    }

    public static class Alert {
        public String type;     // "Low Stock" | "Overstock" | "Sales Drop" | "Expiry Tracking"
        public String severity; // "danger" | "warning" | "info"
        public String message;
    }

    /* ───────────────────────── Feature 1: Smart Restock Prediction ───────────────────────── */

    public static List<RestockItem> getRestockPredictions(Connection con) throws SQLException {
        String stockCol = detectStockColumn(con);
        List<RestockItem> list = new ArrayList<>();

        String sql =
            "SELECT p.id, p.name, p." + stockCol + " AS stock, " +
            "       COALESCE(SUM(CASE WHEN s.sale_date >= NOW() - INTERVAL 30 DAY THEN s.qty ELSE 0 END), 0) AS units30 " +
            "FROM product p " +
            "LEFT JOIN sales s ON s.product_id = p.id " +
            "GROUP BY p.id, p.name, p." + stockCol;

        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                RestockItem item = new RestockItem();
                item.id = rs.getInt("id");
                item.name = rs.getString("name");
                item.currentStock = rs.getInt("stock");

                int units30 = rs.getInt("units30");
                item.avgDailySales = units30 / 30.0;

                if (item.avgDailySales > 0) {
                    item.daysUntilStockout = item.currentStock / item.avgDailySales;
                    // Suggest enough stock to cover ~2 weeks of demand
                    item.recommendedQty = (int) Math.ceil(item.avgDailySales * 14);
                } else {
                    item.daysUntilStockout = null;
                    item.recommendedQty = 0;
                }
                list.add(item);
            }
        }

        // Most urgent (soonest stockout) first; items with no sales history go last
        list.sort((a, b) -> {
            if (a.daysUntilStockout == null && b.daysUntilStockout == null) return 0;
            if (a.daysUntilStockout == null) return 1;
            if (b.daysUntilStockout == null) return -1;
            return Double.compare(a.daysUntilStockout, b.daysUntilStockout);
        });

        return list;
    }

    /* ───────────────────────── Feature 2: Fast / Slow / Dead Stock ───────────────────────── */

    public static List<MovementItem> getMovementAnalysis(Connection con) throws SQLException {
        String sql =
            "SELECT p.id, p.name, " +
            "       COALESCE(SUM(CASE WHEN s.sale_date >= NOW() - INTERVAL 30 DAY THEN s.qty ELSE 0 END), 0) AS units30 " +
            "FROM product p LEFT JOIN sales s ON s.product_id = p.id " +
            "GROUP BY p.id, p.name";

        List<MovementItem> list = new ArrayList<>();
        List<Integer> unitsList = new ArrayList<>();

        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                MovementItem m = new MovementItem();
                m.name = rs.getString("name");
                m.unitsSold = rs.getInt("units30");
                list.add(m);
                unitsList.add(m.unitsSold);
            }
        }

        // Average units sold across products that sold at least one unit —
        // used as the cutoff between "fast" and "slow". Anything with zero
        // sales in the window is dead stock.
        double sum = 0;
        int nonZero = 0;
        for (int u : unitsList) {
            if (u > 0) { sum += u; nonZero++; }
        }
        double avg = nonZero > 0 ? sum / nonZero : 0;

        for (MovementItem m : list) {
            if (m.unitsSold == 0) m.tier = "Dead Stock";
            else if (m.unitsSold >= avg) m.tier = "Fast-Moving";
            else m.tier = "Slow-Moving";
        }

        list.sort((a, b) -> Integer.compare(b.unitsSold, a.unitsSold));
        return list;
    }

    /* ───────────────────────── Feature 3: Sales Trend Analysis ───────────────────────── */

    public static Map<String, List<TrendPoint>> getSalesTrends(Connection con) throws SQLException {
        Map<String, List<TrendPoint>> result = new LinkedHashMap<>();

        result.put("daily", queryTrend(con,
            "SELECT DATE(sale_date) AS label, SUM(total) AS amt FROM sales " +
            "WHERE sale_date >= NOW() - INTERVAL 30 DAY " +
            "GROUP BY DATE(sale_date) ORDER BY DATE(sale_date)"));

        result.put("weekly", queryTrend(con,
            "SELECT DATE_FORMAT(sale_date, '%x-W%v') AS label, SUM(total) AS amt FROM sales " +
            "WHERE sale_date >= NOW() - INTERVAL 12 WEEK " +
            "GROUP BY label ORDER BY MIN(sale_date)"));

        result.put("monthly", queryTrend(con,
            "SELECT DATE_FORMAT(sale_date, '%Y-%m') AS label, SUM(total) AS amt FROM sales " +
            "WHERE sale_date >= NOW() - INTERVAL 12 MONTH " +
            "GROUP BY label ORDER BY label"));

        return result;
    }

    private static List<TrendPoint> queryTrend(Connection con, String sql) throws SQLException {
        List<TrendPoint> pts = new ArrayList<>();
        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                TrendPoint p = new TrendPoint();
                p.label = rs.getString("label");
                p.total = rs.getDouble("amt");
                pts.add(p);
            }
        }
        return pts;
    }

    /** Simple rule-based insight: are weekends or weekdays busier? */
    public static String getWeekendInsight(Connection con) throws SQLException {
        String sql =
            "SELECT DAYOFWEEK(sale_date) AS dow, SUM(total) AS amt, COUNT(DISTINCT DATE(sale_date)) AS days " +
            "FROM sales WHERE sale_date >= NOW() - INTERVAL 60 DAY " +
            "GROUP BY DAYOFWEEK(sale_date)";

        double weekendTotal = 0, weekdayTotal = 0;
        int weekendDays = 0, weekdayDays = 0;

        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                int dow = rs.getInt("dow"); // MySQL: 1=Sunday ... 7=Saturday
                double amt = rs.getDouble("amt");
                int days = rs.getInt("days");
                if (dow == 1 || dow == 7) {
                    weekendTotal += amt;
                    weekendDays += days;
                } else {
                    weekdayTotal += amt;
                    weekdayDays += days;
                }
            }
        }

        if (weekendDays == 0 || weekdayDays == 0) {
            return "Not enough sales history yet to compare weekday vs weekend trends.";
        }

        double weekendAvg = weekendTotal / weekendDays;
        double weekdayAvg = weekdayTotal / weekdayDays;

        if (weekendAvg > weekdayAvg * 1.1) {
            double pct = ((weekendAvg - weekdayAvg) / weekdayAvg) * 100;
            return String.format("Sales increase during weekends — averaging %.0f%% higher than weekdays.", pct);
        } else if (weekdayAvg > weekendAvg * 1.1) {
            double pct = ((weekdayAvg - weekendAvg) / weekendAvg) * 100;
            return String.format("Sales are stronger on weekdays — averaging %.0f%% higher than weekends.", pct);
        } else {
            return "Sales are fairly steady across weekdays and weekends, with no strong pattern yet.";
        }
    }

    /* ───────────────────────── Feature 4: Intelligent Alerts ───────────────────────── */

    public static List<Alert> getAlerts(Connection con) throws SQLException {
        List<Alert> alerts = new ArrayList<>();
        String stockCol = detectStockColumn(con);

        // Low stock — same threshold as your existing dashboard query
        String lowSql = "SELECT name, " + stockCol + " AS stock FROM product WHERE " + stockCol + " < 5";
        try (PreparedStatement ps = con.prepareStatement(lowSql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Alert a = new Alert();
                a.type = "Low Stock";
                a.severity = "danger";
                a.message = rs.getString("name") + " has only " + rs.getInt("stock") + " units left.";
                alerts.add(a);
            }
        }

        // Overstock + sudden sales drop, both need recent sales velocity per product
        String sql =
            "SELECT p.id, p.name, p." + stockCol + " AS stock, " +
            "  COALESCE(SUM(CASE WHEN s.sale_date >= NOW() - INTERVAL 30 DAY THEN s.qty ELSE 0 END),0) AS units30, " +
            "  COALESCE(SUM(CASE WHEN s.sale_date >= NOW() - INTERVAL 7 DAY THEN s.qty ELSE 0 END),0) AS unitsThisWeek, " +
            "  COALESCE(SUM(CASE WHEN s.sale_date >= NOW() - INTERVAL 14 DAY AND s.sale_date < NOW() - INTERVAL 7 DAY THEN s.qty ELSE 0 END),0) AS unitsLastWeek " +
            "FROM product p LEFT JOIN sales s ON s.product_id = p.id " +
            "GROUP BY p.id, p.name, p." + stockCol;

        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                String name = rs.getString("name");
                int stock = rs.getInt("stock");
                int units30 = rs.getInt("units30");
                int thisWeek = rs.getInt("unitsThisWeek");
                int lastWeek = rs.getInt("unitsLastWeek");
                double avgDaily = units30 / 30.0;

                // Overstock: more than ~60 days of stock at the current sales pace
                if (avgDaily > 0 && (stock / avgDaily) > 60) {
                    Alert a = new Alert();
                    a.type = "Overstock";
                    a.severity = "warning";
                    a.message = name + " has roughly " + (int) Math.round(stock / avgDaily)
                        + " days of stock at the current sales pace — consider slowing reorders.";
                    alerts.add(a);
                }

                // Sudden sales drop: this week is less than half of last week
                // (only flag if last week had a meaningful amount of sales)
                if (lastWeek >= 4 && thisWeek < lastWeek * 0.5) {
                    Alert a = new Alert();
                    a.type = "Sales Drop";
                    a.severity = "danger";
                    a.message = name + "'s sales dropped sharply this week ("
                        + thisWeek + " units vs " + lastWeek + " last week).";
                    alerts.add(a);
                }
            }
        }

        // Expiring products: no expiry_date column exists yet on `product`.
        // Left as a visible note rather than silently skipped, so it's
        // clear in the viva why this part isn't fully implemented and how
        // to extend it later (add an expiry_date column, then alert when
        // expiry_date <= NOW() + INTERVAL 7 DAY).
        Alert note = new Alert();
        note.type = "Expiry Tracking";
        note.severity = "info";
        note.message = "Expiry-date tracking isn't set up yet — add an expiry_date column to product to enable expiring-stock alerts.";
        alerts.add(note);

        return alerts;
    }
}
