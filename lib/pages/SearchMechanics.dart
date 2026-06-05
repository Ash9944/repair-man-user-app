import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:repair_man_test/api/booking_service.dart';
import 'package:repair_man_test/common/snackbar.dart';
import 'package:repair_man_test/models/booking.model.dart';
import 'package:repair_man_test/ui/app_components.dart';

// ── Entry point — receives args from Home ──────────────────────
class LoaderPage extends StatefulWidget {
  const LoaderPage({super.key});
  @override
  State<LoaderPage> createState() => _LoaderPageState();
}

class _LoaderPageState extends State<LoaderPage>
    with TickerProviderStateMixin {
  late AnimationController _radarCtrl;
  late AnimationController _pulseCtrl;
  late Animation<double> _radar;
  late Animation<double> _pulse;

  List<MechanicModel> _mechanics = [];
  bool _loaded = false;
  String? _error;

  // Args from Home
  late double _lat;
  late double _lng;
  late String _address;
  late String _vehicleType;
  late List<String> _issues;

  final List<String> _steps = [
    'Scanning your area...',
    'Checking availability...',
    'Ranking by distance...',
  ];
  int _stepIdx = 0;

  @override
  void initState() {
    super.initState();
    _radarCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2000))
      ..repeat();
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _radar = Tween<double>(begin: 0, end: 2 * math.pi)
        .animate(_radarCtrl);
    _pulse = Tween<double>(begin: 0.85, end: 1.0)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      final latLng = args['currentLatLong'] as LatLng?;
      _lat = latLng?.latitude ?? 0;
      _lng = latLng?.longitude ?? 0;
      _address = args['addressText'] ?? '';
      _vehicleType = args['vehicleType'] ?? '';
      _issues = List<String>.from(args['issues'] ?? []);
      _fetchMechanics();
    }
  }

  void _fetchMechanics() async {
    // Cycle through loading steps UI
    for (int i = 0; i < _steps.length; i++) {
      await Future.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      setState(() => _stepIdx = i);
    }

    try {
      final mechanics = await BookingService.findNearbyMechanics(
        lat: _lat,
        lng: _lng,
        vehicleType: _vehicleType,
        issues: _issues,
      );
      if (!mounted) return;
      setState(() {
        _mechanics = mechanics;
        _loaded = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loaded = true;
      });
    }
  }

  @override
  void dispose() {
    _radarCtrl.dispose();
    _pulseCtrl.dispose();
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
            child: _loaded
                ? _buildResults()
                : _buildLoading(),
          ),
        ],
      ),
    );
  }

  // ── Loading state ────────────────────────────────────────────
  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Radar animation
          AnimatedBuilder(
            animation: Listenable.merge([_radar, _pulseCtrl]),
            builder: (_, __) => SizedBox(
              width: 160,
              height: 160,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Outer rings
                  ...List.generate(3, (i) {
                    final progress = (_radarCtrl.value + i / 3) % 1;
                    return Opacity(
                      opacity: (1 - progress) * 0.4,
                      child: Container(
                        width: 160 * progress,
                        height: 160 * progress,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    );
                  }),
                  // Center icon
                  Transform.scale(
                    scale: _pulse.value,
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        gradient: AppGradients.primary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.5),
                            blurRadius: 24,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.search_rounded,
                          color: AppColors.bg, size: 30),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 40),
          AppGradientText(
            'Finding Mechanics',
            style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: Text(
              _steps[_stepIdx],
              key: ValueKey(_stepIdx),
              style: const TextStyle(
                  color: AppColors.subtext, fontSize: 14),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: 200,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (_stepIdx + 1) / _steps.length,
                backgroundColor: AppColors.cardBorder,
                valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                minHeight: 3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Results state ────────────────────────────────────────────
  Widget _buildResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          child: Row(
            children: [
              AppBackButton(),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppGradientText(
                      'Nearby Mechanics',
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    if (_address.isNotEmpty)
                      Text(
                        _address,
                        style: const TextStyle(
                            color: AppColors.subtext, fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Filter chips
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
          child: Row(
            children: [
              _FilterChip(label: _vehicleType, icon: Icons.directions_car_rounded),
              const SizedBox(width: 8),
              _FilterChip(
                  label: '${_issues.length} issues',
                  icon: Icons.build_circle_outlined),
            ],
          ),
        ),

        const Divider(height: 1, color: AppColors.cardBorder),

        // List
        Expanded(
          child: _error != null
              ? _buildError()
              : _mechanics.isEmpty
                  ? _buildEmpty()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
                      itemCount: _mechanics.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => _MechanicCard(
                        mechanic: _mechanics[i],
                        onRequest: () => _requestMechanic(_mechanics[i]),
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildEmpty() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off_rounded,
                color: AppColors.subtext, size: 56),
            const SizedBox(height: 16),
            const Text('No mechanics found nearby',
                style: TextStyle(
                    color: AppColors.text,
                    fontSize: 17,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            const Text('Try expanding your area or\nchanging vehicle type',
                style: TextStyle(color: AppColors.subtext, fontSize: 13),
                textAlign: TextAlign.center),
            const SizedBox(height: 24),
            AppPrimaryButton(
              label: 'Search Again',
              onPressed: () {
                setState(() {
                  _loaded = false;
                  _stepIdx = 0;
                });
                _fetchMechanics();
              },
            ),
          ],
        ),
      );

  Widget _buildError() => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off_rounded,
                  color: AppColors.error, size: 48),
              const SizedBox(height: 16),
              const Text('Connection failed',
                  style: TextStyle(
                      color: AppColors.text,
                      fontSize: 17,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(_error!,
                  style: const TextStyle(
                      color: AppColors.subtext, fontSize: 12),
                  textAlign: TextAlign.center),
              const SizedBox(height: 24),
              AppPrimaryButton(
                label: 'Retry',
                onPressed: () {
                  setState(() {
                    _loaded = false;
                    _error = null;
                    _stepIdx = 0;
                  });
                  _fetchMechanics();
                },
              ),
            ],
          ),
        ),
      );

  void _requestMechanic(MechanicModel mechanic) async {
    try {
      final booking = await BookingService.createBooking(
        lat: _lat,
        lng: _lng,
        address: _address,
        vehicleType: _vehicleType,
        issues: _issues,
        mechanicId: mechanic.id,
      );
      if (!mounted) return;
      Navigator.pushNamed(
        context,
        '/booking/waiting',
        arguments: {
          'bookingId': booking.id,
          'mechanic': mechanic,
        },
      );
    } catch (e) {
      AppSnackbar.error(context, e.toString());
    }
  }
}

// ── Mechanic Card ─────────────────────────────────────────────
class _MechanicCard extends StatelessWidget {
  final MechanicModel mechanic;
  final VoidCallback onRequest;
  const _MechanicCard({required this.mechanic, required this.onRequest});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Row(
            children: [
              // Avatar
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppGradients.primaryTint(opacity: 0.15),
                  border: Border.all(
                      color: AppColors.primary.withOpacity(0.3), width: 1.5),
                ),
                child: const Icon(Icons.person_rounded,
                    color: AppColors.primary, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(mechanic.name,
                        style: const TextStyle(
                            color: AppColors.text,
                            fontSize: 16,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text(mechanic.vehicleSpecialty,
                        style: const TextStyle(
                            color: AppColors.subtext, fontSize: 12)),
                  ],
                ),
              ),
              // Distance badge
              AppStatusBadge(
                label: '${mechanic.distanceKm.toStringAsFixed(1)} km',
                color: AppColors.primary,
                icon: Icons.near_me_rounded,
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: 14),
          Row(
            children: [
              _MiniStat(
                icon: Icons.star_rounded,
                label: mechanic.rating.toStringAsFixed(1),
                color: const Color(0xFFFFD54F),
              ),
              const SizedBox(width: 20),
              _MiniStat(
                icon: Icons.work_rounded,
                label: '${mechanic.completedJobs} jobs',
                color: AppColors.success,
              ),
              const Spacer(),
              SizedBox(
                height: 40,
                child: AppPrimaryButton(
                  label: 'Request',
                  onPressed: onRequest,
                  icon: Icons.arrow_forward_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _MiniStat(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 4),
        Text(label,
            style: TextStyle(
                color: color, fontSize: 13, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  const _FilterChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.primary, size: 13),
          const SizedBox(width: 5),
          Text(label,
              style: const TextStyle(
                  color: AppColors.subtextLight,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
