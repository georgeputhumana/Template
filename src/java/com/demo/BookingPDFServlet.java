package com.demo;

import com.itextpdf.text.*;
import com.itextpdf.text.pdf.*;
import com.google.zxing.BarcodeFormat;
import com.google.zxing.EncodeHintType;
import com.google.zxing.WriterException;
import com.google.zxing.common.BitMatrix;
import com.google.zxing.qrcode.decoder.ErrorCorrectionLevel;
import com.google.zxing.qrcode.QRCodeWriter;
import com.google.zxing.client.j2se.MatrixToImageWriter;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.*;
import java.sql.*;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/BookingPDFServlet")
public class BookingPDFServlet extends HttpServlet {

    // Generate QR at this size, then scale down visually in PDF for crispness
    private static final int QR_GENERATION_SIZE = 600;
    // Visual display size inside PDF (small)
    private static final float QR_DISPLAY_SIZE = 110f;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String bookingId = request.getParameter("bookingId");
        if (bookingId == null || bookingId.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing bookingId");
            return;
        }

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBCon.getConnection();
            if (conn == null) {
                response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "DB connection failed");
                return;
            }

            ps = conn.prepareStatement("SELECT * FROM table_bookings WHERE id = ?");
            ps.setInt(1, Integer.parseInt(bookingId));
            rs = ps.executeQuery();

            if (!rs.next()) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Booking not found");
                return;
            }

            // Build the full human-readable booking text for QR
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
            if (msg != null && msg.trim().length() > 0) {
                sb.append("Message: ").append(msg.trim()).append("\n");
            }
            String qrText = sb.toString();

            // Generate QR code bytes (high resolution) using ZXing
            byte[] qrPng;
            try {
                Map<EncodeHintType, Object> hints = new HashMap<EncodeHintType, Object>();
                hints.put(EncodeHintType.CHARACTER_SET, "UTF-8");
                hints.put(EncodeHintType.ERROR_CORRECTION, ErrorCorrectionLevel.Q); // robust
                hints.put(EncodeHintType.MARGIN, 1);

                QRCodeWriter qrWriter = new QRCodeWriter();
                BitMatrix bitMatrix = qrWriter.encode(qrText, BarcodeFormat.QR_CODE, QR_GENERATION_SIZE, QR_GENERATION_SIZE, hints);

                ByteArrayOutputStream baos = new ByteArrayOutputStream();
                MatrixToImageWriter.writeToStream(bitMatrix, "PNG", baos);
                qrPng = baos.toByteArray();
            } catch (WriterException we) {
                // fail early if QR generation failed
                log("QR generation failed for bookingId=" + bookingId, we);
                response.reset();
                response.setContentType("text/plain");
                response.getWriter().println("Error generating QR code: " + we.getMessage());
                return;
            }

            // Prepare PDF response
            response.setContentType("application/pdf");
            String filename = "Booking_" + bookingId + ".pdf";
            response.setHeader("Content-Disposition", "attachment; filename=\"" + filename + "\"");

            // Build PDF inside try/catch for DocumentException
            try {
                Document document = new Document(PageSize.A4, 40, 40, 40, 40);
                PdfWriter.getInstance(document, response.getOutputStream());
                document.open();

                // Title banner
                Font titleFont = new Font(Font.FontFamily.HELVETICA, 18, Font.BOLD, BaseColor.WHITE);
                Paragraph title = new Paragraph("Restaurant Booking Ticket", titleFont);
                title.setAlignment(Element.ALIGN_CENTER);
                PdfPTable titleTbl = new PdfPTable(1);
                titleTbl.setWidthPercentage(100);
                PdfPCell tcell = new PdfPCell(title);
                tcell.setBorder(Rectangle.NO_BORDER);
                tcell.setBackgroundColor(new BaseColor(34, 139, 34)); // dark green
                tcell.setPadding(10);
                titleTbl.addCell(tcell);
                document.add(titleTbl);
                document.add(Chunk.NEWLINE);

                // Main layout table: left = details, right = small QR
                PdfPTable main = new PdfPTable(new float[]{3f, 1f});
                main.setWidthPercentage(100);
                main.setSpacingBefore(6f);
                main.setSpacingAfter(6f);

                // ---- Left cell: styled details table (bigger, padded) ----
                PdfPTable details = new PdfPTable(2);
                details.setWidthPercentage(100);
                details.setWidths(new float[]{1f, 2f});

                Font keyFont = new Font(Font.FontFamily.HELVETICA, 12, Font.BOLD, BaseColor.WHITE);
                Font valueFont = new Font(Font.FontFamily.HELVETICA, 12, Font.NORMAL, BaseColor.BLACK);

                addStyledRow(details, "Booking ID", String.valueOf(rs.getInt("id")), keyFont, valueFont);
                addStyledRow(details, "Name", rs.getString("name"), keyFont, valueFont);
                addStyledRow(details, "Email", rs.getString("email"), keyFont, valueFont);
                addStyledRow(details, "Phone", rs.getString("phone"), keyFont, valueFont);
                addStyledRow(details, "Date", rs.getString("booking_date"), keyFont, valueFont);
                addStyledRow(details, "Time", rs.getString("booking_time"), keyFont, valueFont);
                addStyledRow(details, "Guests", String.valueOf(rs.getInt("guests")), keyFont, valueFont);
                addStyledRow(details, "Status", rs.getString("status"), keyFont, valueFont);
                addStyledRow(details, "Message", rs.getString("message"), keyFont, valueFont);

                PdfPCell leftCell = new PdfPCell(details);
                leftCell.setBorder(Rectangle.NO_BORDER);
                leftCell.setPadding(4f);
                main.addCell(leftCell);

                // ---- Right cell: small centered QR image ----
                Image qrImage = Image.getInstance(qrPng);
                // scale down to desired display size while keeping DPI quality
                qrImage.scaleToFit(QR_DISPLAY_SIZE, QR_DISPLAY_SIZE);
                PdfPCell qrCell = new PdfPCell();
                qrCell.setBorder(Rectangle.NO_BORDER);
                qrCell.setHorizontalAlignment(Element.ALIGN_CENTER);
                qrCell.setVerticalAlignment(Element.ALIGN_MIDDLE);
                qrCell.addElement(qrImage);
                // small caption under QR
                Font small = new Font(Font.FontFamily.HELVETICA, 9, Font.NORMAL, BaseColor.DARK_GRAY);
                Paragraph p = new Paragraph("Scan for booking details", small);
                p.setAlignment(Element.ALIGN_CENTER);
                qrCell.addElement(p);
                main.addCell(qrCell);

                document.add(main);

                document.add(Chunk.NEWLINE);
                Paragraph note = new Paragraph("Please bring this ticket or show the QR code at the restaurant.", new Font(Font.FontFamily.HELVETICA, 10, Font.ITALIC, BaseColor.DARK_GRAY));
                note.setAlignment(Element.ALIGN_CENTER);
                document.add(note);

                document.close();

            } catch (DocumentException de) {
                log("DocumentException while generating PDF for bookingId=" + bookingId, de);
                // If PDF generation fails, ensure we don't leave a partially committed response
                if (!response.isCommitted()) {
                    response.reset();
                    response.setContentType("text/plain");
                    response.getWriter().println("Error generating PDF: " + de.getMessage());
                }
            }

        } catch (SQLException sqle) {
            log("SQL error when generating PDF", sqle);
            response.reset();
            response.setContentType("text/plain");
            response.getWriter().println("Database error: " + sqle.getMessage());
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }
    }

    private static void addStyledRow(PdfPTable table, String key, String value, Font keyFont, Font valueFont) {
        PdfPCell k = new PdfPCell(new Phrase(key, keyFont));
        k.setBackgroundColor(new BaseColor(34, 139, 34)); // dark green header color
        k.setPadding(8f);
        k.setHorizontalAlignment(Element.ALIGN_CENTER);
        k.setVerticalAlignment(Element.ALIGN_MIDDLE);
        k.setBorderColor(BaseColor.WHITE);
        table.addCell(k);

        PdfPCell v = new PdfPCell(new Phrase(value == null ? "" : value, valueFont));
        v.setPadding(8f);
        v.setHorizontalAlignment(Element.ALIGN_LEFT);
        v.setVerticalAlignment(Element.ALIGN_MIDDLE);
        v.setBorderColor(BaseColor.LIGHT_GRAY);
        table.addCell(v);
    }

    private static String nullToEmpty(String s) {
        return s == null ? "" : s;
    }
}
