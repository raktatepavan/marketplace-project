import java.io.*;
import java.sql.*;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.MultipartConfig;

@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2,
    maxFileSize = 1024 * 1024 * 100,
    maxRequestSize = 1024 * 1024 * 100
)

public class UploadServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html");

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("user_id") == null) {

            response.getWriter().println(
                "<script>" +
                "alert('Please login first');" +
                "window.location.href='login.jsp';" +
                "</script>"
            );

            return;
        }

        int userId = (Integer) session.getAttribute("user_id");

        String title = request.getParameter("title");
        String description = request.getParameter("description");
        String technology = request.getParameter("technology");
        String tags = request.getParameter("tags");
        String categegory = request.getParameter("categegory");
        String price = request.getParameter("price");
        String giturl = request.getParameter("giturl");

        Part filePart = request.getPart("file");
        String fileName = filePart.getSubmittedFileName();

        // CREATE UPLOADS FOLDER

        String uploadPath = "/opt/tomcat/webapps/marketplace/uploads";

        File uploadDir = new File(uploadPath);

        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }

        // LIMIT FILE NAME SIZE

        if (fileName.length() > 250) {
            fileName = fileName.substring(fileName.length() - 250);
        }

        // SAVE FILE

        filePart.write(uploadPath + File.separator + fileName);

        Connection conn = null;
        PreparedStatement stmt = null;

        try {

            Class.forName("com.mysql.cj.jdbc.Driver");

            conn = DriverManager.getConnection(
    "jdbc:mysql://database-1.c3es86wmeqrs.ap-south-1.rds.amazonaws.com:3306/marketplace",
    "admin",
    "admin1234"
);

            System.out.println("DATABASE CONNECTED SUCCESSFULLY");
            System.out.println("DATABASE NAME: " + conn.getCatalog());

            // INSERT QUERY

            String sql =
                "INSERT INTO upload_project " +
                "(title, description, technology, tags, categegory, price, file, giturl, user_id) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";

            stmt = conn.prepareStatement(sql);

            stmt.setString(1, title);
            stmt.setString(2, description);
            stmt.setString(3, technology);
            stmt.setString(4, tags);
            stmt.setString(5, categegory);
            stmt.setString(6, price);
            stmt.setString(7, fileName);
            stmt.setString(8, giturl);
            stmt.setInt(9, userId);

            int result = stmt.executeUpdate();

            if (result > 0) {

                response.getWriter().println(
                    "<script>" +
                    "alert('Project uploaded successfully!');" +
                    "window.location.href='developer.jsp';" +
		    "</script>"
               );

            } else {

                response.getWriter().println(
                    "<script>" +
                    "alert('Project upload failed!');" +
                    "window.history.back();" +
                    "</script>"
                );
            }

        } catch (Exception e) {

            e.printStackTrace();

            response.getWriter().println(
                "<h2>ERROR:</h2><pre>" + e + "</pre>"
            );

        } finally {

            try {

                if (stmt != null)
                    stmt.close();

                if (conn != null)
                    conn.close();

            } catch (Exception ex) {

                ex.printStackTrace();
            }
        }
    }
}
