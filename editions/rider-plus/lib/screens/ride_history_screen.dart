import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:users_app/l10n/app_localizations.dart';

class RideHistoryScreen extends StatefulWidget {
  const RideHistoryScreen({super.key});

  @override
  State<RideHistoryScreen> createState() => _RideHistoryScreenState();
}

class _RideHistoryScreenState extends State<RideHistoryScreen> {
  late final Future<List<Map<dynamic, dynamic>>> _ridesFuture;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _ridesFuture = _loadRides(user.uid);
    }
  }

  Future<List<Map<dynamic, dynamic>>> _loadRides(String uid) async {
    final db = FirebaseDatabase.instance.ref().child('rideRequests');

    try {
      // جلب البيانات مع الفلترة والترتيب
      final query = db.orderByChild('riderId').equalTo(uid);
      final snap = await query.get();

      if (!snap.exists || snap.value == null) {
        debugPrint("لا توجد رحلات لهذا المستخدم");
        return []; // إرجاع قائمة فارغة فوراً ليتوقف التحميل
      }

      final dataMap = Map<dynamic, dynamic>.from(snap.value as Map);
      final List<Map<dynamic, dynamic>> list = [];

      dataMap.forEach((key, value) {
        final rideData = Map<dynamic, dynamic>.from(value as Map);
        rideData['_id'] = key;
        list.add(rideData);
      });

      // الترتيب: الأحدث يظهر في الأعلى
      list.sort((a, b) {
        var dateA = int.tryParse(a['createdAt'].toString()) ?? 0;
        var dateB = int.tryParse(b['createdAt'].toString()) ?? 0;
        return dateB.compareTo(dateA); // من الأحدث (الرقم الأكبر) للأقدم
      });
      return list;
    } catch (e) {
      debugPrint("خطأ في جلب البيانات من Firebase: $e");
      return []; // إرجاع قائمة فارغة في حال حدوث خطأ لمنع التعليق
    }
  }

  // دالة ذكية ومترجمة بالكامل لحالة الرحلة
  String _getTranslatedStatus(String status, AppLocalizations locale) {
    switch (status.toLowerCase()) {
      case 'searching':
      case 'waiting':
        return locale.noBidsYet; // "في انتظار عروض السائقين"
      case 'accepted':
        return locale.bidAccepted; // "تم قبول العرض"
      case 'finished':
      case 'completed':
      case 'ended':
        return locale.tripCompleted; // "رحلة مكتملة" (المفتاح الجديد)
      case 'cancelled':
        return locale.tripCancelled; // "ملغية" (المفتاح الجديد)
      default:
        return status;
    }
  }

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
          locale.history,
          style: const TextStyle(
            color: Color(0xFFC6A75E),
            fontWeight: FontWeight.bold,
            fontFamily: 'Vazirmatn',
          ),
        ),
      ),
      body: FutureBuilder<List<Map<dynamic, dynamic>>>(
        future: _ridesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFC6A75E)),
            );
          }

          final rides = snapshot.data ?? [];
          if (rides.isEmpty) {
            return _buildEmptyState(locale);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: rides.length,
            itemBuilder: (context, index) =>
                _buildRideCard(rides[index], locale, context),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations locale) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history_outlined,
            size: 80,
            color: Colors.white.withOpacity(0.1),
          ),
          const SizedBox(height: 16),
          Text(
            locale.noRideHistory,
            style: const TextStyle(color: Colors.white54),
          ),
        ],
      ),
    );
  }

  Widget _buildRideCard(
    Map<dynamic, dynamic> data,
    AppLocalizations locale,
    BuildContext context,
  ) {
    final pickup = data['pickup']?['address'] ?? locale.pickupLocation;
    final dropoff = data['dropoff']?['address'] ?? '—';
    final status = data['status'] ?? 'searching';
    final fare = data['proposedFare']?.toString() ?? '0';
    final currentLocaleCode = Localizations.localeOf(context).languageCode;

    String dateStr = "";
    if (data['createdAt'] != null) {
      var rawDate = data['createdAt'];

      // الحالة 1: إذا كان التاريخ مخزناً كرقم (Timestamp) - وهو الصحيح
      if (rawDate is int) {
        final dt = DateTime.fromMillisecondsSinceEpoch(rawDate);
        dateStr = DateFormat(
          'yyyy-MM-dd – kk:mm',
          currentLocaleCode,
        ).format(dt);
      }
      // الحالة 2: إذا كان مخزناً كنص (String) - لتجنب الانهيار
      else if (rawDate is String) {
        // محاولة تحويله لرقم إذا كان نصاً رقمياً "123456"
        int? parsedInt = int.tryParse(rawDate);
        if (parsedInt != null) {
          final dt = DateTime.fromMillisecondsSinceEpoch(parsedInt);
          dateStr = DateFormat(
            'yyyy-MM-dd – kk:mm',
            currentLocaleCode,
          ).format(dt);
        } else {
          // إذا كان نصاً عادياً مثل "2026-03-11" نعرض أول 16 حرف منه
          dateStr = rawDate.length > 16 ? rawDate.substring(0, 16) : rawDate;
        }
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1F22),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFC6A75E).withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                dateStr,
                style: const TextStyle(color: Colors.white38, fontSize: 11),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFC6A75E).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _getTranslatedStatus(status, locale),
                  style: const TextStyle(
                    color: Color(0xFFC6A75E),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildLocationRow(Icons.trip_origin, pickup, Colors.blue),
          const Padding(
            padding: EdgeInsets.only(left: 9),
            child: SizedBox(
              height: 10,
              child: VerticalDivider(color: Colors.white10, width: 1),
            ),
          ),
          _buildLocationRow(Icons.location_on, dropoff, Colors.red),
          const Divider(color: Colors.white10, height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${data['route']?['distanceText'] ?? ""} · ${data['route']?['durationText'] ?? ""}',
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
              Text(
                '${locale.estimatedPrice}: $fare',
                style: const TextStyle(
                  color: Color(0xFFC6A75E),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationRow(IconData icon, String address, Color iconColor) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            address,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
