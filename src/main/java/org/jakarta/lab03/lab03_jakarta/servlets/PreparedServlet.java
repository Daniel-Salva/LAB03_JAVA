package org.jakarta.lab03.lab03_jakarta.servlets;

import org.jakarta.lab03.lab03_jakarta.dao.Conexion;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;

@WebServlet("/prepared")
public class PreparedServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String tipo = req.getParameter("tipo");
        resp.setContentType("text/html;charset=UTF-8");

        try (PrintWriter out = resp.getWriter()) {
            out.println("<html><head><title>Resultado - PreparedStatement</title></head><body>");
            out.println("<h2>Resultados (PreparedStatement) — Tipo: " + tipo + "</h2>");

            String sql = "SELECT m.CodMedicamento, m.descripcionMed, t.descripcion " +
                    "FROM Medicamento m " +
                    "INNER JOIN TipoMedic t ON m.CodTipoMed = t.CodTipoMed " +
                    "WHERE t.descripcion = ?";

            try (Connection con = Conexion.getConnection();
                 PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setString(1, tipo);
                try (ResultSet rs = ps.executeQuery()) {
                    out.println("<table border='1' cellpadding='6'><tr><th>ID</th><th>Descripción</th><th>Tipo</th></tr>");
                    while (rs.next()) {
                        out.printf("<tr><td>%d</td><td>%s</td><td>%s</td></tr>",
                                rs.getInt("CodMedicamento"),
                                rs.getString("descripcionMed"),
                                rs.getString("descripcion"));
                    }
                    out.println("</table>");
                }
            } catch (SQLException e) {
                out.println("<p style='color:red'>Error BD: " + e.getMessage() + "</p>");
            }

            out.println("<p><a href=\"index.html\">Volver</a></p>");
            out.println("</body></html>");
        }
    }
}

