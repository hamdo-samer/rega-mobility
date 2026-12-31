part of '../main.dart';

class RidesPage extends StatelessWidget {
  const RidesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PathStreamBuilder(
      path: 'rideRequests',
      builder: (context, data) {
        final rides = asMap(data);
        return AdminPageScaffold(
          title: 'Rides',
          subtitle: 'Monitor and control ride requests across both apps.',
          actions: [
            FilledButton.icon(
              onPressed: () => exportDialog(context, 'Rides', rides),
              icon: const Icon(Icons.download),
              label: Text(adminT(context, 'Export JSON')),
            ),
          ],
          children: [
            SectionCard(
              title: adminT(
                context,
                'countRideRequests',
                args: {'count': rides.length.toString()},
              ),
              child: RideTable(rides: rides),
            ),
          ],
        );
      },
    );
  }
}

class RideTable extends StatelessWidget {
  const RideTable({super.key, required this.rides, this.compact = false});

  final Map<dynamic, dynamic> rides;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final sorted = rides.entries.toList()
      ..sort((a, b) {
        final ad = valueText(a.value, 'publishDateTime');
        final bd = valueText(b.value, 'publishDateTime');
        return bd.compareTo(ad);
      });
    final visible = compact ? sorted.take(8).toList() : sorted;

    return DataTableBox(
      columns: [
        'Status',
        'Rider',
        'Driver',
        'Fare',
        if (!compact) 'Pickup',
        if (!compact) 'Dropoff',
        'Actions',
      ],
      rows: [
        for (final entry in visible)
          [
            StatusChip(valueText(entry.value, 'status')),
            Text(valueText(entry.value, 'userName')),
            Text(valueText(entry.value, 'driverName')),
            Text(currency(toDouble(mapValue(entry.value, 'fareAmount')))),
            if (!compact)
              SizedBox(
                width: 220,
                child: Text(valueText(entry.value, 'pickUpAddress')),
              ),
            if (!compact)
              SizedBox(
                width: 220,
                child: Text(valueText(entry.value, 'dropOffAddress')),
              ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: adminT(context, 'View ride'),
                  onPressed: () => detailsDialog(
                    context,
                    adminT(
                      context,
                      'rideDialogTitle',
                      args: {'id': entry.key.toString()},
                    ),
                    entry.value,
                  ),
                  icon: const Icon(Icons.visibility_outlined),
                ),
                PopupMenuButton<String>(
                  tooltip: adminT(context, 'Change status'),
                  icon: const Icon(Icons.flag_outlined),
                  onSelected: (status) =>
                      setValue('rideRequests/${entry.key}/status', status),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'new',
                      child: Text(adminT(context, 'new')),
                    ),
                    PopupMenuItem(
                      value: 'accepted',
                      child: Text(adminT(context, 'accepted')),
                    ),
                    PopupMenuItem(
                      value: 'arrived',
                      child: Text(adminT(context, 'arrived')),
                    ),
                    PopupMenuItem(
                      value: 'ontrip',
                      child: Text(adminT(context, 'ontrip')),
                    ),
                    PopupMenuItem(
                      value: 'ended',
                      child: Text(adminT(context, 'ended')),
                    ),
                    PopupMenuItem(
                      value: 'cancelled',
                      child: Text(adminT(context, 'cancelled')),
                    ),
                    PopupMenuItem(
                      value: 'timeout',
                      child: Text(adminT(context, 'timeout')),
                    ),
                  ],
                ),
                IconButton(
                  tooltip: adminT(context, 'Delete ride'),
                  onPressed: () => confirmDelete(
                    context,
                    'Delete ride request?',
                    'rideRequests/${entry.key}',
                  ),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ],
      ],
    );
  }
}
