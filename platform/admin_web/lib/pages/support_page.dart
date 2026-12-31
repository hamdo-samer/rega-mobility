part of '../main.dart';

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PathStreamBuilder(
      path: 'support_chats',
      builder: (context, data) {
        final chats = asMap(data);
        return AdminPageScaffold(
          title: 'Support',
          subtitle: 'Read support chat metadata and close cases.',
          children: [
            SectionCard(
              title: adminT(
                context,
                'countSupportChats',
                args: {'count': chats.length.toString()},
              ),
              child: DataTableBox(
                columns: const [
                  'Chat ID',
                  'Rider',
                  'Driver',
                  'Status',
                  'Actions',
                ],
                rows: [
                  for (final entry in chats.entries)
                    [
                      SelectableText(entry.key.toString()),
                      Text(valueText(entry.value, 'userID')),
                      Text(valueText(entry.value, 'driverID')),
                      StatusChip(valueText(entry.value, 'status')),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: adminT(context, 'View chat'),
                            onPressed: () => detailsDialog(
                              context,
                              adminT(
                                context,
                                'supportDialogTitle',
                                args: {'id': entry.key.toString()},
                              ),
                              entry.value,
                            ),
                            icon: const Icon(Icons.visibility_outlined),
                          ),
                          IconButton(
                            tooltip: adminT(context, 'Close case'),
                            onPressed: () => setValue(
                              'support_chats/${entry.key}/status',
                              'closed',
                            ),
                            icon: const Icon(Icons.done_all_outlined),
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
