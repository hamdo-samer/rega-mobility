part of '../main.dart';

class AuditLogsPage extends StatelessWidget {
  const AuditLogsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PathStreamBuilder(
      path: 'admin_logs',
      builder: (context, data) {
        final logs = asMap(data).entries.toList().reversed.toList();
        return AdminPageScaffold(
          title: 'Audit Logs',
          subtitle: 'Immutable admin activity written by Cloud Functions.',
          children: [
            SectionCard(
              title: adminT(
                context,
                'countLogEntries',
                args: {'count': logs.length.toString()},
              ),
              child: DataTableBox(
                columns: const ['Time', 'Actor', 'Action', 'Target', 'Details'],
                rows: [
                  for (final entry in logs)
                    [
                      Text(valueText(entry.value, 'createdAt')),
                      SelectableText(valueText(entry.value, 'actorUid')),
                      Text(valueText(entry.value, 'action')),
                      SelectableText(valueText(entry.value, 'targetPath')),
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
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
