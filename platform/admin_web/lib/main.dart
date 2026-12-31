import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:intl/intl.dart';

import 'localization/admin_localizations.dart';
import 'services/admin_access_service.dart';

part 'pages/dashboard_page.dart';
part 'pages/riders_page.dart';
part 'pages/drivers_page.dart';
part 'pages/rides_page.dart';
part 'pages/live_drivers_page.dart';
part 'pages/finance_page.dart';
part 'pages/support_page.dart';
part 'pages/driver_documents_page.dart';
part 'pages/audit_logs_page.dart';
part 'pages/settings_page.dart';
part 'auth/admin_auth_pages.dart';
part 'app/admin_shell.dart';

const _firebaseOptions = FirebaseOptions(
  apiKey: String.fromEnvironment(
    'FIREBASE_API_KEY',
    defaultValue: 'REPLACE_WITH_YOUR_API_KEY',
  ),
  appId: String.fromEnvironment(
    'FIREBASE_WEB_APP_ID',
    defaultValue: '1:000000000000:web:0000000000000000000000',
  ),
  messagingSenderId: '000000000000',
  projectId: 'demo-ride-local',
  databaseURL:
      'https://demo-ride-local-default-rtdb.europe-west1.firebasedatabase.app',
  storageBucket: 'demo-ride-local.firebasestorage.app',
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: _firebaseOptions);
  await _activateAppCheck();
  runApp(const RegaAdminApp());
}

Future<void> _activateAppCheck() async {
  const recaptchaSiteKey = String.fromEnvironment('RECAPTCHA_V3_SITE_KEY');
  if (recaptchaSiteKey.isEmpty) {
    debugPrint('Firebase App Check web site key is not configured.');
    return;
  }

  await FirebaseAppCheck.instance.activate(
    providerWeb: ReCaptchaV3Provider(recaptchaSiteKey),
  );
  FirebaseFunctions.instanceFor(region: 'europe-west1');
}

class RegaAdminApp extends StatelessWidget {
  const RegaAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: adminLocaleNotifier,
      builder: (context, localeCode, _) {
        return MaterialApp(
          title: adminText(localeCode, 'REGA Admin'),
          debugShowCheckedModeBanner: false,
          scrollBehavior: const AdminScrollBehavior(),
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFC8A24A),
              brightness: Brightness.dark,
              surface: const Color(0xFF161616),
            ),
            scaffoldBackgroundColor: const Color(0xFF0F0F0F),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF101010),
              foregroundColor: Color(0xFFC8A24A),
              elevation: 0,
              centerTitle: false,
            ),
            cardTheme: const CardThemeData(
              color: Color(0xFF1B1B1B),
              margin: EdgeInsets.zero,
            ),
            inputDecorationTheme: const InputDecorationTheme(
              border: OutlineInputBorder(),
            ),
          ),
          builder: (context, child) {
            return AdminLocaleScope(
              localeCode: localeCode,
              child: Directionality(
                textDirection: localeCode == 'ar'
                    ? ui.TextDirection.rtl
                    : ui.TextDirection.ltr,
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
          home: const AuthGate(),
        );
      },
    );
  }
}

class AdminScrollBehavior extends MaterialScrollBehavior {
  const AdminScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}

class AdminPageScaffold extends StatelessWidget {
  const AdminPageScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.actions = const [],
  });

  final String title;
  final String subtitle;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 640;
    return ListView(
      padding: EdgeInsets.all(compact ? 14 : 24),
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 12,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    adminT(context, title),
                    style:
                        (compact
                                ? Theme.of(context).textTheme.headlineSmall
                                : Theme.of(context).textTheme.headlineMedium)
                            ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    adminT(context, subtitle),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
            Wrap(spacing: 8, children: actions),
          ],
        ),
        const SizedBox(height: 24),
        ...children,
      ],
    );
  }
}

class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 1200
            ? 4
            : width >= 800
            ? 3
            : width >= 520
            ? 2
            : 1;
        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 2.4,
          children: children,
        );
      },
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFC8A24A).withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: const Color(0xFFC8A24A)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(adminT(context, label), overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 640;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(compact ? 12 : 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              adminT(context, title),
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class DataTableBox extends StatelessWidget {
  const DataTableBox({super.key, required this.columns, required this.rows});

  final List<String> columns;
  final List<List<Widget>> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(child: Text(adminT(context, 'No records found.'))),
      );
    }
    return _ScrollableDataTable(columns: columns, rows: rows);
  }
}

class _ScrollableDataTable extends StatefulWidget {
  const _ScrollableDataTable({required this.columns, required this.rows});

  final List<String> columns;
  final List<List<Widget>> rows;

  @override
  State<_ScrollableDataTable> createState() => _ScrollableDataTableState();
}

class _ScrollableDataTableState extends State<_ScrollableDataTable> {
  final ScrollController _horizontalController = ScrollController();
  final ScrollController _verticalController = ScrollController();

  @override
  void dispose() {
    _horizontalController.dispose();
    _verticalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewportWidth = MediaQuery.sizeOf(context).width;
    final minWidth = (widget.columns.length * 150)
        .toDouble()
        .clamp(viewportWidth < 700 ? 760 : 920, 1800)
        .toDouble();

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white10),
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Scrollbar(
        controller: _horizontalController,
        thumbVisibility: true,
        interactive: true,
        notificationPredicate: (notification) =>
            notification.metrics.axis == Axis.horizontal,
        child: SingleChildScrollView(
          controller: _horizontalController,
          scrollDirection: Axis.horizontal,
          primary: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: minWidth),
            child: Scrollbar(
              controller: _verticalController,
              thumbVisibility: true,
              interactive: true,
              notificationPredicate: (notification) =>
                  notification.metrics.axis == Axis.vertical,
              child: SingleChildScrollView(
                controller: _verticalController,
                primary: false,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(
                    const Color(0xFF222222),
                  ),
                  dataRowMinHeight: 56,
                  dataRowMaxHeight: 76,
                  columnSpacing: viewportWidth < 700 ? 18 : 28,
                  horizontalMargin: viewportWidth < 700 ? 12 : 18,
                  columns: [
                    for (final column in widget.columns)
                      DataColumn(
                        label: Text(
                          adminT(context, column),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  rows: [
                    for (final row in widget.rows)
                      DataRow(
                        cells: [
                          for (final cell in row)
                            DataCell(
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 320,
                                ),
                                child: cell,
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.value, {super.key});

  final String value;

  @override
  Widget build(BuildContext context) {
    final normalized = value.isEmpty ? 'empty' : value;
    final color = switch (normalized) {
      'ended' || 'approved' || 'waiting' => Colors.green,
      'accepted' || 'arrived' || 'ontrip' => Colors.blue,
      'cancelled' || 'timeout' || 'rejected' => Colors.red,
      'new' || 'pending' => Colors.orange,
      _ => Colors.grey,
    };
    return Chip(
      visualDensity: VisualDensity.compact,
      label: Text(adminT(context, normalized)),
      side: BorderSide(color: color.withValues(alpha: 0.6)),
      backgroundColor: color.withValues(alpha: 0.14),
    );
  }
}

class PathChip extends StatelessWidget {
  const PathChip(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text(label));
  }
}

class LoadingShell extends StatelessWidget {
  const LoadingShell({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(adminT(context, message)),
          ],
        ),
      ),
    );
  }
}

class PathStreamBuilder extends StatelessWidget {
  const PathStreamBuilder({
    super.key,
    required this.path,
    required this.builder,
  });

  final String path;
  final Widget Function(BuildContext context, Object? data) builder;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instance.ref(path).onValue,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return ErrorPanel(error: snapshot.error.toString(), path: path);
        }
        if (!snapshot.hasData) {
          return const LoadingShell(message: 'Loading data...');
        }
        return builder(context, snapshot.data!.snapshot.value);
      },
    );
  }
}

class DataBundleBuilder extends StatelessWidget {
  const DataBundleBuilder({
    super.key,
    required this.paths,
    required this.builder,
  });

  final List<String> paths;
  final Widget Function(BuildContext context, Map<String, Object?> data)
  builder;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, Object?>>(
      future: _load(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return ErrorPanel(
            error: snapshot.error.toString(),
            path: paths.join(', '),
          );
        }
        if (!snapshot.hasData) {
          return const LoadingShell(message: 'Loading dashboard...');
        }
        return builder(context, snapshot.data!);
      },
    );
  }

  Future<Map<String, Object?>> _load() async {
    final result = <String, Object?>{};
    for (final path in paths) {
      final event = await FirebaseDatabase.instance.ref(path).once();
      result[path] = event.snapshot.value;
    }
    return result;
  }
}

class ErrorPanel extends StatelessWidget {
  const ErrorPanel({super.key, required this.error, required this.path});

  final String error;
  final String path;

  @override
  Widget build(BuildContext context) {
    return AdminPageScaffold(
      title: 'Unable to read data',
      subtitle: 'Firebase rejected or failed a read operation.',
      children: [
        SectionCard(
          title: adminT(context, 'Path: {path}', args: {'path': path}),
          child: SelectableText(
            '$error\n\n${adminT(context, 'readErrorHelp')}',
          ),
        ),
      ],
    );
  }
}

class BucketItem {
  const BucketItem({
    required this.ownerId,
    required this.itemId,
    required this.value,
  });

  final String ownerId;
  final String itemId;
  final Object? value;
}

Map<dynamic, dynamic> asMap(Object? value) {
  if (value is Map) return value;
  return {};
}

Object? mapValue(Object? value, String key) {
  if (value is Map) return value[key];
  return null;
}

String valueText(Object? value, String key) {
  return mapValue(value, key)?.toString() ?? '';
}

Widget textCell(Object? value, String key) {
  final text = valueText(value, key);
  return Text(text.isEmpty ? '-' : text);
}

double toDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

String currency(double value) {
  return NumberFormat.currency(symbol: r'$ ', decimalDigits: 2).format(value);
}

String locationValue(Object? value, int index) {
  final location = mapValue(value, 'l');
  if (location is List && location.length > index) {
    return location[index].toString();
  }
  if (location is Map) {
    return location[index.toString()]?.toString() ?? '';
  }
  return '';
}

List<BucketItem> flattenUserBuckets(Map<dynamic, dynamic> buckets) {
  final items = <BucketItem>[];
  for (final owner in buckets.entries) {
    final inner = asMap(owner.value);
    for (final item in inner.entries) {
      items.add(
        BucketItem(
          ownerId: owner.key.toString(),
          itemId: item.key.toString(),
          value: item.value,
        ),
      );
    }
  }
  return items;
}

List<BucketItem> flattenRootItems(Map<dynamic, dynamic> itemsMap) {
  return [
    for (final item in itemsMap.entries)
      BucketItem(
        ownerId: valueText(item.value, 'driverId'),
        itemId: item.key.toString(),
        value: item.value,
      ),
  ];
}

Future<void> setValue(String path, Object? value) async {
  final ref = FirebaseDatabase.instance.ref(path);
  if (value == null) {
    await ref.remove();
  } else {
    await ref.set(value);
  }
}

Future<void> callFunction(String name, Map<String, Object?> data) async {
  await FirebaseFunctions.instanceFor(
    region: 'europe-west1',
  ).httpsCallable(name).call(data);
}

Future<void> confirmDelete(
  BuildContext context,
  String title,
  String path,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(adminT(context, title)),
      content: SelectableText(
        adminT(context, 'This will remove:\n{path}', args: {'path': path}),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(adminT(context, 'Cancel')),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(context, true),
          icon: const Icon(Icons.delete_outline),
          label: Text(adminT(context, 'Delete')),
        ),
      ],
    ),
  );
  if (confirmed == true) {
    await FirebaseDatabase.instance.ref(path).remove();
  }
}

Future<void> detailsDialog(
  BuildContext context,
  String title,
  Object? value,
) async {
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(adminT(context, title)),
      content: SizedBox(
        width: 680,
        child: SingleChildScrollView(child: SelectableText(formatValue(value))),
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

Future<void> exportDialog(
  BuildContext context,
  String title,
  Object? value,
) async {
  await detailsDialog(
    context,
    adminT(context, '{title} export', args: {'title': adminT(context, title)}),
    value,
  );
}

Future<void> editNumberDialog(
  BuildContext context, {
  required String title,
  required String path,
  required double initialValue,
}) async {
  final controller = TextEditingController(
    text: initialValue.toStringAsFixed(2),
  );
  final value = await showDialog<double>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(adminT(context, title)),
      content: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: path),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(adminT(context, 'Cancel')),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.pop(context, double.tryParse(controller.text.trim())),
          child: Text(adminT(context, 'Save')),
        ),
      ],
    ),
  );
  controller.dispose();
  if (value != null) {
    await setValue(path, value);
  }
}

String formatValue(Object? value, [int indent = 0]) {
  final space = '  ' * indent;
  if (value is Map) {
    if (value.isEmpty) return '{}';
    return value.entries
        .map((entry) {
          final child = formatValue(entry.value, indent + 1);
          return '$space${entry.key}: $child';
        })
        .join('\n');
  }
  if (value is List) {
    if (value.isEmpty) return '[]';
    return value
        .asMap()
        .entries
        .map(
          (entry) =>
              '$space[${entry.key}]: ${formatValue(entry.value, indent + 1)}',
        )
        .join('\n');
  }
  return value?.toString() ?? 'null';
}
