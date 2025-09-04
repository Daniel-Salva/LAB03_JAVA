<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Listado de Cursos</title>
</head>
<body>

<h2>Listado de Cursos</h2>
<table border="1">
    <tr>
        <th>Código</th>
        <th>Nombre</th>
        <th>Crédito</th>
    </tr>

    <%
        // Configuración de conexión
        String url = "jdbc:mysql://localhost:3306/escuela?useUnicode=true&characterEncoding=UTF-8";
        String username = "root";
        String password = "";

        String query = "SELECT chrCurCodigo, vcnCurNombre, intCurCreditos FROM curso";

        try {
            // Cargar el driver JDBC
            Class.forName("com.mysql.cj.jdbc.Driver");

            // Conectar a la base de datos
            try (Connection con = DriverManager.getConnection(url, username, password);
                 Statement stmt = con.createStatement();
                 ResultSet rs = stmt.executeQuery(query)) { // Ejecutar consulta con Statement

                // Mostrar resultados
                while (rs.next()) {
                    String id = rs.getString("chrCurCodigo");
                    String name = rs.getString("vcnCurNombre");
                    int credito = rs.getInt("intCurCreditos");

                    out.println("<tr>");
                    out.println("<td>" + id + "</td>");
                    out.println("<td>" + name + "</td>");
                    out.println("<td>" + credito + "</td>");
                    out.println("</tr>");
                }
            }
        } catch (ClassNotFoundException e) {
            out.println("<p style='color:red;'>Error: No se encontró el driver JDBC.</p>");
        } catch (SQLException e) {
            out.println("<p style='color:red;'>Error de conexión a la base de datos: " + e.getMessage() + "</p>");
        }
    %>
</table>

</body>
</html>