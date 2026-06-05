import 'package:flutter/material.dart';
import 'package:repair_man_test/api/booking_service.dart';
import 'package:repair_man_test/common/snackbar.dart';
import 'package:repair_man_test/models/booking.model.dart';
import 'package:repair_man_test/ui/app_components.dart';

class InvoiceScreen extends StatefulWidget {
  const InvoiceScreen({super.key});
  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  late String _bookingId;
  MechanicModel? _mechanic;
  Invoice? _invoice;
  BookingModel? _booking;

  bool _isPaying = false;
  bool _isDisputing = false;
  bool _paid = false;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fade = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn));
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      _bookingId = args['bookingId'] as String;
      _mechanic = args['mechanic'] as MechanicModel?;
      _booking = args['booking'] as BookingModel?;
      _invoice = _booking?.invoice;
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    setState(() => _isPaying = true);
    try {
      await BookingService.payBooking(_bookingId);
      if (!mounted) return;
      setState(() {
        _isPaying = false;
        _paid = true;
      });
      _showSuccess();
    } catch (e) {
      setState(() => _isPaying = false);
      AppSnackbar.error(context, e.toString());
    }
  }

  Future<void> _dispute() async {
    final reason = await _showDisputeDialog();
    if (reason == null) return;
    setState(() => _isDisputing = true);
    try {
      await BookingService.raiseDispute(_bookingId, reason: reason);
      if (!mounted) return;
      setState(() => _isDisputing = false);
      AppSnackbar.success(
        context,
        'Dispute raised. Our team will contact you.',
      );
    } catch (e) {
      setState(() => _isDisputing = false);
      AppSnackbar.error(context, e.toString());
    }
  }

  Future<String?> _showDisputeDialog() async {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppGradientText(
                'Raise Dispute',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text(
                'Describe your concern:',
                style: TextStyle(color: AppColors.subtext, fontSize: 13),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: ctrl,
                maxLines: 3,
                style: const TextStyle(color: AppColors.text, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'e.g. Overcharged, parts not replaced…',
                  hintStyle: const TextStyle(color: AppColors.subtext),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.cardBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.cardBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: AppOutlineButton(
                      label: 'Cancel',
                      onPressed: () => Navigator.pop(context),
                      height: 46,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppPrimaryButton(
                      label: 'Submit',
                      onPressed: () => Navigator.pop(context, ctrl.text),
                      height: 46,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSuccess() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: AppGradients.primary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.4),
                      blurRadius: 24,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: AppColors.bg,
                  size: 36,
                ),
              ),
              const SizedBox(height: 20),
              const AppGradientText(
                'Payment Successful!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text(
                'Thank you for using Fixzo.\nSee you next time!',
                style: TextStyle(
                  color: AppColors.subtext,
                  fontSize: 13,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              AppPrimaryButton(
                label: 'Back to Home',
                onPressed: () => Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/home', (_) => false),
              ),
            ],
          ),
        ),
      ),
    );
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
                child: Column(
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: AppGradientText(
                              'Invoice',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (_paid)
                            const AppStatusBadge(
                              label: 'PAID',
                              color: AppColors.success,
                              icon: Icons.check_circle_rounded,
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        'Booking #${_bookingId.length > 8 ? _bookingId.substring(0, 8).toUpperCase() : _bookingId.toUpperCase()}',
                        style: const TextStyle(
                          color: AppColors.subtext,
                          fontSize: 13,
                        ),
                      ),
                    ),

                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Mechanic info
                            if (_mechanic != null)
                              AppCard(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: AppGradients.primaryTint(
                                          opacity: 0.15,
                                        ),
                                        border: Border.all(
                                          color: AppColors.primary.withOpacity(
                                            0.3,
                                          ),
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.person_rounded,
                                        color: AppColors.primary,
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _mechanic!.name,
                                          style: const TextStyle(
                                            color: AppColors.text,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          _mechanic!.vehicleSpecialty,
                                          style: const TextStyle(
                                            color: AppColors.subtext,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                            const SizedBox(height: 16),

                            // Invoice line items
                            AppCard(
                              padding: const EdgeInsets.all(20),
                              child: _invoice == null
                                  ? _buildNoInvoice()
                                  : _buildInvoiceItems(_invoice!),
                            ),

                            const SizedBox(height: 16),

                            // Dispute info
                            if (!_paid)
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.error.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: AppColors.error.withOpacity(0.15),
                                  ),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.gavel_rounded,
                                      color: AppColors.error,
                                      size: 16,
                                    ),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'If the charges seem wrong, tap "Raise Dispute" and our team will review within 24 hrs.',
                                        style: TextStyle(
                                          color: AppColors.subtext,
                                          fontSize: 11,
                                          height: 1.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),

                    // Bottom action bar
                    if (!_paid)
                      Container(
                        padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [AppColors.bg.withOpacity(0), AppColors.bg],
                          ),
                        ),
                        child: SafeArea(
                          top: false,
                          child: Column(
                            children: [
                              AppPrimaryButton(
                                label:
                                    'Pay  ₹${_invoice?.total.toStringAsFixed(0) ?? '—'}',
                                onPressed: _pay,
                                isLoading: _isPaying,
                                icon: Icons.payment_rounded,
                              ),
                              const SizedBox(height: 10),
                              AppOutlineButton(
                                label: 'Raise Dispute',
                                onPressed: _isDisputing ? null : _dispute,
                                height: 48,
                              ),
                              const SizedBox(height: 8),
                            ],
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

  Widget _buildNoInvoice() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text(
          'Invoice details will appear here\nonce sent by the mechanic.',
          style: TextStyle(color: AppColors.subtext, fontSize: 13, height: 1.6),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildInvoiceItems(Invoice invoice) {
    final typeIcon = {
      'labour': Icons.access_time_rounded,
      'parts': Icons.settings_rounded,
      'service': Icons.build_rounded,
      'tax': Icons.receipt_rounded,
    };
    final typeColor = {
      'labour': AppColors.primary,
      'parts': const Color(0xFF64B5F6),
      'service': AppColors.success,
      'tax': AppColors.subtext,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppTitleLabel('COST BREAKDOWN'),
        const SizedBox(height: 16),
        ...invoice.items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: (typeColor[item.type] ?? AppColors.primary)
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    typeIcon[item.type] ?? Icons.circle_outlined,
                    color: typeColor[item.type] ?? AppColors.primary,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.description,
                        style: const TextStyle(
                          color: AppColors.text,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (item.quantity > 1)
                        Text(
                          '× ${item.quantity}',
                          style: const TextStyle(
                            color: AppColors.subtext,
                            fontSize: 11,
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  '₹${item.total.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),

        const Divider(color: AppColors.cardBorder, height: 24),

        _TotalRow(
          label: 'Subtotal',
          value: '₹${invoice.subtotal.toStringAsFixed(0)}',
        ),
        const SizedBox(height: 6),
        _TotalRow(
          label: 'Tax (${(invoice.taxRate * 100).toStringAsFixed(0)}%)',
          value: '₹${invoice.tax.toStringAsFixed(0)}',
          sub: true,
        ),
        const Divider(color: AppColors.cardBorder, height: 20),
        _TotalRow(
          label: 'Total',
          value: '₹${invoice.total.toStringAsFixed(0)}',
          highlight: true,
        ),
      ],
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final String value;
  final bool sub;
  final bool highlight;
  const _TotalRow({
    required this.label,
    required this.value,
    this.sub = false,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: sub ? AppColors.subtext : AppColors.subtextLight,
            fontSize: sub ? 12 : 14,
            fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        highlight
            ? AppGradientText(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              )
            : Text(
                value,
                style: TextStyle(
                  color: sub ? AppColors.subtext : AppColors.text,
                  fontSize: sub ? 12 : 14,
                  fontWeight: highlight ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
      ],
    );
  }
}
