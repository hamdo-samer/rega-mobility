part of '../main.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminPageScaffold(
      title: 'Settings',
      subtitle:
          'Admin setup checklist and Firebase paths used by this console.',
      children: [
        SectionCard(
          title: 'Required Firebase access',
          child: SelectableText(adminT(context, 'settingsChecklist')),
        ),
        const SizedBox(height: 24),
        SectionCard(
          title: 'Firebase paths',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              PathChip('admins'),
              PathChip('allUsers'),
              PathChip('allDrivers'),
              PathChip('rideRequests'),
              PathChip('liveDrivers'),
              PathChip('driver_documents'),
              PathChip('admin_logs'),
              PathChip('wallet_ledger'),
              PathChip('payment_records'),
              PathChip('walletTransactions/drivers'),
              PathChip('payoutRequests'),
              PathChip('pendingDataUpdates/drivers'),
              PathChip('support_chats'),
            ],
          ),
        ),
      ],
    );
  }
}
