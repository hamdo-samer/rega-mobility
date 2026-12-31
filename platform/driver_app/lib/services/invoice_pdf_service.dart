import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class InvoicePdfService {
  static const _companyName = 'REGA Technologies';
  static const _taxRegistrationNumber = String.fromEnvironment(
    'REGA_TAX_ID',
    defaultValue: 'TAX-ID-PENDING',
  );
  static const _localVatRate = 0.15;

  static Future<void> downloadTripInvoice({
    required String rideId,
    required String pickup,
    required String dropoff,
    required String riderName,
    required String driverName,
    required double fareAmount,
    required double commissionAmount,
    required String commissionStatus,
  }) async {
    final doc = pw.Document();
    final issuedAt = DateTime.now().toUtc();
    final issuedAtIso = issuedAt.toIso8601String();
    final invoiceNumber = _invoiceNumber(
      rideId: rideId,
      issuedAtIso: issuedAtIso,
      fareAmount: fareAmount,
      commissionAmount: commissionAmount,
    );
    final vatAmount = fareAmount * _localVatRate;
    final totalWithVat = fareAmount + vatAmount;

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(24),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'REGA TAX INVOICE',
                          style: pw.TextStyle(
                            fontSize: 26,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.amber800,
                          ),
                        ),
                        pw.SizedBox(height: 6),
                        pw.Text(
                          _companyName,
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                        pw.Text('Tax Registration No: $_taxRegistrationNumber'),
                      ],
                    ),
                    pw.Container(
                      width: 170,
                      padding: const pw.EdgeInsets.all(10),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: PdfColors.grey500),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          _smallMeta('Invoice No', invoiceNumber),
                          _smallMeta('Trip ID', rideId),
                          _smallMeta('Issued UTC', issuedAtIso),
                        ],
                      ),
                    ),
                  ],
                ),
                pw.Divider(height: 28),
                _row('Rider', riderName),
                _row('Driver', driverName),
                _row('Pickup', pickup),
                _row('Drop-off', dropoff),
                pw.SizedBox(height: 18),
                pw.Table(
                  border: pw.TableBorder.all(color: PdfColors.grey400),
                  children: [
                    _tableRow('Description', 'Amount'),
                    _tableRow(
                      'Trip fare subtotal',
                      '\$${fareAmount.toStringAsFixed(2)}',
                    ),
                    _tableRow(
                      'Local VAT/Tax 15%',
                      '\$${vatAmount.toStringAsFixed(2)}',
                    ),
                    _tableRow(
                      'Trip total including tax',
                      '\$${totalWithVat.toStringAsFixed(2)}',
                    ),
                    _tableRow(
                      'Platform commission 25%',
                      '\$${commissionAmount.toStringAsFixed(2)}',
                    ),
                    _tableRow('Commission status', commissionStatus),
                  ],
                ),
                pw.Spacer(),
                pw.Text(
                  'Payment is handled manually according to the admin-approved regional price. '
                  'Driver wallet balance is used only for REGA platform commission.',
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey700,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.sharePdf(
      bytes: await doc.save(),
      filename: 'rega_invoice_$rideId.pdf',
    );
  }

  static pw.Widget _row(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 110,
            child: pw.Text(
              label,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Expanded(child: pw.Text(value.isEmpty ? '-' : value)),
        ],
      ),
    );
  }

  static pw.Widget _smallMeta(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
          ),
          pw.Text(value, style: const pw.TextStyle(fontSize: 9)),
        ],
      ),
    );
  }

  static pw.TableRow _tableRow(String label, String value) {
    return pw.TableRow(
      children: [
        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(label)),
        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(value)),
      ],
    );
  }

  static String _invoiceNumber({
    required String rideId,
    required String issuedAtIso,
    required double fareAmount,
    required double commissionAmount,
  }) {
    final seed = [
      _companyName,
      _taxRegistrationNumber,
      rideId,
      issuedAtIso,
      fareAmount.toStringAsFixed(2),
      commissionAmount.toStringAsFixed(2),
    ].join('|');
    final digest = sha256.convert(utf8.encode(seed)).toString();
    final sequence = issuedAtIso
        .replaceAll(RegExp(r'[^0-9]'), '')
        .substring(0, 14);
    return 'REGA-$sequence-${digest.substring(0, 16).toUpperCase()}';
  }
}
