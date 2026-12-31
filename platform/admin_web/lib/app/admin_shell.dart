part of '../main.dart';

enum AdminSection {
  dashboard('Dashboard', Icons.dashboard_outlined),
  riders('Riders', Icons.people_outline),
  drivers('Drivers', Icons.local_taxi_outlined),
  rides('Rides', Icons.route_outlined),
  liveDrivers('Live Drivers', Icons.location_on_outlined),
  driverDocuments('Driver Docs', Icons.verified_user_outlined),
  finance('Finance', Icons.account_balance_wallet_outlined),
  support('Support', Icons.support_agent_outlined),
  auditLogs('Audit Logs', Icons.manage_search_outlined),
  settings('Settings', Icons.settings_outlined);

  const AdminSection(this.label, this.icon);
  final String label;
  final IconData icon;
}

class AdminHome extends StatefulWidget {
  const AdminHome({super.key, required this.adminEmail, this.accessWarning});

  final String adminEmail;
  final String? accessWarning;

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  AdminSection section = AdminSection.dashboard;
  late String localeCode = adminLocaleNotifier.value;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final content = _sectionContent(section);

    return Directionality(
      textDirection: localeCode == 'ar'
          ? ui.TextDirection.rtl
          : ui.TextDirection.ltr,
      child: AdminLocaleScope(
        localeCode: localeCode,
        child: Scaffold(
          appBar: AppBar(
            title: Text(adminText(localeCode, section.name)),
            actions: [
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: localeCode,
                  dropdownColor: const Color(0xFF151515),
                  items: const [
                    DropdownMenuItem(value: 'en', child: Text('EN')),
                    DropdownMenuItem(value: 'ar', child: Text('AR')),
                    DropdownMenuItem(value: 'tr', child: Text('TR')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      adminLocaleNotifier.value = value;
                      setState(() => localeCode = value);
                    }
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: wide ? 260 : 120),
                    child: Text(
                      widget.adminEmail,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: adminText(localeCode, 'signOut'),
                onPressed: () => FirebaseAuth.instance.signOut(),
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          drawer: wide
              ? null
              : _AdminDrawer(section, _selectSection, localeCode: localeCode),
          body: Row(
            children: [
              if (wide)
                SizedBox(
                  width: 280,
                  child: _AdminNavigation(
                    selected: section,
                    onSelected: _selectSection,
                    localeCode: localeCode,
                  ),
                ),
              Expanded(
                child: Column(
                  children: [
                    if (widget.accessWarning != null &&
                        widget.accessWarning!.isNotEmpty)
                      MaterialBanner(
                        content: Text(widget.accessWarning!),
                        leading: const Icon(Icons.security_update_warning),
                        actions: [
                          TextButton(
                            onPressed: () => FirebaseAuth.instance.signOut(),
                            child: Text(adminText(localeCode, 'Sign in again')),
                          ),
                        ],
                      ),
                    Expanded(child: content),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _selectSection(AdminSection next) {
    setState(() => section = next);
  }

  Widget _sectionContent(AdminSection section) {
    return switch (section) {
      AdminSection.dashboard => const DashboardPage(),
      AdminSection.riders => const UsersPage(),
      AdminSection.drivers => const DriversPage(),
      AdminSection.rides => const RidesPage(),
      AdminSection.liveDrivers => const LiveDriversPage(),
      AdminSection.driverDocuments => const DriverDocumentsPage(),
      AdminSection.finance => const FinancePage(),
      AdminSection.support => const SupportPage(),
      AdminSection.auditLogs => const AuditLogsPage(),
      AdminSection.settings => const SettingsPage(),
    };
  }
}

class _AdminDrawer extends StatelessWidget {
  const _AdminDrawer(
    this.selected,
    this.onSelected, {
    required this.localeCode,
  });

  final AdminSection selected;
  final ValueChanged<AdminSection> onSelected;
  final String localeCode;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: _AdminNavigation(
        selected: selected,
        localeCode: localeCode,
        onSelected: (section) {
          Navigator.pop(context);
          onSelected(section);
        },
      ),
    );
  }
}

class _AdminNavigation extends StatelessWidget {
  const _AdminNavigation({
    required this.selected,
    required this.onSelected,
    required this.localeCode,
  });

  final AdminSection selected;
  final ValueChanged<AdminSection> onSelected;
  final String localeCode;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF101010),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [Color(0xFF262018), Color(0xFF111111)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Color(0x55C8A24A)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.admin_panel_settings,
                      color: Color(0xFFC8A24A),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        adminText(localeCode, 'console'),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  for (final item in AdminSection.values)
                    NavigationListTile(
                      selected: selected == item,
                      icon: item.icon,
                      label: adminText(localeCode, item.name),
                      onTap: () => onSelected(item),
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

class NavigationListTile extends StatelessWidget {
  const NavigationListTile({
    super.key,
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        selected: selected,
        selectedTileColor: const Color(0xFFC8A24A).withValues(alpha: 0.16),
        selectedColor: const Color(0xFFC8A24A),
        iconColor: selected ? const Color(0xFFC8A24A) : Colors.white70,
        textColor: selected ? const Color(0xFFC8A24A) : Colors.white70,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: Icon(icon),
        title: Text(label, overflow: TextOverflow.ellipsis, maxLines: 1),
        onTap: onTap,
      ),
    );
  }
}
