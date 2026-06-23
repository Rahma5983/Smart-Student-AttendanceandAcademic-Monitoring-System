package com.student.util;

import java.sql.Connection;

public class TestConnection {
    public static void main(String[] args) {
        // Try to get a connection
        Connection testConn = DBConnection.getConnection();
        
        if(testConn != null) {
            System.out.println("Perfect! Everything is configured correctly.");
        } else {
            System.out.println("Uh oh, connection is null. Look at the error logs above.");
        }
    }
}