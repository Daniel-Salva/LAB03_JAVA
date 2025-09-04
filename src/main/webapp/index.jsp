<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.DriverManager" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.CallableStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Filtrado de Medicamentos</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 2em; background-color: #f4f4f9; }
        .container { max-width: 600px; margin: auto; padding: 20px; background: white; border-radius: 8px; box-shadow: 0 4px 8px rgba(0,0,0,0.1); }
        h1 { color: #333; text-align: center; }
        form { display: flex; flex-direction: column; gap: 15px; }
        label { font-weight: bold; color: #555; }
        select, input[type="text"] { padding: 10px; border: 1px solid #ccc; border-radius: 4px; font-size: 16px; }
        input[type="submit"] { background-color: #007BFF; color: white; padding: 12px; border: none; border-radius: 4px; cursor: pointer; font-size: 16px; transition: background-color 0.3s; }
        input[type="submit"]:hover { background-color: #0056b3; }
        .results { margin-top: 20px; border-top: 2px solid #eee; padding-top: 20px; }
        .results h2 { color: #007BFF; }
        ul { list-style-type: none; padding: 0; }
        li { background-color: #e9ecef; padding: 10px; border-radius: 4px; margin-bottom: 8px; }
    </style>
</head>
<body>

<div class="container">
    <h1>Búsqueda de Medicamentos</h1>
    <p>Utiliza el formulario de abajo para filtrar por especialidad o tipo de medicamento.</p>

    <form action="index.jsp" method="GET">
        <label for="filtro">Filtrar por:</label>
        <select id="filtro" name="filtro">
            <option value="especialidad">Especialidad</option>
            <option value="tipoMedicamento">Tipo de Medicamento</option>
        </select>

        <label for="valor">Valor de Búsqueda:</label>
        <input type="text" id="valor" name="valor" placeholder="Ej: Cardiología o Analgésico" required>

        <input type="submit" value="Buscar Medicamentos">
    </form>

    <div class="results">
        <h2>Resultados</h2>

        <%
            // Bloque de código Java
            List<String> medicamentos = new ArrayList<>();
            String tipoFiltro = request.getParameter("filtro");
            String valorFiltro = request.getParameter("valor");
            Class.forName("com.mysql.cj.jdbc.Driver");
            // Solo si el usuario ha enviado el formulario
            if (valorFiltro != null && !valorFiltro.trim().isEmpty()) {
                //Asegúrate de cambiar estos datos con los de tu base de datos
                String JDBC_URL = "jdbc:mysql://localhost:3307/farmacia?useSSL=false&serverTimezone=UTC&useUnicode=true&characterEncoding=UTF-8";
                String USER = "root";
                String PASSWORD = "28demarzo";

                try (Connection conn = DriverManager.getConnection(JDBC_URL, USER, PASSWORD)) {
                    if ("especialidad".equals(tipoFiltro)) {
                        // Usando CallableStatement (para el procedimiento almacenado)
                        String sql = "{CALL FiltrarPorEspecialidad(?)}";
                        try (CallableStatement cstmt = conn.prepareCall(sql)) {
                            cstmt.setString(1, valorFiltro);
                            try (ResultSet rs = cstmt.executeQuery()) {
                                while (rs.next()) {
                                    medicamentos.add(rs.getString("descripcionMed") + " (Especialidad: " + rs.getString("descripcionEsp") + ")");
                                }
                            }
                        }
                    } else if ("tipoMedicamento".equals(tipoFiltro)) {
                        // Usando PreparedStatement (para la consulta normal)
                        String sql = "SELECT m.descripcionMed, tm.descripcion FROM Medicamento m INNER JOIN TipoMedic tm ON m.CodTipoMed = tm.CodTipoMed WHERE tm.descripcion = ?";
                        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                            pstmt.setString(1, valorFiltro);
                            try (ResultSet rs = pstmt.executeQuery()) {
                                while (rs.next()) {
                                    medicamentos.add(rs.getString("descripcionMed") + " (Tipo: " + rs.getString("descripcion") + ")");
                                }
                            }
                        }
                    }
                } catch (SQLException e) {
                    e.printStackTrace();
                    medicamentos.add("Error de conexión a la base de datos: " + e.getMessage());
                }
            }
        %>

        <% if (!medicamentos.isEmpty()) { %>
        <ul>
            <% for (String med : medicamentos) { %>
            <li><%= med %></li>
            <% } %>
        </ul>
        <% } else if (request.getParameter("valor") != null && !request.getParameter("valor").trim().isEmpty()) { %>
        <p>No se encontraron resultados para "<strong><%= request.getParameter("valor") %></strong>".</p>
        <% } else { %>
        <p>Ingresa un valor y haz clic en "Buscar" para ver los resultados.</p>
        <% } %>

    </div>
</div>

</body>
</html>