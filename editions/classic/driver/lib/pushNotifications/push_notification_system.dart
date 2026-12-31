import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:rega_driver_app/models/ride_request_details.dart'; // الملف الذي أنشأناه لحل الخطأ
import 'package:rega_driver_app/pushNotifications/notification_dialog.dart';

class PushNotificationSystem {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  // 1. توليد وحفظ التوكن الخاص بالجهاز (FCM Token) لتعريف جهاز السائق
  Future<void> generateAndSaveToken() async {
    String? registrationToken = await messaging.getToken();

    if (registrationToken != null) {
      String uid = FirebaseAuth.instance.currentUser!.uid;

      // حفظ التوكن في بيانات السائق لربط الإشعارات بحسابه
      DatabaseReference tokenRef = FirebaseDatabase.instance
          .ref()
          .child("drivers")
          .child(uid)
          .child("fcmToken");
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      await tokenRef.set(registrationToken);

      // الاشتراك في المواضيع العامة لإرسال إشعارات جماعية مستقبلاً
      messaging.subscribeToTopic("allDrivers");
      messaging.subscribeToTopic("allUsers");
    }
  }

  // 2. الاستماع للرسائل القادمة ومعالجتها حسب حالة التطبيق
  Future<void> listenForNewNotifications(BuildContext context) async {
    // الحالة الأولى: التطبيق مغلق تماماً (Terminated) وتم فتحه عن طريق الضغط على الإشعار
    FirebaseMessaging.instance.getInitialMessage().then((
      RemoteMessage? message,
    ) {
      if (message != null) {
        String rideRequestId = message.data["rideRequestId"];
        retrieveRideRequestInfo(rideRequestId, context);
      }
    });

    // الحالة الثانية: التطبيق مفتوح ونشط على الشاشة (Foreground)
    FirebaseMessaging.onMessage.listen((RemoteMessage? message) {
      if (message != null) {
        String rideRequestId = message.data["rideRequestId"];
        retrieveRideRequestInfo(rideRequestId, context);
      }
    });

    // الحالة الثالثة: التطبيق في الخلفية (Background) وتم الضغط على الإشعار
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage? message) {
      if (message != null) {
        String rideRequestId = message.data["rideRequestId"];
        retrieveRideRequestInfo(rideRequestId, context);
      }
    });
  }

  // 3. جلب بيانات الرحلة التفصيلية من Firebase قبل إظهار النافذة
  void retrieveRideRequestInfo(String rideRequestId, BuildContext context) {
    DatabaseReference rideRequestRef = FirebaseDatabase.instance
        .ref()
        .child("rideRequests")
        .child(rideRequestId);

    rideRequestRef.once().then((snap) {
      if (snap.snapshot.value != null) {
        Map data = snap.snapshot.value as Map;

        // تجهيز كائن البيانات لعرضه في الـ Dialog
        RideRequestDetails details = RideRequestDetails();
        details.rideRequestId = rideRequestId;
        details.userName = data["userName"];
        details.userPhone = data["userPhone"];
        details.pickupAddress = data["pickupAddress"];
        details.dropOffAddress = data["dropOffAddress"];

        // جلب الإحداثيات الجغرافية
        // في تطبيق السائق - تصحيح جلب الإحداثيات لتطابق ما يرسله الراكب
        details.pickupLocation = LatLng(
          double.parse(
            data["pickup"]["lat"].toString(),
          ), // التغيير من latitude لـ lat
          double.parse(
            data["pickup"]["lng"].toString(),
          ), // التغيير من longitude لـ lng
        );
        details.dropOffLocation = LatLng(
          double.parse(data["dropoff"]["lat"].toString()),
          double.parse(data["dropoff"]["lng"].toString()),
        );
        details.pickupAddress = data["pickup"]["address"];
        details.dropOffAddress = data["dropoff"]["address"];

        // إظهار نافذة الطلب للسائق مع البيانات الحقيقية
        if (!context.mounted) return;
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) => NotificationDialog(
            rideRequestDetails: details, // تمرير البيانات الكاملة
          ),
        );
      }
    });
  }
}
