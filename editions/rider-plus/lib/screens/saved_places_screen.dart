import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:users_app/l10n/app_localizations.dart';

class SavedPlacesScreen extends StatefulWidget {
  const SavedPlacesScreen({super.key});

  @override
  State<SavedPlacesScreen> createState() => _SavedPlacesScreenState();
}

class _SavedPlacesScreenState extends State<SavedPlacesScreen> {
  final user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFC6A75E)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          locale.savedPlaces,
          style: const TextStyle(
            color: Color(0xFFC6A75E),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: FirebaseDatabase.instance
            .ref()
            .child("users")
            .child(user!.uid)
            .child("favorites")
            .onValue,
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
            Map data = snapshot.data!.snapshot.value as Map;
            List<String> keys = data.keys.cast<String>().toList();

            return ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: keys.length,
              itemBuilder: (context, index) {
                String key = keys[index];
                String address = data[key]['address'] ?? "";

                // تحديد الأيقونة بناءً على الاسم (منزل أو عمل أو غيره)
                IconData iconData = Icons.location_on_rounded;
                if (key.toLowerCase() == "home" || key == locale.home)
                  iconData = Icons.home_rounded;
                if (key.toLowerCase() == "work" || key == locale.work)
                  iconData = Icons.work_rounded;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: _buildPlaceCard(
                    icon: iconData,
                    title: key, // يعرض الاسم الذي سماه المستخدم
                    address: address,
                    onDelete: () {
                      FirebaseDatabase.instance
                          .ref()
                          .child("users")
                          .child(user!.uid)
                          .child("favorites")
                          .child(key)
                          .remove();
                    },
                  ),
                );
              },
            );
          }
          return Center(
            child: Text(
              locale.noRideHistory,
              style: const TextStyle(color: Colors.white24),
            ),
          ); // رسالة في حال لا يوجد عناوين
        },
      ),
    );
  }

  Widget _buildPlaceCard({
    required IconData icon,
    required String title,
    required String address,
    required VoidCallback onDelete,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0D1F22),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFC6A75E).withOpacity(0.2)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Icon(icon, color: const Color(0xFFC6A75E)),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          address,
          style: const TextStyle(color: Colors.white54, fontSize: 12),
          maxLines: 1,
        ),
        trailing: IconButton(
          icon: const Icon(
            Icons.delete_outline,
            color: Colors.redAccent,
            size: 20,
          ),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
