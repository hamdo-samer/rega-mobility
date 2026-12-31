part of '../main.dart';

class DriverDocumentsPage extends StatelessWidget {
  const DriverDocumentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PathStreamBuilder(
      path: 'driver_documents',
      builder: (context, data) {
        final documents = flattenUserBuckets(asMap(data));
        return AdminPageScaffold(
          title: 'Driver Documents',
          subtitle: 'Review uploaded driver verification documents.',
          children: [
            SectionCard(
              title: adminT(
                context,
                'countDocumentRecords',
                args: {'count': documents.length.toString()},
              ),
              child: DataTableBox(
                columns: const [
                  'Driver',
                  'Document',
                  'Type',
                  'Status',
                  'Storage Path',
                  'Actions',
                ],
                rows: [
                  for (final item in documents)
                    [
                      SelectableText(item.ownerId),
                      SelectableText(item.itemId),
                      Text(valueText(item.value, 'type')),
                      StatusChip(valueText(item.value, 'status')),
                      SelectableText(valueText(item.value, 'storagePath')),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: adminT(context, 'Preview image'),
                            onPressed: () => documentPreviewDialog(
                              context,
                              valueText(item.value, 'downloadUrl'),
                              valueText(item.value, 'type'),
                            ),
                            icon: const Icon(Icons.image_outlined),
                          ),
                          IconButton(
                            tooltip: adminT(context, 'Approve documents'),
                            onPressed: () =>
                                callFunction('verifyDriverDocuments', {
                                  'driverId': item.ownerId,
                                  'status': 'approved',
                                  'notes': adminT(
                                    context,
                                    'Approved from admin panel',
                                  ),
                                }),
                            icon: const Icon(Icons.check_circle_outline),
                          ),
                          IconButton(
                            tooltip: adminT(context, 'Reject documents'),
                            onPressed: () =>
                                callFunction('verifyDriverDocuments', {
                                  'driverId': item.ownerId,
                                  'status': 'rejected',
                                  'notes': adminT(
                                    context,
                                    'Rejected from admin panel',
                                  ),
                                }),
                            icon: const Icon(Icons.cancel_outlined),
                          ),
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
              ),
            ),
          ],
        );
      },
    );
  }
}

void documentPreviewDialog(
  BuildContext context,
  String downloadUrl,
  String title,
) {
  if (downloadUrl.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          adminT(context, 'No image URL is stored for this document.'),
        ),
      ),
    );
    return;
  }

  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title.isEmpty ? adminT(context, 'Document preview') : title),
      content: SizedBox(
        width: 720,
        child: InteractiveViewer(
          child: Image.network(downloadUrl, fit: BoxFit.contain),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(adminT(context, 'Close')),
        ),
      ],
    ),
  );
}
