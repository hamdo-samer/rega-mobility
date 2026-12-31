import 'package:driver_app/localization/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

String firebaseAuthErrorMessage(
  BuildContext context,
  FirebaseAuthException exception,
) {
  return context.tr(_authErrorKeys[exception.code] ?? 'auth_unknown');
}

String driverRecordNotFoundMessage(BuildContext context) {
  return context.tr('driver_record_not_found');
}

const Map<String, String> _authErrorKeys = {
  'invalid-email': 'auth_invalid_email',
  'user-not-found': 'auth_user_not_found',
  'wrong-password': 'auth_wrong_password',
  'invalid-credential': 'auth_invalid_credential',
  'email-already-in-use': 'auth_email_already_in_use',
  'phone-already-in-use': 'auth_phone_already_in_use',
  'phone-reservation-failed': 'phone_reservation_failed',
  'weak-password': 'auth_weak_password',
  'too-many-requests': 'auth_too_many_requests',
  'network-request-failed': 'auth_network_request_failed',
  'operation-not-allowed': 'auth_operation_not_allowed',
};
