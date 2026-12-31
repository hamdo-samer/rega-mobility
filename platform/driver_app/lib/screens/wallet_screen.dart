import 'package:cloud_functions/cloud_functions.dart';
import 'package:driver_app/brand_colors.dart';
import 'package:driver_app/localization/app_localizations.dart';
import 'package:driver_app/services/invoice_pdf_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('wallet_title'))),
      body: StreamBuilder<DatabaseEvent>(
        stream: FirebaseDatabase.instance
            .ref('allDrivers/$uid/walletBalance')
            .onValue,
        builder: (context, snapshot) {
          final balance =
              double.tryParse(
                snapshot.data?.snapshot.value?.toString() ?? '0',
              ) ??
              0;
          final isDebt = balance < 0;

          return ListView(
            padding: const EdgeInsets.all(22),
            children: [
              Container(
                height: 190,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF050505),
                      Color(0xFF1D1A12),
                      SaberPalette.goldAccent,
                    ],
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x66000000),
                      blurRadius: 22,
                      offset: Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.tr('wallet_card_title').toUpperCase(),
                      style: const TextStyle(
                        color: SaberPalette.whiteText,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Center(
                      child: Text(
                        isDebt
                            ? context.tr(
                                'commission_debt_label',
                                args: {
                                  'amount':
                                      '\$${balance.abs().toStringAsFixed(2)}',
                                },
                              )
                            : context.tr(
                                'balance_label',
                                args: {
                                  'amount': '\$${balance.toStringAsFixed(2)}',
                                },
                              ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Text(
                      uid,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              _WalletAction(
                icon: Icons.add_card_rounded,
                title: context.tr('deposit_topup'),
                subtitle: isDebt
                    ? context.tr('deposit_debt_subtitle')
                    : context.tr('deposit_subtitle'),
                onTap: () => _showMoneySheet(context),
              ),
              const SizedBox(height: 18),
              Text(
                context.tr('wallet_transactions'),
                style: const TextStyle(
                  color: SaberPalette.whiteText,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              StreamBuilder<DatabaseEvent>(
                stream: FirebaseDatabase.instance
                    .ref('walletTransactions/drivers/$uid')
                    .orderByChild('createdAt')
                    .onValue,
                builder: (context, txSnapshot) {
                  final raw = txSnapshot.data?.snapshot.value;
                  final items = raw is Map
                      ? raw.entries.toList().reversed.toList()
                      : const [];
                  if (items.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          context.tr('no_wallet_transactions'),
                          style: TextStyle(
                            color: SaberPalette.whiteText.withValues(
                              alpha: 0.62,
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: [
                      for (final item in items)
                        _WalletTransactionTile(value: item.value),
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),
              Text(
                context.tr('trip_invoices'),
                style: const TextStyle(
                  color: SaberPalette.whiteText,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              StreamBuilder<DatabaseEvent>(
                stream: FirebaseDatabase.instance
                    .ref('rideRequests')
                    .orderByChild('driverID')
                    .equalTo(uid)
                    .onValue,
                builder: (context, rideSnapshot) {
                  final raw = rideSnapshot.data?.snapshot.value;
                  final items = raw is Map
                      ? raw.entries
                            .where(
                              (entry) =>
                                  entry.value is Map &&
                                  (entry.value as Map)['status'] == 'ended',
                            )
                            .toList()
                            .reversed
                            .toList()
                      : const [];
                  if (items.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      child: Text(
                        context.tr('no_trip_invoices'),
                        style: TextStyle(
                          color: SaberPalette.whiteText.withValues(alpha: 0.62),
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final item in items)
                        _TripInvoiceTile(
                          rideId: item.key.toString(),
                          value: item.value,
                        ),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showMoneySheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: SaberPalette.cardGrey,
      builder: (context) => const _MoneySheet(),
    );
  }
}

class _TripInvoiceTile extends StatelessWidget {
  const _TripInvoiceTile({required this.rideId, required this.value});

  final String rideId;
  final Object? value;

  @override
  Widget build(BuildContext context) {
    final map = value is Map ? value as Map : const {};
    final fare = double.tryParse(map['fareAmount']?.toString() ?? '0') ?? 0;
    final commission =
        double.tryParse(map['platformCommissionAmount']?.toString() ?? '') ??
        fare * 0.25;
    final pickup = map['pickUpAddress']?.toString() ?? context.tr('pickup');
    final dropoff =
        map['dropOffAddress']?.toString() ?? context.tr('destination');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: SaberPalette.cardGrey,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: SaberPalette.goldAccent.withValues(alpha: 0.2),
        ),
      ),
      child: ListTile(
        leading: const Icon(
          Icons.receipt_long_outlined,
          color: SaberPalette.goldAccent,
        ),
        title: Text(
          '\$${fare.toStringAsFixed(2)}',
          style: const TextStyle(color: SaberPalette.whiteText),
        ),
        subtitle: Text(
          '$pickup\n$dropoff',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: SaberPalette.whiteText.withValues(alpha: 0.62),
          ),
        ),
        trailing: IconButton(
          tooltip: context.tr('download_invoice'),
          onPressed: () => InvoicePdfService.downloadTripInvoice(
            rideId: rideId,
            pickup: pickup,
            dropoff: dropoff,
            riderName: map['userName']?.toString() ?? '',
            driverName: map['driverName']?.toString() ?? '',
            fareAmount: fare,
            commissionAmount: commission,
            commissionStatus:
                map['platformCommissionStatus']?.toString() ?? 'due',
          ),
          icon: const Icon(
            Icons.picture_as_pdf_outlined,
            color: SaberPalette.goldAccent,
          ),
        ),
      ),
    );
  }
}

class _MoneySheet extends StatefulWidget {
  const _MoneySheet();

  @override
  State<_MoneySheet> createState() => _MoneySheetState();
}

class _MoneySheetState extends State<_MoneySheet> {
  final _amountController = TextEditingController();
  final _methodController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _amountController.dispose();
    _methodController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = double.tryParse(_amountController.text) ?? 0;
    if (amount <= 0 || _submitting) {
      return;
    }
    setState(() => _submitting = true);
    try {
      final callable = FirebaseFunctions.instanceFor(
        region: 'europe-west1',
      ).httpsCallable('createDriverDeposit');
      await callable
          .call({'amount': amount, 'method': _methodController.text.trim()})
          .timeout(const Duration(seconds: 30));
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (error, stackTrace) {
      debugPrint('Wallet request failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.tr('api_error'))));
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 22,
        right: 22,
        top: 22,
        bottom: MediaQuery.of(context).viewInsets.bottom + 22,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.tr('deposit_topup'),
            style: const TextStyle(
              color: SaberPalette.goldAccent,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: SaberPalette.whiteText),
            decoration: InputDecoration(labelText: context.tr('amount')),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _methodController,
            style: const TextStyle(color: SaberPalette.whiteText),
            decoration: InputDecoration(
              labelText: context.tr('payment_method'),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _submitting ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: SaberPalette.goldAccent,
              foregroundColor: Colors.black,
              minimumSize: const Size.fromHeight(52),
            ),
            child: Text(
              _submitting
                  ? context.tr('submitting')
                  : context.tr('confirm_action'),
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletTransactionTile extends StatelessWidget {
  const _WalletTransactionTile({required this.value});

  final Object? value;

  @override
  Widget build(BuildContext context) {
    final map = value is Map ? value as Map : const {};
    final type = map['type']?.toString() ?? 'deposit';
    final direction = map['direction']?.toString() ?? 'credit';
    final amount = double.tryParse(map['amount']?.toString() ?? '0') ?? 0;
    final status = map['status']?.toString() ?? '';
    final isDebit = direction == 'debit';
    final statusLabel = switch (status) {
      'paid' => context.tr('commission_paid'),
      'debt' => context.tr('commission_debt'),
      'due' => context.tr('commission_due'),
      'posted' => context.tr('deposit_posted'),
      _ => status,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SaberPalette.cardGrey,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: SaberPalette.goldAccent.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isDebit ? Icons.percent_rounded : Icons.account_balance_wallet,
            color: SaberPalette.goldAccent,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type == 'platform_commission'
                      ? context.tr('platform_commission')
                      : context.tr('wallet_deposit'),
                  style: const TextStyle(
                    color: SaberPalette.whiteText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  statusLabel,
                  style: TextStyle(
                    color: SaberPalette.whiteText.withValues(alpha: 0.62),
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${isDebit ? '-' : '+'}\$${amount.toStringAsFixed(2)}',
            style: const TextStyle(
              color: SaberPalette.goldAccent,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletAction extends StatelessWidget {
  const _WalletAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: SaberPalette.cardGrey,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: SaberPalette.goldAccent.withValues(alpha: 0.25),
        ),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: SaberPalette.goldAccent),
        title: Text(
          title,
          style: const TextStyle(color: SaberPalette.whiteText),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: SaberPalette.whiteText.withValues(alpha: 0.62),
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: SaberPalette.goldAccent,
        ),
      ),
    );
  }
}
