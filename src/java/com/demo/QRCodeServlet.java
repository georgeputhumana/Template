package com.demo;

import com.google.zxing.BarcodeFormat;
import com.google.zxing.EncodeHintType;
import com.google.zxing.qrcode.decoder.ErrorCorrectionLevel;
import com.google.zxing.qrcode.QRCodeWriter;
import com.google.zxing.common.BitMatrix;
import com.google.zxing.client.j2se.MatrixToImageWriter;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.*;
import java.sql.*;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/QRCodeServlet")
public class QRCodeServlet extends HttpServlet {
    private static final int QR_SIZE = 400;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String bookingIdStr = request.getParameter("bookingId");
        if (bookingIdStr == null || bookingIdStr.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing bookingId");
            return;
        }

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        OutputStream os = null;

        try {
            conn = DBCon.getConnection();
            ps = conn.prepareStatement("SELECT * FROM table_bookings WHERE id = ?");
            ps.setInt(1, Integer.parseInt(bookingIdStr));
            rs = ps.executeQuery();

            if (!rs.next()) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Booking not found");
                return;
            }

            StringBuilder sb = new StringBuilder();
            sb.append("Booking ID: ").append(rs.getInt("id")).append("\n");
            sb.append("Name: ").append(nullToEmpty(rs.getString("name"))).append("\n");
            sb.append("Email: ").append(nullToEmpty(rs.getString("email"))).append("\n");
            sb.append("Phone: ").append(nullToEmpty(rs.getString("phone"))).append("\n");
            sb.append("Date: ").append(nullToEmpty(rs.getString("booking_date"))).append("\n");
            sb.append("Time: ").append(nullToEmpty(rs.getString("booking_time"))).append("\n");
            sb.append("Guests: ").append(rs.getInt("guests")).append("\n");
            sb.append("Status: ").append(nullToEmpty(rs.getString("status"))).append("\n");
            String msg = rs.getString("message");
            if (msg != null && !msg.trim().isEmpty()) sb.append("Message: ").append(msg.trim()).append("\n");
            String qrText = sb.toString();

            Map<EncodeHintType,Object> hints = new HashMap<EncodeHintType,Object>();
            hints.put(EncodeHintType.CHARACTER_SET, "UTF-8");
            hints.put(EncodeHintType.ERROR_CORRECTION, ErrorCorrectionLevel.M);
            hints.put(EncodeHintType.MARGIN, 1);

            QRCodeWriter qrWriter = new QRCodeWriter();
            BitMatrix bitMatrix = qrWriter.encode(qrText, BarcodeFormat.QR_CODE, QR_SIZE, QR_SIZE, hints);

            response.setContentType("image/png");
            response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
            response.setHeader("Pragma", "no-cache");
            response.setDateHeader("Expires", 0);

            os = response.getOutputStream();
            MatrixToImageWriter.writeToStream(bitMatrix, "PNG", os);
            os.flush();
        } catch (Exception e) {
            log("Error generating QR for bookingId=" + bookingIdStr, e);
            if (!response.isCommitted()) {
                response.reset();
                response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "QR generation error");
            }
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignore) {}
            try { if (ps != null) ps.close(); } catch (Exception ignore) {}
            try { if (conn != null) conn.close(); } catch (Exception ignore) {}
            try { if (os != null) os.flush(); } catch (Exception ignore) {}
        }
    }

    private static String nullToEmpty(String s) {
        return s == null ? "" : s;
    }
}
