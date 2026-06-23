<%@page import="java.sql.*"%>
<%@page import="model.DBConnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html>
<head>
    <title>Suppliers</title>

    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/bootstrap.min.css">
</head>

<body>

<div class="container mt-4">
    <%
String editId = request.getParameter("editId");

String eName = "";
String ePhone = "";
String eEmail = "";
String eAddress = "";

if (editId != null) {

    try {
        Connection con = DBConnection.getConnection();
        PreparedStatement ps = con.prepareStatement("SELECT * FROM supplier WHERE id=?");
        ps.setInt(1, Integer.parseInt(editId));

        ResultSet rs = ps.executeQuery();

        if (rs.next()) {
            eName = rs.getString("name");
            ePhone = rs.getString("phone");
            eEmail = rs.getString("email");
            eAddress = rs.getString("address");
        }

    } catch (Exception e) {
        out.println("Edit load error: " + e.getMessage());
    }
}
%>

<h2>Supplier Management</h2>

<!-- ADD FORM -->
<form action="SupplierServlet" method="post">

    <input type="hidden" name="action" value="<%= (editId != null) ? "update" : "add" %>">
    <input type="hidden" name="id" value="<%= editId != null ? editId : "" %>">

    <input class="form-control mt-2"
           name="name"
           value="<%= eName %>"
           placeholder="Supplier Name"
           required>

    <input class="form-control mt-2"
           name="phone"
           value="<%= ePhone %>"
           placeholder="Phone"
           required>

    <input class="form-control mt-2"
           name="email"
           value="<%= eEmail %>"
           placeholder="Email"
           required>

    <input class="form-control mt-2"
           name="address"
           value="<%= eAddress %>"
           placeholder="Address"
           required>

    <button class="btn btn-primary mt-3">
        <%= (editId != null) ? "Update Supplier" : "Add Supplier" %>
    </button>

</form>

<!-- TABLE -->
<h3 class="mt-5">Supplier List</h3>

<table class="table table-dark table-hover mt-3">
    <thead>
        <tr>
            <th>ID</th>
            <th>Name</th>
            <th>Phone</th>
            <th>Email</th>
            <th>Address</th>
            <th>Action</th>
        </tr>
    </thead>

    <tbody>

<%
try {
    Connection con = DBConnection.getConnection();
    Statement st = con.createStatement();
    ResultSet rs = st.executeQuery("SELECT * FROM supplier");

    while (rs.next()) {
%>

        <tr>
            <td><%= rs.getInt("id") %></td>
            <td><%= rs.getString("name") %></td>
            <td><%= rs.getString("phone") %></td>
            <td><%= rs.getString("email") %></td>
            <td><%= rs.getString("address") %></td>

            <td>
                <a class="btn btn-danger btn-sm"
                   href="SupplierServlet?action=delete&id=<%= rs.getInt("id") %>">
                   Delete
                </a>
                   <a class="btn btn-warning btn-sm"
   href="suppliers.jsp?editId=<%= rs.getInt("id") %>">
   Edit
</a>
            </td>
        </tr>

<%
    }
} catch (Exception e) {
    out.println(e.getMessage());
}
%>

    </tbody>
</table>

</div>

<script src="${pageContext.request.contextPath}/js/bootstrap.bundle.min.js"></script>

</body>
</html>