import 'package:flutter/material.dart';
import 'package:rega_driver_app/l10n/app_localizations.dart';
import 'receipt_pdf_service.dart';

class FareAmountDialog extends StatelessWidget {
  final double totalFare;
  final double commission;
  final double driverNet;

  const FareAmountDialog({
    super.key,
    required this.totalFare,
    required this.commission,
    required this.driverNet,
  });

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Color(0xFF0D1F22),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.receipt_long, color: Color(0xFFC6A75E), size: 60),
          const SizedBox(height: 15),
          Text(
            locale.fare_details,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(color: Colors.white12, height: 40),

          _buildRow(
            locale.trip_fare,
            "\$${totalFare.toStringAsFixed(2)}",
            Colors.white,
          ),
          const SizedBox(height: 10),
          _buildRow(
            locale.app_commission,
            "-\$${commission.toStringAsFixed(2)}",
            Colors.redAccent,
          ),
          const Divider(color: Colors.white12, height: 40),
          _buildRow(
            locale.driver_net,
            "\$${driverNet.toStringAsFixed(2)}",
            const Color(0xFFC6A75E),
            isBold: true,
          ),

          const SizedBox(height: 30),

          // --- صف الأزرار (تحميل PDF + إتمام) ---
          Row(
            children: [
              // زر تحميل/طباعة الفاتورة PDF
              Expanded(
                flex: 1,
                child: SizedBox(
                  height: 55,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFC6A75E)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    // داخل onPressed زر PDF في FareAmountDialog
                    onPressed: () {
                      bool isAr =
                          Localizations.localeOf(context).languageCode == 'ar';

                      ReceiptPdfService.generateAndPrintReceipt(
                        userName: "Rider",
                        totalFare: totalFare,
                        commission: commission,
                        driverNet: driverNet,
                        tripId: DateTime.now().millisecondsSinceEpoch
                            .toString(),
                        isArabic: isAr, // ✅ يمرر اللغة الحالية
                      );
                    },
                    child: const Icon(
                      Icons.picture_as_pdf,
                      color: Color(0xFFC6A75E),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // زر إنهاء العملية والعودة للرئيسية
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC6A75E),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      locale.finish_trip,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildRow(
    String label,
    String value,
    Color color, {
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 16),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
