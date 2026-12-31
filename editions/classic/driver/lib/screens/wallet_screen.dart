import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:rega_driver_app/l10n/app_localizations.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  double walletBalance = 0.0; // ✅ تغيير النوع لـ double لضمان دقة الحسابات
  final TextEditingController amountController = TextEditingController();
  bool isProcessing = false;
  @override
  void initState() {
    super.initState();
    _fetchWalletBalance();
  }

  void _fetchWalletBalance() {
    String uid = FirebaseAuth.instance.currentUser!.uid;
    FirebaseDatabase.instance
        .ref()
        .child("drivers")
        .child(uid)
        .child("wallet_balance")
        .onValue
        .listen((event) {
          if (event.snapshot.value != null && mounted) {
            setState(() {
              // ✅ التأكد من جلب القيمة كـ رقم وليس نص
              walletBalance =
                  double.tryParse(event.snapshot.value.toString()) ?? 0.0;
            });
          }
        });
  }

  // ✅ دالة الشحن المحدثة: تفتح خيارات الدفع
  void _openDepositOptions() {
    final locale = AppLocalizations.of(context)!;
    double? amount = double.tryParse(amountController.text.trim());

    if (amount == null || amount < 10) {
      _showSnackBar(locale.min_amount_error, Colors.orange);
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0D1F22),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              locale.select_method,
              style: const TextStyle(
                color: Color(0xFFC6A75E),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            _buildPaymentMethodTile(
              Icons.account_balance_wallet,
              locale.zain_cash,
              "local_wallet",
            ),
            _buildPaymentMethodTile(
              Icons.credit_card,
              locale.credit_card,
              "stripe",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodTile(IconData icon, String title, String method) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFC6A75E)),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      onTap: () {
        Navigator.pop(context);
        _executePayment(method);
      },
    );
  }

  // ✅ تنفيذ عملية الدفع (هنا يتم الربط مع API الدولة المعنية)
  void _executePayment(String method) async {
    if (isProcessing) return; // ✅ منع التكرار

    double? amount = double.tryParse(amountController.text.trim());
    if (amount == null) return;

    setState(() => isProcessing = true); // ✅ بدء التحميل

    _showSnackBar(
      AppLocalizations.of(
        context,
      )!.processing_payment(method == "stripe" ? "Stripe" : "ZainCash"),
      const Color(0xFFC6A75E),
    );

    await Future.delayed(const Duration(seconds: 2));

    String uid = FirebaseAuth.instance.currentUser!.uid;
    DatabaseReference depRef = FirebaseDatabase.instance
        .ref()
        .child("depositRequests")
        .push();

    await depRef.set({
      "driverId": uid,
      "amount": amount,
      "method": method,
      "status": "pending",
      "timestamp": ServerValue.timestamp,
    });

    setState(() => isProcessing = false); // ✅ انتهاء التحميل
    amountController.clear();
    _showSnackBar(
      AppLocalizations.of(context)!.deposit_pending_msg,
      Colors.green,
    );
  }

  // ✅ دالة السحب المحدثة: تعالج مشكلة الرصيد غير الكافي
  void _requestWithdrawal() async {
    final locale = AppLocalizations.of(context)!;
    double? amount = double.tryParse(amountController.text.trim());

    if (amount == null || amount < 10) {
      _showSnackBar(locale.min_amount_error, Colors.orange);
      return;
    }

    if (amount > walletBalance) {
      // ✅ المقارنة الآن بين double و double (صحيحة 100%)
      _showSnackBar(locale.insufficient_balance, Colors.red);
      return;
    }
    if (isProcessing) return;
    setState(() => isProcessing = true);

    String uid = FirebaseAuth.instance.currentUser!.uid;
    DatabaseReference reqRef = FirebaseDatabase.instance
        .ref()
        .child("withdrawalRequests")
        .push();

    await reqRef.set({
      "driverId": uid,
      "amount": amount,
      "status": "pending",
      "timestamp": ServerValue.timestamp,
    });
    setState(() => isProcessing = false);

    amountController.clear();
    _showSnackBar(locale.withdrawal_pending_msg, const Color(0xFFC6A75E));
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          locale.wallet,
          style: const TextStyle(color: Color(0xFFC6A75E)),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // بطاقة الرصيد بتصميم فخم
            _buildBalanceCard(locale),

            const SizedBox(height: 30),

            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: locale.withdraw_amount_hint,
                hintStyle: const TextStyle(color: Colors.white24),
                filled: true,
                fillColor: const Color(0xFF0D1F22),
                prefixIcon: const Icon(Icons.money, color: Color(0xFFC6A75E)),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Colors.white10),
                  borderRadius: BorderRadius.circular(15),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xFFC6A75E)),
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 25),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade800,
                      padding: const EdgeInsets.all(15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _openDepositOptions,
                    child: Text(
                      locale.deposit_money,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC6A75E),
                      padding: const EdgeInsets.all(15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _requestWithdrawal,
                    child: Text(
                      locale.request_withdrawal,
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard(AppLocalizations locale) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1F22),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFC6A75E).withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            locale.current_balance,
            style: const TextStyle(color: Colors.white54, fontSize: 16),
          ),
          const SizedBox(height: 10),
          Text(
            "\$${walletBalance.toStringAsFixed(2)}",
            style: const TextStyle(
              color: Color(0xFFC6A75E),
              fontSize: 40,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
