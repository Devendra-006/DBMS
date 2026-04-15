package com.sms;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.util.Properties;

public final class Db {
  private static final Properties props = new Properties();

  static {
    try (InputStream in = Db.class.getClassLoader().getResourceAsStream("db.properties")) {
      if (in == null) {
        throw new IllegalStateException("Missing db.properties on classpath");
      }
      props.load(in);
      // Explicitly load MySQL JDBC driver for Tomcat deployments.
      Class.forName("com.mysql.cj.jdbc.Driver");
    } catch (Exception e) {
      throw new RuntimeException("Failed to load db.properties", e);
    }
  }

  private Db() {}

  public static Connection getConnection() throws Exception {
    String url = props.getProperty("db.url");
    String user = props.getProperty("db.user");
    String pass = props.getProperty("db.password");
    return DriverManager.getConnection(url, user, pass);
  }
}

