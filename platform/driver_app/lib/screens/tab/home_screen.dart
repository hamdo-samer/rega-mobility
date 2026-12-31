import 'dart:async';
import 'dart:ui';

import 'package:driver_app/brand_colors.dart';
import 'package:driver_app/driver_info.dart';
import 'package:driver_app/helper/helper_functions.dart';
import 'package:driver_app/localization/app_localizations.dart';
import 'package:driver_app/mapStyleCustom.dart';
import 'package:driver_app/map_info.dart';
import 'package:driver_app/pushNotificationSystem/push_notification_system.dart';
import 'package:driver_app/screens/driver_documents_upload_screen.dart';
import 'package:driver_app/screens/tab/earnings_screen.dart';
import 'package:driver_app/screens/tab/profile_screen.dart';
import 'package:driver_app/screens/tab/trips_screen.dart';
import 'package:driver_app/screens/wallet_screen.dart';
import 'package:driver_app/services/driver_connection_manager.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.driverData = const {}});

  final Map<dynamic, dynamic> driverData;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Completer<GoogleMapController> _mapCompleter =
      Completer<GoogleMapController>();
  final HelperFunctions _helperFunctions = HelperFunctions();
  GoogleMapController? _mapController;
  double _mapBottomPadding = 230;

  @override
  void initState() {
    super.initState();
    _startPushNotificationSystem();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  void _startPushNotificationSystem() {
    final pushNotificationSystem = PushNotificationSystem();
    pushNotificationSystem.saveFCMToken();
    pushNotificationSystem.listenForNewNotification(context);
  }

  Future<void> _centerOnDriver() async {
    var position = driverLivePosition;
    if (position == null) {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }

      position = await Geolocator.getCurrentPosition();
      driverLivePosition = position;
    }

    final target = LatLng(position.latitude, position.longitude);
    await _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(CameraPosition(target: target, zoom: 16)),
    );
    await _helperFunctions.retrieveDriverData();
  }

  void _openDrawer() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: context.tr('driver_menu'),
      barrierColor: Colors.black.withValues(alpha: 0.56),
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: _DriverCommandDrawer(driverData: widget.driverData),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final offset =
            Tween<Offset>(begin: const Offset(-1, 0), end: Offset.zero).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            );
        return SlideTransition(position: offset, child: child);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final manager = context.watch<DriverConnectionManager>();
    final pendingRideRequestId = manager.pendingRideRequestId;

    if (pendingRideRequestId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        final rideRequestId = manager.consumePendingRideRequestId();
        if (rideRequestId == null) {
          return;
        }
        PushNotificationSystem().fetchRideRequestData(rideRequestId, context);
      });
    }

    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            padding: EdgeInsets.only(bottom: _mapBottomPadding),
            mapType: MapType.normal,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            initialCameraPosition: defaultLocation,
            style: mapStyleCustom,
            onMapCreated: (controller) {
              _mapController = controller;
              if (!_mapCompleter.isCompleted) {
                _mapCompleter.complete(controller);
              }
              _centerOnDriver();
            },
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 14,
            left: 18,
            child: _GoldIconButton(
              icon: Icons.menu_rounded,
              onTap: _openDrawer,
              tooltip: context.tr('menu'),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 14,
            left: 92,
            right: 92,
            child: _TopEarningsBar(driverData: widget.driverData),
          ),
          Positioned(
            right: 18,
            bottom: 246,
            child: _GoldIconButton(
              icon: Icons.my_location_rounded,
              onTap: _centerOnDriver,
              tooltip: context.tr('locate'),
            ),
          ),
          _DriverStatusSheet(
            isOnline: manager.isOnline,
            onlineDuration: manager.onlineDuration,
            totalKm: manager.totalKm,
            onGoOnline: () async {
              final ok = await manager.goOnline();
              if (!ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      context.tr('location_permission_or_approval_required'),
                    ),
                  ),
                );
              }
            },
            onGoOffline: manager.goOffline,
            onHeightChanged: (height) {
              if (_mapBottomPadding != height + 24) {
                setState(() => _mapBottomPadding = height + 24);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _TopEarningsBar extends StatelessWidget {
  const _TopEarningsBar({required this.driverData});

  final Map<dynamic, dynamic> driverData;

  @override
  Widget build(BuildContext context) {
    final today =
        double.tryParse(
          (driverData['todayEarnings'] ?? driverData['earnings'] ?? 0)
              .toString(),
        ) ??
        0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          height: 58,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.48),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: SaberPalette.goldAccent.withValues(alpha: 0.34),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                context.tr('today').toUpperCase(),
                style: const TextStyle(
                  color: SaberPalette.whiteText,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '\$${today.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: SaberPalette.goldAccent,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DriverStatusSheet extends StatefulWidget {
  const _DriverStatusSheet({
    required this.isOnline,
    required this.onlineDuration,
    required this.totalKm,
    required this.onGoOnline,
    required this.onGoOffline,
    required this.onHeightChanged,
  });

  final bool isOnline;
  final Duration onlineDuration;
  final double totalKm;
  final Future<void> Function() onGoOnline;
  final Future<void> Function() onGoOffline;
  final ValueChanged<double> onHeightChanged;

  @override
  State<_DriverStatusSheet> createState() => _DriverStatusSheetState();
}

class _DriverStatusSheetState extends State<_DriverStatusSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  static const double _height = 218;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    )..repeat();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.onHeightChanged(_height);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        height: _height,
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
        decoration: const BoxDecoration(
          color: SaberPalette.cardGrey,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          boxShadow: [
            BoxShadow(
              color: Color(0x55000000),
              blurRadius: 24,
              offset: Offset(0, -8),
            ),
          ],
        ),
        child: widget.isOnline ? _buildOnline() : _buildOffline(context),
      ),
    );
  }

  Widget _buildOffline(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: 46,
          height: 4,
          margin: const EdgeInsets.only(left: 140, right: 140, bottom: 22),
          decoration: BoxDecoration(
            color: SaberPalette.goldAccent.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(99),
          ),
        ),
        Text(
          context.tr('ready_premium_requests'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: SaberPalette.whiteText,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFDF8D), SaberPalette.goldAccent],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: SaberPalette.goldAccent.withValues(alpha: 0.38),
                blurRadius: 18,
                spreadRadius: 1,
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: widget.onGoOnline,
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              foregroundColor: Colors.black,
              minimumSize: const Size.fromHeight(58),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: Text(
              context.tr('go_online'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOnline() {
    final hours = widget.onlineDuration.inHours;
    final minutes = widget.onlineDuration.inMinutes.remainder(60);

    return Row(
      children: [
        SizedBox(
          width: 112,
          height: 112,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                painter: _RadarPulsePainter(progress: _controller.value),
              );
            },
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                context.tr('searching_nearby_trips'),
                style: const TextStyle(
                  color: SaberPalette.whiteText,
                  fontSize: 17,
                  height: 1.3,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                context.tr(
                  'online_stats',
                  args: {
                    'hours': hours.toString(),
                    'minutes': minutes.toString(),
                    'km': widget.totalKm.toStringAsFixed(1),
                  },
                ),
                style: TextStyle(
                  color: SaberPalette.whiteText.withValues(alpha: 0.68),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 18),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  onPressed: widget.onGoOffline,
                  icon: const Icon(Icons.power_settings_new_rounded, size: 18),
                  label: Text(context.tr('go_offline')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFFF5A5F),
                    side: const BorderSide(color: Color(0xFFFF5A5F)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RadarPulsePainter extends CustomPainter {
  const _RadarPulsePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (var i = 0; i < 3; i++) {
      final value = (progress + i / 3) % 1;
      ring.color = SaberPalette.goldAccent.withValues(alpha: 1 - value);
      canvas.drawCircle(center, radius * value, ring);
    }

    final core = Paint()
      ..shader = const RadialGradient(
        colors: [SaberPalette.goldAccent, Color(0x004A3A16)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, 24, core);
    canvas.drawCircle(center, 7, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _RadarPulsePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _GoldIconButton extends StatelessWidget {
  const _GoldIconButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: SaberPalette.goldAccent,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.black, size: 28),
        ),
      ),
    );
  }
}

class _DriverCommandDrawer extends StatelessWidget {
  const _DriverCommandDrawer({required this.driverData});

  final Map<dynamic, dynamic> driverData;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: SafeArea(
        child: StreamBuilder<DatabaseEvent>(
          stream: FirebaseDatabase.instance
              .ref('allDrivers/${FirebaseAuth.instance.currentUser!.uid}')
              .onValue,
          builder: (context, snapshot) {
            final raw = snapshot.data?.snapshot.value;
            final liveData = raw is Map ? raw : driverData;
            final name = liveData['name']?.toString();
            final photoUrl = liveData['profilePhotoUrl']?.toString() ?? '';
            final displayName = (name == null || name.isEmpty)
                ? nameOfDriver
                : name;
            nameOfDriver = displayName;

            return Container(
              width: MediaQuery.of(context).size.width * 0.82,
              margin: const EdgeInsets.all(14),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: SaberPalette.cardGrey,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: SaberPalette.goldAccent.withValues(alpha: 0.38),
                ),
                boxShadow: const [
                  BoxShadow(color: Color(0xAA000000), blurRadius: 30),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [
                              SaberPalette.goldAccent,
                              Color(0xFF111111),
                            ],
                          ),
                          border: Border.all(color: SaberPalette.goldAccent),
                        ),
                        child: ClipOval(
                          child: photoUrl.isNotEmpty
                              ? Image.network(
                                  photoUrl,
                                  width: 62,
                                  height: 62,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.person_rounded,
                                    color: Colors.black,
                                    size: 34,
                                  ),
                                )
                              : const Icon(
                                  Icons.person_rounded,
                                  color: Colors.black,
                                  size: 34,
                                ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName.isEmpty
                                  ? context.tr('rega_driver')
                                  : displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: SaberPalette.whiteText,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF16351F),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                  color: const Color(0xFF50E078),
                                ),
                              ),
                              child: Text(
                                context.tr('approved'),
                                style: const TextStyle(
                                  color: Color(0xFF50E078),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  _DrawerTile(
                    icon: Icons.history_rounded,
                    label: context.tr('trips'),
                    screen: const TripsScreen(),
                  ),
                  _DrawerTile(
                    icon: Icons.bar_chart_rounded,
                    label: context.tr('earnings'),
                    screen: const EarningsScreen(),
                  ),
                  _DrawerTile(
                    icon: Icons.account_balance_wallet_rounded,
                    label: context.tr('wallet'),
                    screen: const WalletScreen(),
                  ),
                  _DrawerTile(
                    icon: Icons.person_pin_rounded,
                    label: context.tr('info'),
                    screen: const ProfileScreen(),
                  ),
                  const Spacer(),
                  Text(
                    FirebaseAuth.instance.currentUser?.uid ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: SaberPalette.whiteText.withValues(alpha: 0.36),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.screen,
  });

  final IconData icon;
  final String label;
  final Widget screen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: () {
          Navigator.pop(context);
          Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
        },
        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
        leading: Icon(icon, color: SaberPalette.goldAccent),
        title: Text(
          label,
          style: const TextStyle(
            color: SaberPalette.whiteText,
            fontWeight: FontWeight.w700,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: SaberPalette.goldAccent,
        ),
      ),
    );
  }
}

class DriverPendingApprovalScreen extends StatelessWidget {
  const DriverPendingApprovalScreen({
    super.key,
    required this.driverId,
    required this.status,
    this.reviewNotes = '',
  });

  final String driverId;
  final String status;
  final String reviewNotes;

  @override
  Widget build(BuildContext context) {
    final isRejected = status == 'rejected';
    return Scaffold(
      backgroundColor: SaberPalette.blackBackground,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              SaberPalette.blackBackground,
              SaberPalette.cardGrey,
              SaberPalette.blackBackground,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: SaberPalette.goldAccent,
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    isRejected
                        ? Icons.do_not_disturb_on_outlined
                        : Icons.verified_user_outlined,
                    color: SaberPalette.goldAccent,
                    size: 42,
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  context.tr('pending_welcome'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: SaberPalette.goldAccent,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'MontserratBold',
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  isRejected
                      ? context.tr('driver_rejected_message')
                      : context.tr('driver_pending_message'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: SaberPalette.whiteText,
                    fontSize: 18,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 22),
                if (reviewNotes.isNotEmpty) ...[
                  Text(
                    reviewNotes,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: SaberPalette.whiteText,
                      fontSize: 14,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: SaberPalette.goldAccent),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: const TextStyle(
                      color: SaberPalette.goldAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (isRejected) ...[
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              DriverDocumentsUploadScreen(driverId: driverId),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: SaberPalette.goldAccent,
                      foregroundColor: Colors.black,
                    ),
                    child: Text(context.tr('update_documents')),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
