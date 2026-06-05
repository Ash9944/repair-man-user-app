import 'dart:async';
import 'package:flutter/material.dart';
import 'package:repair_man_test/api/httpRequests.dart';
import 'package:repair_man_test/common/snackbar.dart';
import 'package:repair_man_test/models/user.model.dart';
import 'package:repair_man_test/ui/app_components.dart';

class OTPScreen extends StatefulWidget {
  final String phoneNumber;
  final Future<void> Function(String token, User user) onVerificationSuccess;

  const OTPScreen({
    super.key,
    required this.phoneNumber,
    required this.onVerificationSuccess,
  });

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> with TickerProviderStateMixin {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes =
      List.generate(6, (_) => FocusNode());

  late AnimationController _slideCtrl;
  late AnimationController _shakeCtrl;
  late Animation<Offset> _slide;
  late Animation<double> _shake;

  bool _isVerifying = false;
  int _remainingTime = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _shakeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));

    _slide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut));
    _shake = Tween<double>(begin: 0, end: 10).animate(
        CurvedAnimation(parent: _shakeCtrl, curve: Curves.elasticIn));

    _slideCtrl.forward();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remainingTime > 0) {
        setState(() => _remainingTime--);
      } else {
        t.cancel();
      }
    });
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    _shakeCtrl.dispose();
    _timer?.cancel();
    for (var c in _controllers) c.dispose();
    for (var n in _focusNodes) n.dispose();
    super.dispose();
  }

  void _verifyOTP() async {
    try {
      final otp = _controllers.map((c) => c.text).join();
      if (otp.length != 6) throw Exception('Please enter the complete 6-digit code');

      setState(() => _isVerifying = true);
      final api = await ApiClient.create();
      final response = await api.dio.post(
        '/auth/verify/otp',
        data: {'phoneNumber': widget.phoneNumber, 'code': otp},
      );

      if (response.data['token'] == null) throw Exception('Verification failed');

      final user = User.fromJson(response.data['user']);
      widget.onVerificationSuccess(response.data['token'], user);
      setState(() => _isVerifying = false);
      AppSnackbar.success(context, 'Logged in successfully!');
      Navigator.of(context).pop();
    } catch (e) {
      setState(() => _isVerifying = false);
      _shakeCtrl.forward(from: 0);
      AppSnackbar.error(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          const AppBackgroundBlobs(),
          SafeArea(
            child: SlideTransition(
              position: _slide,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    AppBackButton(),
                    const SizedBox(height: 36),

                    // ── Title ──
                    AppGradientText(
                      'Verify Code',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.subtext,
                            height: 1.5),
                        children: [
                          const TextSpan(text: 'A 6-digit code was sent to\n'),
                          TextSpan(
                            text:
                                '${_controllers.isNotEmpty ? '' : ''}${widget.phoneNumber}',
                            style: const TextStyle(
                              color: AppColors.text,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 44),

                    // ── OTP boxes ──
                    AppCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          const AppTitleLabel('ENTER CODE'),
                          const SizedBox(height: 20),

                          AnimatedBuilder(
                            animation: _shake,
                            builder: (context, child) => Transform.translate(
                              offset: Offset(_shake.value, 0),
                              child: child,
                            ),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: List.generate(
                                6,
                                (i) => OTPBox(
                                  controller: _controllers[i],
                                  focusNode: _focusNodes[i],
                                  onChanged: (val) {
                                    if (val.isNotEmpty && i < 5) {
                                      _focusNodes[i + 1].requestFocus();
                                    }
                                    if (val.isEmpty && i > 0) {
                                      _focusNodes[i - 1].requestFocus();
                                    }
                                    // Auto-verify when all filled
                                    if (i == 5 && val.isNotEmpty) {
                                      _verifyOTP();
                                    }
                                  },
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 28),
                          AppPrimaryButton(
                            label: 'Verify Code',
                            onPressed: _verifyOTP,
                            isLoading: _isVerifying,
                            icon: Icons.verified_rounded,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // ── Resend ──
                    Center(
                      child: _remainingTime > 0
                          ? RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                    fontSize: 14, color: AppColors.subtext),
                                children: [
                                  const TextSpan(text: 'Resend code in  '),
                                  TextSpan(
                                    text:
                                        '0:${_remainingTime.toString().padLeft(2, '0')}',
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : TextButton(
                              onPressed: () {
                                setState(() => _remainingTime = 60);
                                _startTimer();
                              },
                              style: TextButton.styleFrom(
                                  foregroundColor: AppColors.primary),
                              child: const Text(
                                'Resend Code',
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
