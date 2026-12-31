part of '../main.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DataBundleBuilder(
      paths: const [
        'allUsers',
        'allDrivers',
        'rideRequests',
        'liveDrivers',
        'payoutRequests',
        'support_chats',
      ],
      builder: (context, data) {
        final users = asMap(data['allUsers']);
        final drivers = asMap(data['allDrivers']);
        final rides = asMap(data['rideRequests']);
        final liveDrivers = asMap(data['liveDrivers']);
        final payouts = asMap(data['payoutRequests']);
        final chats = asMap(data['support_chats']);
        final ended = rides.values.where((ride) {
          return ride is Map && ride['status'] == 'ended';
        }).length;
        final active = rides.values.where((ride) {
          return ride is Map &&
              ['accepted', 'arrived', 'ontrip'].contains(ride['status']);
        }).length;
        final totalFare = rides.values.fold<double>(0, (sum, ride) {
          if (ride is! Map || ride['status'] != 'ended') return sum;
          return sum + toDouble(ride['fareAmount']);
        });
        final totalEarnings = drivers.values.fold<double>(0, (sum, driver) {
          if (driver is! Map) return sum;
          return sum + toDouble(driver['earnings']);
        });

        return AdminPageScaffold(
          title: 'Operations Overview',
          subtitle: 'Live summary from Firebase Realtime Database.',
          children: [
            ResponsiveGrid(
              children: [
                MetricCard(
                  label: 'Riders',
                  value: users.length.toString(),
                  icon: Icons.people_outline,
                ),
                MetricCard(
                  label: 'Drivers',
                  value: drivers.length.toString(),
                  icon: Icons.local_taxi_outlined,
                ),
                MetricCard(
                  label: 'Live Drivers',
                  value: liveDrivers.length.toString(),
                  icon: Icons.location_on_outlined,
                ),
                MetricCard(
                  label: 'Active Rides',
                  value: active.toString(),
                  icon: Icons.route_outlined,
                ),
                MetricCard(
                  label: 'Completed Rides',
                  value: ended.toString(),
                  icon: Icons.check_circle_outline,
                ),
                MetricCard(
                  label: 'Completed Fare',
                  value: currency(totalFare),
                  icon: Icons.payments_outlined,
                ),
                MetricCard(
                  label: 'Driver Earnings',
                  value: currency(totalEarnings),
                  icon: Icons.account_balance_wallet_outlined,
                ),
                MetricCard(
                  label: 'Support / Withdrawals',
                  value: '${chats.length} / ${payouts.length}',
                  icon: Icons.support_agent_outlined,
                ),
              ],
            ),
            const SizedBox(height: 24),
            SectionCard(
              title: 'Recent Rides',
              child: RideTable(rides: rides, compact: true),
            ),
          ],
        );
      },
    );
  }
}
