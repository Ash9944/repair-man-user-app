import 'package:flutter/material.dart';
import 'package:repair_man_test/api/httpRequests.dart';
import 'package:repair_man_test/common/secureStorage.dart';
import 'package:repair_man_test/common/snackbar.dart';
import 'package:repair_man_test/models/user.model.dart';
import 'package:repair_man_test/ui/app_components.dart';

class UserDetailsScreen extends StatefulWidget {
  final Future<void> Function(User userDetails) updateUserCache;
  const UserDetailsScreen({super.key, required this.updateUserCache});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();

  late AnimationController _animCtrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  bool _isSubmitting = false;
  String _selectedGender = 'Male';

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _fade = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn));
    _slide = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _dobCtrl.dispose();
    super.dispose();
  }

  void _submitForm() async {
    try {
      if (!_formKey.currentState!.validate()) return;
      if (_dobCtrl.text.isEmpty) {
        AppSnackbar.error(context, 'Please select your date of birth');
        return;
      }
      setState(() => _isSubmitting = true);

      final cachedUser = await SecureCache.fetchCachedUserDetails();
      final api = await ApiClient.create();
      final response = await api.post('/users/update/details', data: {
        'id': cachedUser?.id,
        'firstName': _firstNameCtrl.text,
        'lastName': _lastNameCtrl.text,
        'email': _emailCtrl.text,
        'dob': _dobCtrl.text,
        'gender': _selectedGender,
      });

      if (!response.data['success']) {
        throw Exception('Failed to update profile');
      }

      final modifiedUser = User.fromJson(response.data['user']);
      widget.updateUserCache(modifiedUser);
      setState(() => _isSubmitting = false);
    } catch (e) {
      setState(() => _isSubmitting = false);
      AppSnackbar.error(context, e.toString());
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary,
            onPrimary: AppColors.bg,
            surface: AppColors.card,
            onSurface: Colors.white,
          ),
          dialogTheme: const DialogThemeData(backgroundColor: AppColors.card),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _dobCtrl.text =
            '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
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
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 28),

                        // ── Header ──
                        AppGradientText(
                          'Complete Profile',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Tell us a bit about yourself",
                          style: TextStyle(
                              fontSize: 15,
                              color: AppColors.subtext,
                              height: 1.5),
                        ),

                        const SizedBox(height: 32),

                        // ── Avatar ──
                        Center(
                          child: Stack(
                            children: [
                              Container(
                                width: 96,
                                height: 96,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: AppGradients.primaryTint(
                                      opacity: 0.15),
                                  border: Border.all(
                                      color: AppColors.primary
                                          .withOpacity(0.3),
                                      width: 2),
                                ),
                                child: const Icon(Icons.person_rounded,
                                    size: 48, color: AppColors.subtext),
                              ),
                              Positioned(
                                bottom: 2,
                                right: 2,
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    gradient: AppGradients.primary,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primary
                                            .withOpacity(0.4),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(Icons.camera_alt_rounded,
                                      size: 14, color: AppColors.bg),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        // ── Form Card ──
                        AppCard(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: AppInputField(
                                      label: 'FIRST NAME',
                                      hint: 'John',
                                      controller: _firstNameCtrl,
                                      icon: Icons.person_outline_rounded,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: AppInputField(
                                      label: 'LAST NAME',
                                      hint: 'Doe',
                                      controller: _lastNameCtrl,
                                      icon: Icons.person_outline_rounded,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              AppInputField(
                                label: 'EMAIL',
                                hint: 'john@email.com',
                                controller: _emailCtrl,
                                icon: Icons.alternate_email_rounded,
                                keyboardType: TextInputType.emailAddress,
                                validator: (v) {
                                  if (v == null || v.isEmpty) {
                                    return 'Email is required';
                                  }
                                  if (!v.contains('@')) {
                                    return 'Enter a valid email';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 20),

                              // DOB picker
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'DATE OF BIRTH',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  GestureDetector(
                                    onTap: _selectDate,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 16),
                                      decoration: BoxDecoration(
                                        color: AppColors.surface,
                                        borderRadius:
                                            BorderRadius.circular(14),
                                        border: Border.all(
                                            color: AppColors.cardBorder,
                                            width: 1.5),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                              Icons.calendar_today_rounded,
                                              color: AppColors.subtext,
                                              size: 20),
                                          const SizedBox(width: 12),
                                          Text(
                                            _dobCtrl.text.isEmpty
                                                ? 'Select date of birth'
                                                : _dobCtrl.text,
                                            style: TextStyle(
                                              fontSize: 15,
                                              color: _dobCtrl.text.isEmpty
                                                  ? AppColors.subtext
                                                  : AppColors.text,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 20),

                              // Gender selector
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'GENDER',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: ['Male', 'Female', 'Other']
                                        .map((g) => Expanded(
                                              child: Padding(
                                                padding: EdgeInsets.only(
                                                    right: g != 'Other'
                                                        ? 10
                                                        : 0),
                                                child: _GenderOption(
                                                  gender: g,
                                                  isSelected:
                                                      _selectedGender == g,
                                                  onTap: () => setState(() =>
                                                      _selectedGender = g),
                                                ),
                                              ),
                                            ))
                                        .toList(),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),

                        AppPrimaryButton(
                          label: 'Complete Registration',
                          onPressed: _submitForm,
                          isLoading: _isSubmitting,
                          icon: Icons.check_circle_outline_rounded,
                        ),

                        const SizedBox(height: 32),
                      ],
                    ),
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

class _GenderOption extends StatelessWidget {
  final String gender;
  final bool isSelected;
  final VoidCallback onTap;

  const _GenderOption({
    required this.gender,
    required this.isSelected,
    required this.onTap,
  });

  IconData get _icon {
    switch (gender) {
      case 'Female':
        return Icons.female_rounded;
      case 'Other':
        return Icons.transgender_rounded;
      default:
        return Icons.male_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.1)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color:
                isSelected ? AppColors.primary : AppColors.cardBorder,
            width: isSelected ? 2 : 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(_icon,
                color: isSelected ? AppColors.primary : AppColors.subtext,
                size: 26),
            const SizedBox(height: 6),
            Text(
              gender,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color:
                    isSelected ? AppColors.primary : AppColors.subtext,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
