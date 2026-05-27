import java.io.*;
import java.sql.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;

public class RegisterServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html");

        String fullname = request.getParameter("fullname");
        String username = request.getParameter("username");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String phone = request.getParameter("phone_no");
        String address = request.getParameter("address");
        String role = request.getParameter("role");

        try {

            Class.forName("com.mysql.cj.jdbc.Driver");

            Connection conn = DriverManager.getConnection(
                "jdbc:mysql://database-1.c3es86wmeqrs.ap-south-1.rds.amazonaws.com:3306/marketplace",
                "admin",
                "admin1234"
            );

            String sql =
                "INSERT INTO user " +
                "(fullname, username, email, password, phone_no, address, role, status) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

            PreparedStatement stmt = conn.prepareStatement(sql);

            stmt.setString(1, fullname);
            stmt.setString(2, username);
            stmt.setString(3, email);
            stmt.setString(4, password);
            stmt.setString(5, phone);
            stmt.setString(6, address);
            stmt.setString(7, role);
            stmt.setString(8, "active");

            stmt.executeUpdate();

            response.getWriter().println(
    "<script>" +
    "alert('Registration Successful');" +
    "window.location.href='login.html';" +
    "</script>"
);

            stmt.close();
            conn.close();

        } catch (Exception e) {

            e.printStackTrace();
            response.getWriter().println(e);

        }
    }
}
