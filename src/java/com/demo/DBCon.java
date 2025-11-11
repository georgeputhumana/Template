package com.demo;
import java.sql.*;

/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */

/**
 *
 * @author Admin
 */
public class DBCon {
    public static Connection getConnection() {
		Connection con = null;
		try {
			Class.forName("com.mysql.cj.jdbc.Driver");
		      con=DriverManager.getConnection("jdbc:mysql://localhost:3306/pizzawebsite","root","");
		      
		    
		      
		}catch(Exception e) {
			System.out.print(e);
		}
		return con;
	}

}


