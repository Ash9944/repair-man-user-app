import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:repair_man_test/api/booking_service.dart';
import 'package:repair_man_test/models/booking.model.dart';
import 'package:repair_man_test/ui/app_components.dart';

class BookingOTPScreen extends StatefulWidget {
  const BookingOTPScreen({super.key});
  @override
  State<BookingOTPScreen> createState() => _BookingOTPScreenState();
}

class _BookingOTPScreenState extends State<BookingOTPScreen>
    with TickerProviderStateMixin {
  late AnimationController _glowCtrl;
  late Animation<double> _glow;

  Timer? _pollTimer;
  late String _bookingId;
  MechanicModel? _mechanic;
  String _otp = '----';
  bool _loadingOTP = true;
  bool _didInit = false;

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat(reverse: true);
    _glow = Tween<double>(begin: 0.3, end: 0.8)
        .animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));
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
    _fetchOTP();
    _startPolling();
  }

  Future<void> _fetchOTP() async {
    try {
      final otp = await BookingService.getBookingOTP(_bookingId);
      if (!mounted) return;
      setState(() {
        _otp = otp.isNotEmpty ? otp : '????';
        _loadingOTP = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _otp = '----';
        _loadingOTP = false;
      });
    }
  }

  void _startPolling() {
    _pollTimer =
        Timer.periodic(const Duration(seconds: 5), (_) => _checkStatus());
  }

  Future<void> _checkStatus() async {
    try {
      final booking = await BookingService.getBookingStatus(_bookingId);
      if (!mounted) return;
      if (booking.bookingStatus == BookingStatus.inProgress) {
        _pollTimer?.cancel();
        Navigator.pushReplacementNamed(
          context,
          '/booking/active',
          arguments: {
            'bookingId': _bookingId,
            'mechanic': booking.mechanic ?? _mechanic,
          },
        );
      }
    } catch (_) {}
  }

  void _copyOTP() {
    Clipboard.setData(ClipboardData(text: _otp));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('OTP copied to clipboard'),
        backgroundColor: AppColors.card,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _glowCtrl.dispose();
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 24),

                  // Status badge
                  const AppStatusBadge(
                    label: 'MECHANIC ON THE WAY',
                    color: AppColors.success,
                    icon: Icons.directions_car_rounded,
                  ),
                  const SizedBox(height: 32),

                  // OTP display
                  AppGradientText(
                    'Your Job OTP',
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Share this code with the mechanic\nto start the job',
                    style: TextStyle(
                        color: AppColors.subtext, fontSize: 14, height: 1.5),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 36),

                  // OTP card with glow
                  AnimatedBuilder(
                    animation: _glow,
                    builder: (_, __) => Container(
                      decoration: BoxDecoration(
                        gradient: AppGradients.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                            color: AppColors.primary.withOpacity(0.4),
                            width: 2),
                        boxShadow: [
                          BoxShadow(
                            color:
                                AppColors.primary.withOpacity(_glow.value * 0.3),
                            blurRadius: 30,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(
                          vertical: 32, horizontal: 24),
                      child: Column(
                        children: [
                          const AppTitleLabel('SHOW THIS TO THE MECHANIC'),
                          const SizedBox(height: 20),
                          _loadingOTP
                              ? const CircularProgressIndicator(
                                  color: AppColors.primary, strokeWidth: 2)
                              : Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: _otp.split('').map((c) => _OTPDigit(c)).toList(),
                                ),
                          const SizedBox(height: 20),
                          GestureDetector(
                            onTap: _copyOTP,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: AppColors.primary.withOpacity(0.2)),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.copy_rounded,
                                      color: AppColors.primary, size: 14),
                                  SizedBox(width: 6),
                                  Text('Copy OTP',
                                      style: TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Mechanic info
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
                                Row(
                                  children: [
                                    const Icon(Icons.star_rounded,
                                        color: Color(0xFFFFD54F), size: 14),
                                    const SizedBox(width: 3),
                                    Text(
                                        _mechanic!.rating.toStringAsFixed(1),
                                        style: const TextStyle(
                                            color: AppColors.subtextLight,
                                            fontSize: 12)),
                                    const SizedBox(width: 8),
                                    Text('· ${_mechanic!.completedJobs} jobs',
                                        style: const TextStyle(
                                            color: AppColors.subtext,
                                            fontSize: 12)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (_mechanic!.phone != null)
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                gradient: AppGradients.primaryTint(opacity: 0.12),
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: AppColors.primary.withOpacity(0.25)),
                              ),
                              child: const Icon(Icons.call_rounded,
                                  color: AppColors.primary, size: 18),
                            ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),

                  // Timeline
                  AppCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AppTitleLabel('JOB TIMELINE'),
                        const SizedBox(height: 16),
                        _TimelineStep(
                            icon: Icons.check_circle_rounded,
                            color: AppColors.success,
                            label: 'Booking confirmed',
                            done: true),
                        _TimelineStep(
                            icon: Icons.directions_car_rounded,
                            color: AppColors.success,
                            label: 'Mechanic on the way',
                            done: true),
                        _TimelineStep(
                            icon: Icons.vpn_key_rounded,
                            color: AppColors.primary,
                            label: 'Waiting for OTP verification',
                            active: true),
                        _TimelineStep(
                            icon: Icons.build_rounded,
                            color: AppColors.subtext,
                            label: 'Job in progress'),
                        _TimelineStep(
                            icon: Icons.receipt_long_rounded,
                            color: AppColors.subtext,
                            label: 'Invoice & payment',
                            isLast: true),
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

class _OTPDigit extends StatelessWidget {
  final String digit;
  const _OTPDigit(this.digit);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 64,
      decoration: BoxDecoration(
        gradient: AppGradients.primaryTint(opacity: 0.12),
        borderRadius: BorderRadius.circular(14),
        border:
            Border.all(color: AppColors.primary.withOpacity(0.4), width: 2),
      ),
      child: Center(
        child: Text(
          digit,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 30,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final bool done;
  final bool active;
  final bool isLast;

  const _TimelineStep({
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
                color: done ? AppColors.success.withOpacity(0.3) : AppColors.cardBorder,
              ),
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
