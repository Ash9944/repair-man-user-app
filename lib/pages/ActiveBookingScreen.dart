import 'dart:async';
import 'package:flutter/material.dart';
import 'package:repair_man_test/api/booking_service.dart';
import 'package:repair_man_test/models/booking.model.dart';
import 'package:repair_man_test/ui/app_components.dart';

class ActiveBookingScreen extends StatefulWidget {
  const ActiveBookingScreen({super.key});
  @override
  State<ActiveBookingScreen> createState() => _ActiveBookingScreenState();
}

class _ActiveBookingScreenState extends State<ActiveBookingScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseCtrl;

  Timer? _pollTimer;
  Timer? _clockTimer;
  late String _bookingId;
  MechanicModel? _mechanic;

  int _elapsedSeconds = 0;
  bool _didInit = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat(reverse: true);

    _clockTimer =
        Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSeconds++);
    });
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
        Timer.periodic(const Duration(seconds: 8), (_) => _checkStatus());
  }

  Future<void> _checkStatus() async {
    try {
      final booking = await BookingService.getBookingStatus(_bookingId);
      if (!mounted) return;
      if (booking.bookingStatus == BookingStatus.completed) {
        _pollTimer?.cancel();
        _clockTimer?.cancel();
        Navigator.pushReplacementNamed(
          context,
          '/booking/invoice',
          arguments: {
            'bookingId': _bookingId,
            'booking': booking,
            'mechanic': booking.mechanic ?? _mechanic,
          },
        );
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _clockTimer?.cancel();
    _pulseCtrl.dispose();
    super.dispose();
  }

  String get _elapsed {
    final m = (_elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          const AppBackgroundBlobs(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 24),

                  // Status
                  const AppStatusBadge(
                    label: 'JOB IN PROGRESS',
                    color: AppColors.primary,
                    icon: Icons.build_rounded,
                  ),
                  const SizedBox(height: 28),

                  // Live timer card
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                        vertical: 28, horizontal: 24),
                    gradient: AppGradients.primaryTint(opacity: 0.06),
                    shadows: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.12),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                    child: Column(
                      children: [
                        AnimatedBuilder(
                          animation: _pulseCtrl,
                          builder: (_, __) => Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              gradient: AppGradients.primary,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(
                                      0.3 + _pulseCtrl.value * 0.25),
                                  blurRadius: 24 + _pulseCtrl.value * 16,
                                  spreadRadius: 4,
                                ),
                              ],
                            ),
                            child: const Icon(Icons.build_rounded,
                                color: AppColors.bg, size: 36),
                          ),
                        ),
                        const SizedBox(height: 20),
                        AppGradientText(
                          _elapsed,
                          style: const TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text('Job duration',
                            style: TextStyle(
                                color: AppColors.subtext, fontSize: 13)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Mechanic card
                  if (_mechanic != null)
                    AppCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppTitleLabel('YOUR MECHANIC'),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient:
                                      AppGradients.primaryTint(opacity: 0.15),
                                  border: Border.all(
                                      color: AppColors.primary.withOpacity(0.3)),
                                ),
                                child: const Icon(Icons.person_rounded,
                                    color: AppColors.primary, size: 26),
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
                                    Row(
                                      children: [
                                        const Icon(Icons.star_rounded,
                                            color: Color(0xFFFFD54F), size: 13),
                                        const SizedBox(width: 3),
                                        Text(
                                            _mechanic!.rating
                                                .toStringAsFixed(1),
                                            style: const TextStyle(
                                                color: AppColors.subtext,
                                                fontSize: 12)),
                                        Text(
                                            ' · ${_mechanic!.completedJobs} jobs',
                                            style: const TextStyle(
                                                color: AppColors.subtext,
                                                fontSize: 12)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              if (_mechanic!.phone != null)
                                _ActionButton(
                                    icon: Icons.call_rounded,
                                    label: 'Call',
                                    onTap: () {}),
                            ],
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Timeline
                  AppCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AppTitleLabel('PROGRESS'),
                        const SizedBox(height: 16),
                        _TimelineItem(
                            icon: Icons.check_circle_rounded,
                            color: AppColors.success,
                            label: 'Booking confirmed',
                            done: true),
                        _TimelineItem(
                            icon: Icons.vpn_key_rounded,
                            color: AppColors.success,
                            label: 'OTP verified — job started',
                            done: true),
                        _TimelineItem(
                            icon: Icons.build_rounded,
                            color: AppColors.primary,
                            label: 'Work in progress…',
                            active: true),
                        _TimelineItem(
                            icon: Icons.receipt_long_rounded,
                            color: AppColors.subtext,
                            label: 'Invoice & payment',
                            isLast: true),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Info note
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: AppColors.primary.withOpacity(0.15)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline_rounded,
                            color: AppColors.primary, size: 18),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'You\'ll receive an invoice when the mechanic completes the job.',
                            style: TextStyle(
                                color: AppColors.subtextLight,
                                fontSize: 12,
                                height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ActionButton(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          gradient: AppGradients.primaryTint(opacity: 0.12),
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: AppColors.primary.withOpacity(0.25), width: 1),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 16),
            const SizedBox(width: 5),
            Text(label,
                style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final bool done;
  final bool active;
  final bool isLast;
  const _TimelineItem({
    required this.icon,
    required this.color,
    required this.label,
    this.done = false,
    this.active = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: (done || active)
                    ? color.withOpacity(0.15)
                    : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                    color: (done || active) ? color : AppColors.cardBorder,
                    width: 1.5),
              ),
              child: Icon(icon,
                  color: (done || active) ? color : AppColors.subtext,
                  size: 14),
            ),
            if (!isLast)
              Container(
                  width: 1.5,
                  height: 24,
                  color: done
                      ? AppColors.success.withOpacity(0.3)
                      : AppColors.cardBorder),
          ],
        ),
        const SizedBox(width: 12),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            label,
            style: TextStyle(
              color: active
                  ? AppColors.text
                  : done
                      ? AppColors.subtextLight
                      : AppColors.subtext,
              fontSize: 13,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
