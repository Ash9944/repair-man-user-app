import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:repair_man_test/common/mapServices.dart';
import 'package:repair_man_test/common/snackbar.dart';
import 'package:repair_man_test/ui/app_components.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with SingleTickerProviderStateMixin {
  // ── Map ──────────────────────────────────────────────────────
  late MapController _mapController;
  late AnimationController _panelCtrl;
  late Animation<Offset> _panelSlide;

  LatLng? _currentLatLng;
  String? _addressText;
  final _mapServices = MapServices();

  // ── Search bar ───────────────────────────────────────────────
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();
  bool _searching = false;

  // ── Selection state ──────────────────────────────────────────
  String? selectedVehicleType;
  List<String> selectedServices = [];
  bool _isConfirming = false;

  // ── Data ─────────────────────────────────────────────────────
  static const _vehicleTypes = [
    {'type': 'LMV', 'label': 'Car / SUV', 'icon': Icons.directions_car_rounded},
    {'type': 'Bike', 'label': 'Two Wheeler', 'icon': Icons.two_wheeler_rounded},
    {'type': 'HMV', 'label': 'Truck / Bus', 'icon': Icons.local_shipping_rounded},
  ];

  static const _services = [
    'Engine Repair',
    'Oil Change',
    'Brake Service',
    'Tire Replacement',
    'Battery Check',
    "Don't Know",
  ];

  // ── Lifecycle ────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _panelCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _panelSlide =
        Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(
            CurvedAnimation(parent: _panelCtrl, curve: Curves.easeOutCubic));

    Future.delayed(const Duration(milliseconds: 400), _panelCtrl.forward);
    _initLocation();
  }

  @override
  void dispose() {
    _panelCtrl.dispose();
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  // ── Location helpers ─────────────────────────────────────────
  Future<void> _initLocation() async {
    try {
      setState(() {
        _addressText = null;
        _currentLatLng = null;
      });
      final pos = await _mapServices.determinePosition();
      final addr =
          await _mapServices.getAddressFromLatLng(pos.latitude, pos.longitude);
      if (!mounted) return;
      setState(() {
        _currentLatLng = LatLng(pos.latitude, pos.longitude);
        _addressText = addr;
      });
      _searchCtrl.text = addr;
      _mapController.move(_currentLatLng!, 17);
    } catch (e) {
      AppSnackbar.error(context, e.toString());
    }
  }

  void _onMapTap(LatLng latlng) async {
    setState(() {
      _currentLatLng = latlng;
      _addressText = null;
    });
    try {
      final addr = await _mapServices.getAddressFromLatLng(
          latlng.latitude, latlng.longitude);
      if (!mounted) return;
      setState(() => _addressText = addr);
      _searchCtrl.text = addr;
    } catch (_) {}
  }

  Future<void> _searchAddress() async {
    final query = _searchCtrl.text.trim();
    if (query.isEmpty) return;
    _searchFocus.unfocus();
    setState(() => _searching = true);
    try {
      final result = await _mapServices.getLatLngFromAddress(query);
      final latlng = LatLng(result.lat, result.lng);
      final addr =
          await _mapServices.getAddressFromLatLng(result.lat, result.lng);
      if (!mounted) return;
      setState(() {
        _currentLatLng = latlng;
        _addressText = addr;
        _searchCtrl.text = addr;
      });
      _mapController.move(latlng, 17);
    } catch (e) {
      AppSnackbar.error(context, e.toString());
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  // ── Confirm ───────────────────────────────────────────────────
  void _confirmLocation() {
    if (_currentLatLng == null) {
      AppSnackbar.error(context, 'Select a location first');
      return;
    }
    if (selectedVehicleType == null) {
      AppSnackbar.error(context, 'Select your vehicle type');
      return;
    }
    if (selectedServices.isEmpty) {
      AppSnackbar.error(context, 'Select at least one issue');
      return;
    }
    setState(() => _isConfirming = true);
    Navigator.pushNamed(context, '/search/mechanics', arguments: {
      'addressText': _addressText ?? '',
      'currentLatLong': _currentLatLng,
      'vehicleType': selectedVehicleType,
      'issues': selectedServices,
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isConfirming = false);
    });
  }

  // ── Issues sheet ──────────────────────────────────────────────
  void _showIssuesSheet() async {
    final tempSelected = List<String>.from(selectedServices);
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _IssuesSheet(
        services: _services,
        selected: tempSelected,
        onApply: (list) => setState(() => selectedServices = list),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final marker = _currentLatLng != null
        ? [
            Marker(
              point: _currentLatLng!,
              width: 56,
              height: 64,
              alignment: Alignment.bottomCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: AppGradients.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.55),
                          blurRadius: 18,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.location_on,
                        color: AppColors.bg, size: 22),
                  ),
                ],
              ),
            ),
          ]
        : <Marker>[];

    return Scaffold(
      backgroundColor: AppColors.bg,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // ── Full-screen map ─────────────────────────────────
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(20.5937, 78.9629),
              initialZoom: 5,
              onTap: (_, point) => _onMapTap(point),
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://api.maptiler.com/maps/streets/{z}/{x}/{y}.png?key=5VYFRvoIhWWfn9WqfgmQ',
                userAgentPackageName: 'com.example.yourapp',
              ),
              MarkerLayer(markers: marker),
            ],
          ),

          // ── Top search bar overlay ───────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: _SearchBar(
                controller: _searchCtrl,
                focusNode: _searchFocus,
                isSearching: _searching,
                onSearch: _searchAddress,
                onGPS: _initLocation,
                addressText: _addressText,
              ),
            ),
          ),

          // ── Compact bottom panel ────────────────────────────
          Align(
            alignment: Alignment.bottomCenter,
            child: SlideTransition(
              position: _panelSlide,
              child: _BottomPanel(
                vehicleTypes: _vehicleTypes,
                selectedVehicleType: selectedVehicleType,
                onVehicleSelected: (t) =>
                    setState(() => selectedVehicleType = t),
                selectedServices: selectedServices,
                onIssuesTap: _showIssuesSheet,
                canConfirm: _currentLatLng != null &&
                    selectedVehicleType != null &&
                    selectedServices.isNotEmpty,
                isConfirming: _isConfirming,
                onConfirm: _confirmLocation,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
// TOP SEARCH BAR
// ════════════════════════════════════════════════════════════
class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isSearching;
  final VoidCallback onSearch;
  final VoidCallback onGPS;
  final String? addressText;

  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.isSearching,
    required this.onSearch,
    required this.onGPS,
    required this.addressText,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Search field
        Expanded(
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.card.withOpacity(0.97),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                const SizedBox(width: 14),
                Icon(
                  addressText != null
                      ? Icons.location_on_rounded
                      : Icons.search_rounded,
                  color: addressText != null
                      ? AppColors.primary
                      : AppColors.subtext,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Search address or place…',
                      hintStyle: TextStyle(
                          color: AppColors.subtext, fontSize: 13),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => onSearch(),
                  ),
                ),
                if (isSearching)
                  const Padding(
                    padding: EdgeInsets.only(right: 12),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          color: AppColors.primary, strokeWidth: 2),
                    ),
                  )
                else
                  GestureDetector(
                    onTap: onSearch,
                    child: Container(
                      margin: const EdgeInsets.only(right: 6),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: AppGradients.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.arrow_forward_rounded,
                          color: AppColors.bg, size: 18),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),

        // GPS button
        GestureDetector(
          onTap: onGPS,
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.card.withOpacity(0.97),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.my_location_rounded,
                color: AppColors.primary, size: 22),
          ),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════
// COMPACT BOTTOM PANEL
// ════════════════════════════════════════════════════════════
class _BottomPanel extends StatelessWidget {
  final List<Map<String, dynamic>> vehicleTypes;
  final String? selectedVehicleType;
  final ValueChanged<String> onVehicleSelected;
  final List<String> selectedServices;
  final VoidCallback onIssuesTap;
  final bool canConfirm;
  final bool isConfirming;
  final VoidCallback onConfirm;

  const _BottomPanel({
    required this.vehicleTypes,
    required this.selectedVehicleType,
    required this.onVehicleSelected,
    required this.selectedServices,
    required this.onIssuesTap,
    required this.canConfirm,
    required this.isConfirming,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: const Border(
          top: BorderSide(color: AppColors.cardBorder, width: 1.5),
          left: BorderSide(color: AppColors.cardBorder, width: 1.5),
          right: BorderSide(color: AppColors.cardBorder, width: 1.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 28,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.cardBorder,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // ── Vehicle type pills ──────────────────────────
              const AppTitleLabel('VEHICLE TYPE'),
              const SizedBox(height: 10),
              Row(
                children: List.generate(vehicleTypes.length, (i) {
                  final v = vehicleTypes[i];
                  final selected = selectedVehicleType == v['type'];
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                          right: i < vehicleTypes.length - 1 ? 8 : 0),
                      child: _VehiclePill(
                        icon: v['icon'] as IconData,
                        label: v['label'] as String,
                        type: v['type'] as String,
                        isSelected: selected,
                        onTap: () => onVehicleSelected(v['type'] as String),
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 12),

              // ── Issues selector ─────────────────────────────
              GestureDetector(
                onTap: onIssuesTap,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selectedServices.isNotEmpty
                          ? AppColors.primary.withOpacity(0.35)
                          : AppColors.cardBorder,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.build_rounded,
                            color: AppColors.primary, size: 16),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: selectedServices.isEmpty
                            ? const Text('What\'s the problem?',
                                style: TextStyle(
                                    color: AppColors.subtext,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500))
                            : Text(
                                selectedServices.length == 1
                                    ? selectedServices.first
                                    : '${selectedServices.first}  +${selectedServices.length - 1} more',
                                style: const TextStyle(
                                    color: AppColors.text,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis,
                              ),
                      ),
                      Icon(
                        selectedServices.isNotEmpty
                            ? Icons.check_circle_rounded
                            : Icons.keyboard_arrow_up_rounded,
                        color: selectedServices.isNotEmpty
                            ? AppColors.primary
                            : AppColors.subtext,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // ── Confirm button ──────────────────────────────
              AppPrimaryButton(
                label: 'Find Mechanics',
                onPressed: canConfirm ? onConfirm : null,
                isLoading: isConfirming,
                icon: Icons.search_rounded,
                height: 52,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Compact vehicle pill ──────────────────────────────────────
class _VehiclePill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String type;
  final bool isSelected;
  final VoidCallback onTap;

  const _VehiclePill({
    required this.icon,
    required this.label,
    required this.type,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.12)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.primary.withOpacity(0.5)
                : AppColors.cardBorder,
            width: isSelected ? 2 : 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  )
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                gradient: isSelected ? AppGradients.primary : null,
                color: isSelected ? null : AppColors.cardBorder,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: isSelected ? AppColors.bg : AppColors.subtext,
                size: 15,
              ),
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? AppColors.primary : AppColors.subtext,
                  fontSize: 11,
                  fontWeight:
                      isSelected ? FontWeight.w700 : FontWeight.w500,
                  letterSpacing: 0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
// ISSUES BOTTOM SHEET
// ════════════════════════════════════════════════════════════
class _IssuesSheet extends StatefulWidget {
  final List<String> services;
  final List<String> selected;
  final ValueChanged<List<String>> onApply;

  const _IssuesSheet({
    required this.services,
    required this.selected,
    required this.onApply,
  });

  @override
  State<_IssuesSheet> createState() => _IssuesSheetState();
}

class _IssuesSheetState extends State<_IssuesSheet> {
  late List<String> _temp;

  @override
  void initState() {
    super.initState();
    _temp = List.from(widget.selected);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: AppColors.cardBorder, width: 1.5),
          left: BorderSide(color: AppColors.cardBorder, width: 1.5),
          right: BorderSide(color: AppColors.cardBorder, width: 1.5),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
          20, 12, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.cardBorder,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const AppGradientText(
            "What's the problem?",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text('Select all that apply',
              style: TextStyle(color: AppColors.subtext, fontSize: 13)),
          const SizedBox(height: 16),

          // Service chips grid
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.services.map((s) {
              final sel = _temp.contains(s);
              return GestureDetector(
                onTap: () => setState(() =>
                    sel ? _temp.remove(s) : _temp.add(s)),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: sel
                        ? AppColors.primary.withOpacity(0.12)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: sel
                          ? AppColors.primary.withOpacity(0.5)
                          : AppColors.cardBorder,
                      width: sel ? 2 : 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (sel) ...[
                        const Icon(Icons.check_rounded,
                            color: AppColors.primary, size: 14),
                        const SizedBox(width: 5),
                      ],
                      Text(
                        s,
                        style: TextStyle(
                          color: sel ? AppColors.primary : AppColors.subtext,
                          fontSize: 13,
                          fontWeight:
                              sel ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: AppOutlineButton(
                  label: 'Cancel',
                  onPressed: () => Navigator.pop(context),
                  height: 48,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: AppPrimaryButton(
                  label: _temp.isEmpty
                      ? 'Select at least one'
                      : 'Apply (${_temp.length})',
                  onPressed: _temp.isEmpty
                      ? null
                      : () {
                          widget.onApply(_temp);
                          Navigator.pop(context);
                        },
                  height: 48,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
