package org.jakarta.lab03.lab03_jakarta.servlets;

import org.jakarta.lab03.lab03_jakarta.dao.Conexion;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;

@WebServlet("/statement")
public class StatementServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String especialidad = req.getParameter("especialidad");
        resp.setContentType("text/html;charset=UTF-8");
        try (PrintWriter out = resp.getWriter()) {

            out.println("<html><head><title>Resultado - Statement</title></head><body>");
            out.println("<h2>Resultados (Statement) — Especialidad: " + especialidad + "</h2>");

            String sql = "SELECT m.CodMedicamento, m.descripcionMed, e.descripcionEsp " +
                    "FROM Medicamento m " +
                    "INNER JOIN Especialidad e ON m.CodEspec = e.CodEspec " +
                    "WHERE e.descripcionEsp = '" + (especialidad != null ? especialidad.replace("'", "''") : "") + "'";

            // Nota: concatenación a propósito para mostrar Statement (vulnerable a inyección)
            try (Connection con = Conexion.getConnection();
                 Statement st = con.createStatement();
                 ResultSet rs = st.executeQuery(sql)) {

                out.println("<table border='1' cellpadding='6'><tr><th>ID</th><th>Descripción</th><th>Especialidad</th></tr>");
                while (rs.next()) {
                    out.printf("<tr><td>%d</td><td>%s</td><td>%s</td></tr>",
                            rs.getInt("CodMedicamento"),
                            rs.getString("descripcionMed"),
                            rs.getString("descripcionEsp"));
                }
                out.println("</table>");
            } catch (SQLException e) {
                out.println("<p style='color:red'>Error BD: " + e.getMessage() + "</p>");
            }

            out.println("<p><a href=\"index.html\">Volver</a></p>");
            out.println("</body></html>");
        }
    }
}

