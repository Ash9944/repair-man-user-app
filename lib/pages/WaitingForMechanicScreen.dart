import 'dart:async';
import 'package:flutter/material.dart';
import 'package:repair_man_test/api/booking_service.dart';
import 'package:repair_man_test/models/booking.model.dart';
import 'package:repair_man_test/ui/app_components.dart';

class WaitingForMechanicScreen extends StatefulWidget {
  const WaitingForMechanicScreen({super.key});
  @override
  State<WaitingForMechanicScreen> createState() =>
      _WaitingForMechanicScreenState();
}

class _WaitingForMechanicScreenState extends State<WaitingForMechanicScreen>
    with TickerProviderStateMixin {
  late AnimationController _dotCtrl;
  late AnimationController _ringCtrl;
  late Animation<double> _ring;

  Timer? _pollTimer;
  late String _bookingId;
  MechanicModel? _mechanic;

  bool _didInit = false;
  int _elapsed = 0; // seconds waited
  static const _timeout = 120; // cancel after 2 min

  @override
  void initState() {
    super.initState();
    _dotCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat();
    _ringCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2000))
      ..repeat();
    _ring = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _ringCtrl, curve: Curves.easeOut));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInit) return;
    _didInit = true;
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    _bookingId = args['bookingId'] as String;
    _mechanic = args['mechanic'] as MechanicModel?;
    _startPolling();
  }

  void _startPolling() {
    _pollTimer =
        Timer.periodic(const Duration(seconds: 5), (_) => _checkStatus());
  }

  Future<void> _checkStatus() async {
    _elapsed += 5;
    if (_elapsed >= _timeout) {
      _pollTimer?.cancel();
      _showTimeout();
      return;
    }
    try {
      final booking = await BookingService.getBookingStatus(_bookingId);
      if (!mounted) return;
      switch (booking.bookingStatus) {
        case BookingStatus.accepted:
          _pollTimer?.cancel();
          Navigator.pushReplacementNamed(
            context,
            '/booking/otp',
            arguments: {
              'bookingId': _bookingId,
              'mechanic': booking.mechanic ?? _mechanic,
            },
          );
          break;
        case BookingStatus.cancelled:
          _pollTimer?.cancel();
          _showCancelled();
          break;
        default:
          break;
      }
    } catch (_) {}
  }

  void _showTimeout() {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _InfoDialog(
        icon: Icons.timer_off_rounded,
        iconColor: AppColors.error,
        title: 'Request Timed Out',
        message: 'No mechanic responded in time.\nTry requesting again.',
        primaryLabel: 'Search Again',
        onPrimary: () {
          Navigator.of(context).pop();
          Navigator.of(context).pop(); // back to search
        },
        secondaryLabel: 'Go Home',
        onSecondary: () =>
            Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false),
      ),
    );
  }

  void _showCancelled() {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _InfoDialog(
        icon: Icons.cancel_rounded,
        iconColor: AppColors.error,
        title: 'Request Declined',
        message: 'The mechanic declined your request.\nLet\'s find another.',
        primaryLabel: 'Find Another',
        onPrimary: () {
          Navigator.of(context).pop();
          Navigator.of(context).pop();
        },
        secondaryLabel: 'Go Home',
        onSecondary: () =>
            Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false),
      ),
    );
  }

  void _cancelRequest() {
    _pollTimer?.cancel();
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _dotCtrl.dispose();
    _ringCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          const AppBackgroundBlobs(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  // Top bar
                  Row(
                    children: [
                      const Spacer(),
                      TextButton(
                        onPressed: _cancelRequest,
                        child: const Text('Cancel',
                            style: TextStyle(
                                color: AppColors.subtext, fontSize: 14)),
                      ),
                    ],
                  ),

                  const Spacer(),

                  // Animated rings
                  AnimatedBuilder(
                    animation: _ring,
                    builder: (_, __) => SizedBox(
                      width: 200,
                      height: 200,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          ...List.generate(3, (i) {
                            final p = (_ringCtrl.value + i * 0.33) % 1;
                            return Opacity(
                              opacity: (1 - p).clamp(0, 1) * 0.3,
                              child: Container(
                                width: 200 * p,
                                height: 200 * p,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: AppColors.primary, width: 2),
                                ),
                              ),
                            );
                          }),
                          // Center
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              gradient: AppGradients.primary,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.55),
                                  blurRadius: 32,
                                  spreadRadius: 6,
                                ),
                              ],
                            ),
                            child: const Icon(Icons.handyman_rounded,
                                color: AppColors.bg, size: 38),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  AppGradientText(
                    'Finding Your Mechanic',
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),

                  // Animated dots
                  AnimatedBuilder(
                    animation: _dotCtrl,
                    builder: (_, __) {
                      final t = _dotCtrl.value;
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (i) {
                          final phase = (t + i * 0.33) % 1;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 100),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary.withOpacity(
                                  phase < 0.5 ? 1.0 : 0.3),
                            ),
                          );
                        }),
                      );
                    },
                  ),

                  const SizedBox(height: 28),

                  // Mechanic info card (if available)
                  if (_mechanic != null)
                    AppCard(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppGradients.primaryTint(opacity: 0.15),
                              border: Border.all(
                                  color: AppColors.primary.withOpacity(0.3)),
                            ),
                            child: const Icon(Icons.person_rounded,
                                color: AppColors.primary, size: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_mechanic!.name,
                                    style: const TextStyle(
                                        color: AppColors.text,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700)),
                                Text(_mechanic!.vehicleSpecialty,
                                    style: const TextStyle(
                                        color: AppColors.subtext,
                                        fontSize: 12)),
                              ],
                            ),
                          ),
                          AppStatusBadge(
                            label: '${_mechanic!.distanceKm.toStringAsFixed(1)} km',
                            color: AppColors.primary,
                            icon: Icons.near_me_rounded,
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),

                  // Status info rows
                  AppCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        _StatusRow(
                            icon: Icons.check_circle_rounded,
                            color: AppColors.success,
                            label: 'Request sent'),
                        const SizedBox(height: 12),
                        _StatusRow(
                            icon: Icons.hourglass_top_rounded,
                            color: AppColors.primary,
                            label: 'Waiting for acceptance…',
                            animate: true),
                        const SizedBox(height: 12),
                        _StatusRow(
                            icon: Icons.radio_button_unchecked,
                            color: AppColors.subtext,
                            label: 'Job starts after OTP'),
                      ],
                    ),
                  ),

                  const Spacer(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final bool animate;
  const _StatusRow(
      {required this.icon,
      required this.color,
      required this.label,
      this.animate = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Text(label,
            style: TextStyle(
                color: animate ? AppColors.subtextLight : AppColors.subtext,
                fontSize: 13,
                fontWeight: animate ? FontWeight.w600 : FontWeight.w500)),
      ],
    );
  }
}

class _InfoDialog extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String secondaryLabel;
  final VoidCallback onSecondary;

  const _InfoDialog({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.card,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 32),
            ),
            const SizedBox(height: 16),
            Text(title,
                style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(message,
                style: const TextStyle(
                    color: AppColors.subtext, fontSize: 13, height: 1.6),
                textAlign: TextAlign.center),
            const SizedBox(height: 24),
            AppPrimaryButton(label: primaryLabel, onPressed: onPrimary),
            const SizedBox(height: 10),
            AppOutlineButton(label: secondaryLabel, onPressed: onSecondary, height: 48),
          ],
        ),
      ),
    );
  }
}
