import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  double userBalance = 0.0;
  List<Map<String, dynamic>> transactionsList = [];

  @override
  void initState() {
    super.initState();
    _loadWalletData();
  }

  void _loadWalletData() {
    // بناء اتصال مباشر مع عقدة (المحفظة) الخاصة بالمستخدم الحي
    String uid = FirebaseAuth.instance.currentUser!.uid;
    DatabaseReference userRef = FirebaseDatabase.instance
        .ref()
        .child("users")
        .child(uid);

    // متابعة الرصيد الكلي وإعادة بناء الشاشة فور تغييره
    userRef.child("wallet_balance").onValue.listen((event) {
      if (event.snapshot.value != null) {
        setState(() {
          userBalance = double.parse(event.snapshot.value.toString());
        });
      }
    });

    // سحب وترتيب وتحديث سجل العمليات المالية من الأحدث للأقدم
    userRef.child("transactions").orderByChild("timestamp").onValue.listen((
      event,
    ) {
      if (event.snapshot.value != null) {
        List<Map<String, dynamic>> tempTransactions = [];
        Map data = event.snapshot.value as Map;
        data.forEach((key, value) {
          tempTransactions.add(Map<String, dynamic>.from(value));
        });
        tempTransactions.sort(
          (a, b) => b['timestamp'].compareTo(a['timestamp']),
        );
        setState(() {
          transactionsList = tempTransactions;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // إزالة الـ ?? لأن locale مضمون بناءً على تعريفك في الـ ARB
    final locale = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1F22),
      appBar: AppBar(
        title: Text(locale.wallet), // تم حذف ?? "المحفظة"
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildBalanceCard(locale),
          _buildTopUpButton(locale),
          const SizedBox(height: 30),
          Expanded(child: _buildTransactionsList(locale)),
        ],
      ),
    );
  }

  Widget _buildBalanceCard(AppLocalizations locale) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFC6A75E), Color(0xFF967B3F)],
        ),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        children: [
          Text(
            locale.currentBalance,
            style: const TextStyle(color: Colors.black54, fontSize: 16),
          ),
          const SizedBox(height: 10),
          Text(
            "\$ ${userBalance.toStringAsFixed(2)}",
            style: const TextStyle(
              color: Colors.black,
              fontSize: 42,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // 1. تحديث زر التعبئة لاستدعاء نافذة الخيارات
  Widget _buildTopUpButton(AppLocalizations locale) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: ElevatedButton.icon(
        onPressed: _showTopUpOptions, // استدعاء النافذة
        icon: const Icon(Icons.add_circle_outline),
        label: Text(locale.topUpWallet),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFC6A75E),
          foregroundColor: Colors.black,
          minimumSize: const Size(double.infinity, 55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    );
  }

  void _showTopUpOptions() {
    final locale = AppLocalizations.of(context)!;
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
            _buildMethodTile(
              Icons.account_balance_wallet,
              locale.zain_cash,
              "ZainCash",
            ),
            _buildMethodTile(Icons.credit_card, locale.credit_card, "Stripe"),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodTile(IconData icon, String title, String method) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFC6A75E)),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        color: Colors.white24,
        size: 14,
      ),
      onTap: () {
        Navigator.pop(context);
        _processPayment(method);
      },
    );
  }

  // 3. منطق الاتصال الوهمي باللغات الثلاث
  void _processPayment(String methodName) async {
    final locale = AppLocalizations.of(context)!;

    // إظهار رسالة "جاري الاتصال بـ..."
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(locale.processing_payment(methodName)),
        backgroundColor: const Color(0xFFC6A75E),
        duration: const Duration(seconds: 2),
      ),
    );

    // محاكاة الاتصال
    await Future.delayed(const Duration(seconds: 2));

    // هنا مستقبلاً تضع كود الربط الفعلي
    print("Connecting to $methodName API...");
  }

  // يبني واجهة السجل الخاص بالعمليات القديمة (دفع رحلات، شحن رصيد)
  Widget _buildTransactionsList(AppLocalizations locale) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFF152A2D),
        borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(25),
            child: Text(
              locale.recentTransactions,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: transactionsList.length,
              itemBuilder: (context, index) {
                final tx = transactionsList[index];
                bool isCredit = tx['type'] == 'add';
                return ListTile(
                  leading: Icon(
                    isCredit ? Icons.arrow_downward : Icons.local_taxi,
                    color: isCredit ? Colors.green : Colors.redAccent,
                  ),
                  title: Text(
                    isCredit ? locale.topUpWallet : "Trip Payment",
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    DateFormat('dd MMM yyyy').format(
                      DateTime.fromMillisecondsSinceEpoch(tx['timestamp']),
                    ),
                    style: const TextStyle(color: Colors.white38),
                  ),
                  trailing: Text(
                    "${isCredit ? '+' : '-'} \$${tx['amount']}",
                    style: TextStyle(
                      color: isCredit ? Colors.green : Colors.redAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
