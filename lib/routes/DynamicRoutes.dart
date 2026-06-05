import 'package:flutter/material.dart';
import 'package:repair_man_test/models/user.model.dart';
import 'package:repair_man_test/pages/ActiveBookingScreen.dart';
import 'package:repair_man_test/pages/BookingOTPScreen.dart';
import 'package:repair_man_test/pages/HomeBottomNavigation.dart';
import 'package:repair_man_test/pages/InvoiceScreen.dart';
import 'package:repair_man_test/pages/Otp.dart';
import 'package:repair_man_test/pages/SearchMechanics.dart';
import 'package:repair_man_test/pages/WaitingForMechanicScreen.dart';

// ── Shared slide transition builder ──────────────────────────
Widget Function(
        BuildContext, Animation<double>, Animation<double>, Widget)
    get _slide => (_, anim, __, child) {
          final tween = Tween(
                  begin: const Offset(1.0, 0.0), end: Offset.zero)
              .chain(CurveTween(curve: Curves.easeInOut));
          return SlideTransition(
              position: anim.drive(tween), child: child);
        };

Widget Function(
        BuildContext, Animation<double>, Animation<double>, Widget)
    get _fade => (_, anim, __, child) =>
        FadeTransition(opacity: anim, child: child);

Route<dynamic> generateRoute(RouteSettings settings) {
  switch (settings.name) {

    // ── Auth ─────────────────────────────────────────────────
    case '/otp':
      final args = settings.arguments as Map<String, dynamic>;
      return PageRouteBuilder(
        settings: settings,
        pageBuilder: (_, __, ___) => OTPScreen(
          phoneNumber: args['phoneNumber'] as String,
          onVerificationSuccess:
              args['onVerificationSuccess'] as Future<void> Function(String, dynamic),
        ),
        transitionsBuilder: _slide,
      );

    // ── Home shell ───────────────────────────────────────────
    case '/home':
      return PageRouteBuilder(
        settings: settings,
        pageBuilder: (_, __, ___) => const HomeBottomNavigation(),
        transitionsBuilder: _fade,
        transitionDuration: const Duration(milliseconds: 400),
      );

    // ── Booking flow ─────────────────────────────────────────

    // 1. Loading → Mechanic list
    case '/search/mechanics':
      return PageRouteBuilder(
        settings: settings,
        pageBuilder: (_, __, ___) => const LoaderPage(),
        transitionsBuilder: _slide,
      );

    // 2. Waiting for mechanic to accept
    case '/booking/waiting':
      return PageRouteBuilder(
        settings: settings,
        pageBuilder: (_, __, ___) => const WaitingForMechanicScreen(),
        transitionsBuilder: _slide,
      );

    // 3. Customer OTP screen (show to mechanic to start job)
    case '/booking/otp':
      return PageRouteBuilder(
        settings: settings,
        pageBuilder: (_, __, ___) => const BookingOTPScreen(),
        transitionsBuilder: _slide,
      );

    // 4. Active job — polls until mechanic closes
    case '/booking/active':
      return PageRouteBuilder(
        settings: settings,
        pageBuilder: (_, __, ___) => const ActiveBookingScreen(),
        transitionsBuilder: _fade,
        transitionDuration: const Duration(milliseconds: 400),
      );

    // 5. Invoice — pay or raise dispute
    case '/booking/invoice':
      return PageRouteBuilder(
        settings: settings,
        pageBuilder: (_, __, ___) => const InvoiceScreen(),
        transitionsBuilder: _slide,
      );

    // ── 404 ──────────────────────────────────────────────────
    default:
      return MaterialPageRoute(
        builder: (_) => const Scaffold(
          body: Center(
            child: Text('404 — Page Not Found',
                style: TextStyle(color: Colors.white)),
          ),
        ),
      );
  }
}
