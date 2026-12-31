import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class AdminAccessService {
  const AdminAccessService();

  Future<AdminAccess> loadAccess() async {
    try {
      var token = await FirebaseAuth.instance.currentUser?.getIdTokenResult(
        true,
      );
      var role = adminRoleFromClaims(token?.claims);
      if (role != null) {
        return AdminAccess(enabled: true, role: role);
      }

      final legacyAccess = await _loadLegacyDatabaseAccess();
      try {
        await FirebaseFunctions.instanceFor(
          region: 'europe-west1',
        ).httpsCallable('syncOwnAdminClaims').call();
      } on FirebaseFunctionsException catch (error) {
        if (legacyAccess != null) {
          return legacyAccess.copyWith(
            error:
                'Temporary database fallback is active. Deploy syncOwnAdminClaims to write Custom Claims. ${error.message ?? error.code}',
          );
        }
        rethrow;
      }
      token = await FirebaseAuth.instance.currentUser?.getIdTokenResult(true);
      role = adminRoleFromClaims(token?.claims);
      if (role != null) {
        return AdminAccess(enabled: true, role: role);
      }

      if (legacyAccess != null) {
        return legacyAccess.copyWith(
          error:
              'Temporary database fallback is active. Sign out and sign in again after deploying functions so Custom Claims refresh.',
        );
      }

      return const AdminAccess.denied(
        'Admin custom claims are missing. Ask an owner to run setAdminRole for this user.',
      );
    } on FirebaseFunctionsException catch (error) {
      return AdminAccess.denied(error.message ?? error.code);
    } catch (error) {
      return AdminAccess.denied(error.toString());
    }
  }

  Future<AdminAccess?> _loadLegacyDatabaseAccess() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return null;
    }
    final snapshot = await FirebaseDatabase.instance.ref('admins/$uid').get();
    final value = snapshot.value;
    if (value is! Map || value['enabled'] != true) {
      return null;
    }
    final role = value['role']?.toString();
    const roles = {'owner', 'operations', 'finance', 'support'};
    if (!roles.contains(role)) {
      return null;
    }
    return AdminAccess(enabled: true, role: role);
  }
}

String? adminRoleFromClaims(Map<String, dynamic>? claims) {
  if (claims == null) {
    return null;
  }
  final enabled = claims['admin'] == true || claims['adminEnabled'] == true;
  final role = claims['adminRole']?.toString();
  const roles = {'owner', 'operations', 'finance', 'support'};
  return enabled && roles.contains(role) ? role : null;
}

class AdminAccess {
  const AdminAccess({required this.enabled, this.role, this.error});

  const AdminAccess.denied([this.error]) : enabled = false, role = null;

  final bool enabled;
  final String? role;
  final String? error;

  AdminAccess copyWith({bool? enabled, String? role, String? error}) {
    return AdminAccess(
      enabled: enabled ?? this.enabled,
      role: role ?? this.role,
      error: error ?? this.error,
    );
  }
}
