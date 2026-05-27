import java.io.*;
import java.sql.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;

public class LoginServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html");

        String username = request.getParameter("username");
        String password = request.getParameter("password");

        try {

            Class.forName("com.mysql.cj.jdbc.Driver");

            Connection conn = DriverManager.getConnection(
                "jdbc:mysql://database-1.c3es86wmeqrs.ap-south-1.rds.amazonaws.com:3306/marketplace",
                "admin",
                "admin1234"
            );

            String sql = "SELECT status, user_id, password, role FROM user WHERE username=?";

            PreparedStatement stmt = conn.prepareStatement(sql);

            stmt.setString(1, username);

            ResultSet rs = stmt.executeQuery();

            if (rs.next()) {

                String dbPassword = rs.getString("password");
                String status = rs.getString("status");
                String role = rs.getString("role");
                int userId = rs.getInt("user_id");

                if (password.equals(dbPassword) &&
                    status.equalsIgnoreCase("active")) {

                    HttpSession session = request.getSession();

                    session.setAttribute("user_id", userId);
                    session.setAttribute("username", username);
                    session.setAttribute("role", role);

                    if (role.equalsIgnoreCase("client")) {

                        response.sendRedirect("client.jsp");

                    } else if (role.equalsIgnoreCase("developer")) {

                        response.sendRedirect("developer.jsp");

                    } else if (role.equalsIgnoreCase("admin")) {

                        response.sendRedirect("admin.jsp");

                    } else {

                        response.getWriter().println("Invalid role");

                    }

                } else {

                    response.getWriter().println("Invalid password or inactive user.");

                }

            } else {

                response.getWriter().println("User not found.");

            }

            rs.close();
            stmt.close();
            conn.close();

        } catch (Exception e) {

            e.printStackTrace();
            response.getWriter().println(e);

        }
    }
}
