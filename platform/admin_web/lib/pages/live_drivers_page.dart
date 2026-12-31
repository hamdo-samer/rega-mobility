part of '../main.dart';

class LiveDriversPage extends StatelessWidget {
  const LiveDriversPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PathStreamBuilder(
      path: 'liveDrivers',
      builder: (context, data) {
        final live = asMap(data);
        return AdminPageScaffold(
          title: 'Live Drivers',
          subtitle: 'Drivers currently published in GeoFire liveDrivers.',
          children: [
            SectionCard(
              title: adminT(
                context,
                'countLiveDrivers',
                args: {'count': live.length.toString()},
              ),
              child: DataTableBox(
                columns: const [
                  'Driver UID',
                  'Geohash',
                  'Latitude',
                  'Longitude',
                  'Actions',
                ],
                rows: [
                  for (final entry in live.entries)
                    [
                      SelectableText(entry.key.toString()),
                      Text(valueText(entry.value, 'g')),
                      Text(locationValue(entry.value, 0)),
                      Text(locationValue(entry.value, 1)),
                      IconButton(
                        tooltip: adminT(context, 'Remove live location'),
                        onPressed: () => confirmDelete(
                          context,
                          'Remove this driver from liveDrivers?',
                          'liveDrivers/${entry.key}',
                        ),
                        icon: const Icon(Icons.location_off_outlined),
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
