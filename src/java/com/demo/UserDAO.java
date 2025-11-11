package com.demo;
import java.sql.Connection;
import java.sql.PreparedStatement;

public class UserDAO {

    // Method to insert a user into the 'users' table
    public static boolean insertUser(String email, String password, String name, String phone, String role) {
        String sql = "INSERT INTO users (email, password, name, phone, role) VALUES (?, ?, ?, ?, ?)";
        try (Connection con = DBCon.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, email);
            ps.setString(2, password);  // In production, hash this!
            ps.setString(3, name);
            ps.setString(4, phone);
            ps.setString(5, role);

            int rowsInserted = ps.executeUpdate();
            return rowsInserted > 0;  // returns true if insertion was successful

        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
}
