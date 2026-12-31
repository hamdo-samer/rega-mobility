part of '../main.dart';

class UsersPage extends StatelessWidget {
  const UsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PathStreamBuilder(
      path: 'allUsers',
      builder: (context, data) {
        final users = asMap(data);
        return AdminPageScaffold(
          title: 'Riders',
          subtitle: 'View and manage rider profiles.',
          actions: [
            FilledButton.icon(
              onPressed: () => exportDialog(context, 'Riders', users),
              icon: const Icon(Icons.download),
              label: Text(adminT(context, 'Export JSON')),
            ),
          ],
          children: [
            SectionCard(
              title: adminT(
                context,
                'countRiders',
                args: {'count': users.length.toString()},
              ),
              child: DataTableBox(
                columns: const ['Name', 'Phone', 'Email', 'UID', 'Actions'],
                rows: [
                  for (final entry in users.entries)
                    [
                      textCell(entry.value, 'name'),
                      textCell(entry.value, 'phone'),
                      textCell(entry.value, 'email'),
                      SelectableText(entry.key.toString()),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: adminT(context, 'View profile'),
                            onPressed: () => detailsDialog(
                              context,
                              adminT(
                                context,
                                'riderDialogTitle',
                                args: {'id': entry.key.toString()},
                              ),
                              entry.value,
                            ),
                            icon: const Icon(Icons.visibility_outlined),
                          ),
                          IconButton(
                            tooltip: adminT(context, 'Delete rider record'),
                            onPressed: () => confirmDelete(
                              context,
                              'Delete rider record?',
                              'allUsers/${entry.key}',
                            ),
                            icon: const Icon(Icons.delete_outline),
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
