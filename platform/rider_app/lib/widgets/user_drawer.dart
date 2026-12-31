import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:rider_app/localization/app_localizations.dart';
import 'package:rider_app/user_info.dart';
import 'package:rider_app/widgets/language_selector.dart';

import '../brand_colors.dart';
import '../screens/completed_trips_history.dart';
import '../screens/login_screen.dart';
import '../screens/settings_screen.dart';

class UserDrawer extends StatefulWidget {
  const UserDrawer({super.key});

  @override
  State<UserDrawer> createState() => _UserDrawerState();
}

class _UserDrawerState extends State<UserDrawer> {
  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return SizedBox(
      width: 258,
      child: Drawer(
        backgroundColor: SaberPalette.cardGrey,
        child: ListView(
          children: [
            //head of drawer
            _LiveDrawerHeader(uid: uid),

            //body of drawer
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => const SettingsScreen()),
                );
              },
              child: ListTile(
                leading: const Icon(
                  Icons.settings,
                  color: SaberPalette.goldAccent,
                ),
                title: Text(
                  context.tr('settings'),
                  style: const TextStyle(color: SaberPalette.whiteText),
                ),
              ),
            ),

            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (c) => const CompletedTripsHistory(),
                  ),
                );
              },
              child: ListTile(
                leading: const Icon(
                  Icons.history,
                  color: SaberPalette.goldAccent,
                ),
                title: Text(
                  context.tr('history'),
                  style: const TextStyle(color: SaberPalette.whiteText),
                ),
              ),
            ),

            const ListTile(
              leading: Icon(Icons.language, color: SaberPalette.goldAccent),
              title: LanguageSelector(showIcon: false),
            ),

            GestureDetector(
              onTap: () async {
                await FirebaseAuth.instance.signOut();
                if (!context.mounted) return;

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (c) => const LoginScreen()),
                  (route) => false,
                );
              },
              child: ListTile(
                leading: const Icon(
                  Icons.logout,
                  color: SaberPalette.goldAccent,
                ),
                title: Text(
                  context.tr('logout'),
                  style: const TextStyle(color: SaberPalette.whiteText),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveDrawerHeader extends StatelessWidget {
  const _LiveDrawerHeader({required this.uid});

  final String? uid;

  @override
  Widget build(BuildContext context) {
    final header = DrawerHeader(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            SaberPalette.blackBackground,
            SaberPalette.goldAccent.withValues(alpha: 0.72),
            SaberPalette.cardGrey,
          ],
        ),
      ),
      child: uid == null
          ? _DrawerIdentity(name: nameOfUser, photoUrl: profilePhotoUrlOfUser)
          : StreamBuilder<DatabaseEvent>(
              stream: FirebaseDatabase.instance.ref('allUsers/$uid').onValue,
              builder: (context, snapshot) {
                final raw = snapshot.data?.snapshot.value;
                final data = raw is Map ? raw : const {};
                final name = data['name']?.toString() ?? nameOfUser;
                final photoUrl =
                    data['profilePhotoUrl']?.toString() ??
                    profilePhotoUrlOfUser;
                nameOfUser = name;
                profilePhotoUrlOfUser = photoUrl;
                return _DrawerIdentity(name: name, photoUrl: photoUrl);
              },
            ),
    );

    return SizedBox(height: 160, child: header);
  }
}

class _DrawerIdentity extends StatelessWidget {
  const _DrawerIdentity({required this.name, required this.photoUrl});

  final String name;
  final String photoUrl;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 62,
          height: 62,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [SaberPalette.goldAccent, Color(0xFF6F5416)],
            ),
            border: Border.all(
              color: SaberPalette.whiteText.withValues(alpha: 0.24),
            ),
          ),
          alignment: Alignment.center,
          child: photoUrl.isNotEmpty
              ? ClipOval(
                  child: Image.network(
                    photoUrl,
                    width: 62,
                    height: 62,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.person_rounded,
                      color: Colors.black,
                      size: 34,
                    ),
                  ),
                )
              : const Icon(Icons.person_rounded, color: Colors.black, size: 34),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name.isEmpty ? context.tr('profile') : name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: SaberPalette.whiteText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.tr('profile'),
                style: const TextStyle(color: SaberPalette.whiteText),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
