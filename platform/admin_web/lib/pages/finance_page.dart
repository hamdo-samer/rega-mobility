part of '../main.dart';

class FinancePage extends StatelessWidget {
  const FinancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DataBundleBuilder(
      paths: const [
        'walletTransactions/drivers',
        'payoutRequests',
        'allDrivers',
        'platform_commissions',
        'admin_finance',
      ],
      builder: (context, data) {
        final deposits = flattenUserBuckets(
          asMap(data['walletTransactions/drivers']),
        ).where((item) => valueText(item.value, 'type') == 'deposit').toList();
        final payouts = flattenRootItems(asMap(data['payoutRequests']));
        final drivers = asMap(data['allDrivers']);
        final commissions = flattenRootItems(
          asMap(data['platform_commissions']),
        );
        final adminFinance = asMap(data['admin_finance']);
        return AdminPageScaffold(
          title: 'Finance',
          subtitle:
              'Driver deposits, platform commissions, and driver earnings.',
          children: [
            ResponsiveGrid(
              children: [
                MetricCard(
                  label: 'Deposit Requests',
                  value: deposits.length.toString(),
                  icon: Icons.savings_outlined,
                ),
                MetricCard(
                  label: 'Platform Commissions',
                  value: currency(
                    toDouble(adminFinance['platformCommissionBalance']),
                  ),
                  icon: Icons.percent_outlined,
                ),
                MetricCard(
                  label: 'Driver Earnings',
                  value: currency(
                    drivers.values.fold<double>(
                      0,
                      (sum, driver) =>
                          sum +
                          (driver is Map ? toDouble(driver['earnings']) : 0),
                    ),
                  ),
                  icon: Icons.payments_outlined,
                ),
              ],
            ),
            const SizedBox(height: 24),
            SectionCard(
              title: 'Platform Commissions',
              child: FinanceTable(
                items: commissions,
                rootPath: 'platform_commissions',
              ),
            ),
            const SizedBox(height: 24),
            SectionCard(
              title: 'Wallet Deposit Requests',
              child: FinanceTable(
                items: deposits,
                rootPath: 'walletTransactions/drivers',
              ),
            ),
            if (payouts.isNotEmpty) ...[
              const SizedBox(height: 24),
              SectionCard(
                title: 'Legacy Payout Requests',
                child: FinanceTable(items: payouts, rootPath: 'payoutRequests'),
              ),
            ],
          ],
        );
      },
    );
  }
}

class FinanceTable extends StatelessWidget {
  const FinanceTable({super.key, required this.items, required this.rootPath});

  final List<BucketItem> items;
  final String rootPath;

  @override
  Widget build(BuildContext context) {
    return DataTableBox(
      columns: const ['User', 'Request', 'Amount', 'Status', 'Actions'],
      rows: [
        for (final item in items)
          [
            SelectableText(item.ownerId),
            SelectableText(item.itemId),
            Text(currency(toDouble(mapValue(item.value, 'amount')))),
            StatusChip(valueText(item.value, 'status')),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (rootPath != 'platform_commissions') ...[
                  IconButton(
                    tooltip: adminT(context, 'Approve'),
                    onPressed: () => rootPath == 'payoutRequests'
                        ? callFunction('approveDriverPayout', {
                            'requestId': item.itemId,
                          })
                        : setValue(
                            '$rootPath/${item.ownerId}/${item.itemId}/status',
                            'approved',
                          ),
                    icon: const Icon(Icons.check_circle_outline),
                  ),
                  IconButton(
                    tooltip: adminT(context, 'Reject'),
                    onPressed: () => rootPath == 'payoutRequests'
                        ? setValue(
                            'payoutRequests/${item.itemId}/status',
                            'rejected',
                          )
                        : setValue(
                            '$rootPath/${item.ownerId}/${item.itemId}/status',
                            'rejected',
                          ),
                    icon: const Icon(Icons.cancel_outlined),
                  ),
                ],
                IconButton(
                  tooltip: adminT(context, 'Details'),
                  onPressed: () =>
                      detailsDialog(context, item.itemId, item.value),
                  icon: const Icon(Icons.visibility_outlined),
                ),
              ],
            ),
          ],
      ],
    );
  }
}
