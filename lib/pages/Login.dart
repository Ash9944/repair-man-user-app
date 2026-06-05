import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:repair_man_test/api/httpRequests.dart';
import 'package:repair_man_test/common/snackbar.dart';
import 'package:repair_man_test/models/user.model.dart';
import 'package:repair_man_test/ui/app_components.dart';

class Login extends StatefulWidget {
  final Future<void> Function(String token, User user) onLoginSucess;
  const Login({super.key, required this.onLoginSucess});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> with TickerProviderStateMixin {
  final _phoneController = TextEditingController();
  late AnimationController _fadeCtrl;
  late AnimationController _slideCtrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;
  bool _isLoading = false;
  String _countryCode = '+91';

  static const _codes = ['+1', '+44', '+91', '+61', '+971'];

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _slideCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));

    _fade = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn));
    _slide =
        Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero).animate(
            CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOutCubic));

    _fadeCtrl.forward();
    _slideCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _slideCtrl.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _continue() async {
    try {
      if (_phoneController.text.trim().length != 10) {
        throw Exception('Please enter a valid 10-digit phone number');
      }
      setState(() => _isLoading = true);

      final api = await ApiClient.create();
      final response = await api.post(
        '/auth/generate/otp',
        data: {
          'phoneNumber': _phoneController.text.trim(),
          'countryCode': _countryCode,
        },
      );

      if (response.data != 'true') throw Exception('Failed to send OTP');

      setState(() => _isLoading = false);
      Navigator.pushNamed(context, '/otp', arguments: {
        'phoneNumber': _phoneController.text.trim(),
        'onVerificationSuccess': widget.onLoginSucess,
      });
    } catch (e) {
      setState(() => _isLoading = false);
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
            child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 48),

                      // ── Header ──
                      Center(
                        child: Column(
                          children: [
                            AppGlowIcon(
                              icon: Icons.car_crash_outlined,
                              size: 40,
                              containerSize: 80,
                            ),
                            const SizedBox(height: 28),
                            AppGradientText(
                              'Welcome Back',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Sign in to get roadside help fast',
                              style: TextStyle(
                                fontSize: 15,
                                color: AppColors.subtext,
                                height: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 48),

                      // ── Phone Input Card ──
                      AppCard(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const AppTitleLabel('PHONE NUMBER'),
                            const SizedBox(height: 16),

                            Row(
                              children: [
                                // Country code picker
                                Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                        color: AppColors.cardBorder,
                                        width: 1.5),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 2),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _countryCode,
                                      dropdownColor: AppColors.card,
                                      icon: const Icon(Icons.expand_more,
                                          color: AppColors.primary, size: 18),
                                      style: const TextStyle(
                                        color: AppColors.text,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      items: _codes
                                          .map((c) => DropdownMenuItem(
                                              value: c, child: Text(c)))
                                          .toList(),
                                      onChanged: (v) {
                                        if (v != null) {
                                          setState(() => _countryCode = v);
                                        }
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),

                                // Phone number field
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                          color: AppColors.cardBorder,
                                          width: 1.5),
                                    ),
                                    child: TextField(
                                      controller: _phoneController,
                                      keyboardType: TextInputType.phone,
                                      style: const TextStyle(
                                        color: AppColors.text,
                                        fontSize: 17,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 1.5,
                                      ),
                                      decoration: const InputDecoration(
                                        hintText: '0000 000 000',
                                        hintStyle: TextStyle(
                                          color: AppColors.subtext,
                                          fontWeight: FontWeight.normal,
                                          letterSpacing: 1,
                                        ),
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.symmetric(
                                            horizontal: 16, vertical: 16),
                                      ),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                        LengthLimitingTextInputFormatter(10),
                                      ],
                                      onSubmitted: (_) => _continue(),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 24),
                            AppPrimaryButton(
                              label: 'Continue',
                              onPressed: _continue,
                              isLoading: _isLoading,
                              icon: Icons.arrow_forward_rounded,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // ── Feature highlights ──
                      Row(
                        children: [
                          _FeatureChip(
                              icon: Icons.flash_on_rounded, label: 'Fast'),
                          const SizedBox(width: 10),
                          _FeatureChip(
                              icon: Icons.verified_rounded,
                              label: 'Verified'),
                          const SizedBox(width: 10),
                          _FeatureChip(
                              icon: Icons.location_on_rounded,
                              label: 'Nearby'),
                        ],
                      ),

                      const SizedBox(height: 36),
                      const Center(child: AppTermsText()),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _FeatureChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder, width: 1),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(height: 5),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.subtextLight,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
