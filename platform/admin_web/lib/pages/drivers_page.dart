part of '../main.dart';

class DriversPage extends StatelessWidget {
  const DriversPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DataBundleBuilder(
      paths: const ['allDrivers', 'pendingDataUpdates/drivers'],
      builder: (context, data) {
        final drivers = asMap(data['allDrivers']);
        final pendingUpdates = asMap(data['pendingDataUpdates/drivers']);
        return AdminPageScaffold(
          title: 'Drivers',
          subtitle: 'Manage driver accounts, ride status, and earnings.',
          actions: [
            FilledButton.icon(
              onPressed: () => exportDialog(context, 'Drivers', drivers),
              icon: const Icon(Icons.download),
              label: Text(adminT(context, 'Export JSON')),
            ),
          ],
          children: [
            SectionCard(
              title: adminT(
                context,
                'countDrivers',
                args: {'count': drivers.length.toString()},
              ),
              child: DataTableBox(
                columns: const [
                  'Name',
                  'Phone',
                  'Car',
                  'Account',
                  'Ride Status',
                  'Earnings',
                  'Actions',
                ],
                rows: [
                  for (final entry in drivers.entries)
                    [
                      textCell(entry.value, 'name'),
                      textCell(entry.value, 'phone'),
                      Text(
                        [
                          valueText(entry.value, 'carType'),
                          valueText(entry.value, 'carModel'),
                          valueText(entry.value, 'carNumber'),
                        ].where((v) => v.isNotEmpty).join(' / '),
                      ),
                      StatusChip(valueText(entry.value, 'status')),
                      StatusChip(valueText(entry.value, 'newRideStatus')),
                      Text(
                        currency(toDouble(mapValue(entry.value, 'earnings'))),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: adminT(context, 'View driver'),
                            onPressed: () => detailsDialog(
                              context,
                              adminT(
                                context,
                                'driverDialogTitle',
                                args: {'id': entry.key.toString()},
                              ),
                              entry.value,
                            ),
                            icon: const Icon(Icons.visibility_outlined),
                          ),
                          IconButton(
                            tooltip: adminT(context, 'Approve driver'),
                            onPressed: () => setValue(
                              'allDrivers/${entry.key}/status',
                              'approved',
                            ),
                            icon: const Icon(Icons.verified_outlined),
                          ),
                          IconButton(
                            tooltip: adminT(context, 'Reject driver'),
                            onPressed: () => setValue(
                              'allDrivers/${entry.key}/status',
                              'rejected',
                            ),
                            icon: const Icon(Icons.block_outlined),
                          ),
                          IconButton(
                            tooltip: adminT(context, 'Set waiting'),
                            onPressed: () => setValue(
                              'allDrivers/${entry.key}/newRideStatus',
                              'waiting',
                            ),
                            icon: const Icon(Icons.play_circle_outline),
                          ),
                          IconButton(
                            tooltip: adminT(context, 'Set offline'),
                            onPressed: () => setValue(
                              'allDrivers/${entry.key}/newRideStatus',
                              null,
                            ),
                            icon: const Icon(Icons.power_settings_new),
                          ),
                          IconButton(
                            tooltip: adminT(context, 'Edit earnings'),
                            onPressed: () => editNumberDialog(
                              context,
                              title: 'Edit earnings',
                              path: 'allDrivers/${entry.key}/earnings',
                              initialValue: toDouble(
                                mapValue(entry.value, 'earnings'),
                              ),
                            ),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                        ],
                      ),
                    ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            SectionCard(
              title: adminT(
                context,
                'countPendingProfileUpdates',
                args: {'count': pendingUpdates.length.toString()},
              ),
              child: DataTableBox(
                columns: const [
                  'Driver',
                  'Status',
                  'Requested Data',
                  'Actions',
                ],
                rows: [
                  for (final entry in pendingUpdates.entries)
                    [
                      SelectableText(entry.key.toString()),
                      StatusChip(valueText(entry.value, 'status')),
                      SelectableText(
                        formatValue(mapValue(entry.value, 'updates')),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: adminT(context, 'Approve profile update'),
                            onPressed: () => callFunction(
                              'approveDriverProfileUpdate',
                              {'driverId': entry.key.toString()},
                            ),
                            icon: const Icon(Icons.check_circle_outline),
                          ),
                          IconButton(
                            tooltip: adminT(context, 'Reject profile update'),
                            onPressed: () =>
                                callFunction('rejectDriverProfileUpdate', {
                                  'driverId': entry.key.toString(),
                                  'reason': adminT(
                                    context,
                                    'Rejected from admin panel',
                                  ),
                                }),
                            icon: const Icon(Icons.cancel_outlined),
                          ),
                          IconButton(
                            tooltip: adminT(context, 'Details'),
                            onPressed: () => detailsDialog(
                              context,
                              entry.key.toString(),
                              entry.value,
                            ),
                            icon: const Icon(Icons.visibility_outlined),
                          ),
                        ],
                      ),
                    ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
