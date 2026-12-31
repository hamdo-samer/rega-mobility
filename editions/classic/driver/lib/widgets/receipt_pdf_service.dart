import 'dart:typed_data'; 
import 'package:flutter/services.dart'; 
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ReceiptPdfService {
  static Future<void> generateAndPrintReceipt({
    required String userName,
    required double totalFare,
    required double commission,
    required double driverNet,
    required String tripId,
    required bool isArabic, // تمرير حالة اللغة
  }) async {
    final pdf = pw.Document();

    // 1. تحميل الخط العربي (تأكد من وضع الملف الحقيقي في assets)
    final fontData = await rootBundle.load("assets/fonts/Cairo-VariableFont_slnt,wght.ttf");
    final ttf = pw.Font.ttf(fontData);

    // 2. جلب صورة الشعار (تأكد من وجود المسار في pubspec.yaml)
    final ByteData logoData = await rootBundle.load('assets/images/logo.png');
    final Uint8List logoBytes = logoData.buffer.asUint8List();
    final pw.MemoryImage logoImage = pw.MemoryImage(logoBytes);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        theme: pw.ThemeData.withFont(base: ttf), // تفعيل الخط للغات الثلاث
        build: (pw.Context context) {
          return pw.Directionality(
            // تحديد الاتجاه بناءً على اللغة
            textDirection: isArabic ? pw.TextDirection.rtl : pw.TextDirection.ltr,
            child: pw.Container(
              padding: const pw.EdgeInsets.all(10),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  // عرض الشعار
                  pw.Image(logoImage, width: 50, height: 50),
                  pw.SizedBox(height: 5),
                  pw.Text(
                    isArabic ? "تطبيق ريجا" : "REGA APP",
                    style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Divider(thickness: 0.5),
                  
                  _buildPdfRow(isArabic ? "رقم الرحلة:" : "Trip ID:", tripId.substring(0, 8)),
                  _buildPdfRow(isArabic ? "الراكب:" : "Rider:", userName),
                  
                  pw.Divider(thickness: 0.5),
                  
                  _buildPdfRow(isArabic ? "الإجمالي:" : "Total Fare:", "\$${totalFare.toStringAsFixed(2)}", isBold: true),
                  _buildPdfRow(isArabic ? "العمولة:" : "Commission:", "-\$${commission.toStringAsFixed(2)}"),
                  
                  pw.Divider(thickness: 0.5),
                  
                  _buildPdfRow(isArabic ? "صافي الربح:" : "Net Profit:", "\$${driverNet.toStringAsFixed(2)}", isBold: true),
                  
                  pw.SizedBox(height: 15),
                  pw.Text(
                    isArabic ? "شكراً لاستخدامك ريجا" : "Thank you for using REGA",
                    style: pw.TextStyle(fontSize: 7, fontStyle: pw.FontStyle.italic),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static pw.Widget _buildPdfRow(String label, String value, {bool isBold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 8)),
          pw.Text(value, style: pw.TextStyle(fontSize: 9, fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal)),
        ],
      ),
    );
  }
}