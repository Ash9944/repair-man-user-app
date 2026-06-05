import 'package:flutter/material.dart';
import 'package:repair_man_test/pages/Home.dart';
import 'package:repair_man_test/ui/app_components.dart';

class HomeBottomNavigation extends StatefulWidget {
  const HomeBottomNavigation({super.key});

  @override
  State<HomeBottomNavigation> createState() => _HomeBottomNavigationState();
}

class _HomeBottomNavigationState extends State<HomeBottomNavigation>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  late PageController _pageController;
  late AnimationController _navAnimCtrl;
  late Animation<double> _navSlide;

  final List<_NavItem> _navItems = const [
    _NavItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: 'Home'),
    _NavItem(
        icon: Icons.receipt_long_outlined,
        activeIcon: Icons.receipt_long_rounded,
        label: 'Bookings'),
    _NavItem(
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: 'Profile'),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _navAnimCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _navSlide = Tween<double>(begin: 100, end: 0).animate(
        CurvedAnimation(parent: _navAnimCtrl, curve: Curves.easeOutCubic));
    Future.delayed(
        const Duration(milliseconds: 400), () => _navAnimCtrl.forward());
  }

  @override
  void dispose() {
    _pageController.dispose();
    _navAnimCtrl.dispose();
    super.dispose();
  }

  void _onTabTap(int index) {
    setState(() => _currentIndex = index);
    _pageController.animateToPage(index,
        duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      extendBody: true,
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (i) => setState(() => _currentIndex = i),
        children: const [
          Home(),
          _BookingsPlaceholder(),
          _ProfilePlaceholder(),
        ],
      ),
      bottomNavigationBar: AnimatedBuilder(
        animation: _navSlide,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, _navSlide.value),
          child: child,
        ),
        child: _FloatingNavBar(
          items: _navItems,
          currentIndex: _currentIndex,
          onTap: _onTabTap,
        ),
      ),
    );
  }
}

// ── Floating bottom nav bar ──
class _FloatingNavBar extends StatelessWidget {
  final List<_NavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _FloatingNavBar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      child: Container(
        height: 68,
        decoration: BoxDecoration(
          gradient: AppGradients.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.cardBorder, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.55),
              blurRadius: 32,
              offset: const Offset(0, 14),
            ),
            BoxShadow(
              color: AppColors.primary.withOpacity(0.06),
              blurRadius: 20,
            ),
          ],
        ),
        child: Row(
          children: List.generate(
            items.length,
            (i) => Expanded(
              child: _NavBarItem(
                item: items[i],
                isSelected: currentIndex == i,
                onTap: () => onTap(i),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final _NavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.all(8),
        decoration: isSelected
            ? BoxDecoration(
                color: AppColors.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: AppColors.primary.withOpacity(0.25), width: 1),
              )
            : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: Icon(
                isSelected ? item.activeIcon : item.icon,
                key: ValueKey('${item.label}_$isSelected'),
                color: isSelected ? AppColors.primary : AppColors.subtext,
                size: isSelected ? 24 : 22,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 10,
                fontWeight:
                    isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppColors.primary : AppColors.subtext,
                letterSpacing: 0.3,
              ),
              child: Text(item.label),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem(
      {required this.icon,
      required this.activeIcon,
      required this.label});
}

// ── Bookings placeholder ──
class _BookingsPlaceholder extends StatelessWidget {
  const _BookingsPlaceholder();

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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  AppGradientText(
                    'My Bookings',
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  const Text('Track your service requests',
                      style: TextStyle(
                          color: AppColors.subtext, fontSize: 14)),
                  const Spacer(),
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.cardBorder, width: 1.5),
                          ),
                          child: const Icon(Icons.receipt_long_rounded,
                              color: AppColors.subtext, size: 36),
                        ),
                        const SizedBox(height: 20),
                        const Text('No bookings yet',
                            style: TextStyle(
                                color: AppColors.text,
                                fontSize: 18,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        const Text('Request a mechanic from Home',
                            style: TextStyle(
                                color: AppColors.subtext, fontSize: 14)),
                      ],
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Profile placeholder ──
class _ProfilePlaceholder extends StatelessWidget {
  const _ProfilePlaceholder();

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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppGradientText(
                        'Profile',
                        style: const TextStyle(
                            fontSize: 28, fontWeight: FontWeight.w800),
                      ),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppColors.cardBorder, width: 1.5),
                        ),
                        child: const Icon(Icons.settings_outlined,
                            color: AppColors.subtext, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.card,
                      border: Border.all(
                          color: AppColors.primary.withOpacity(0.3), width: 2),
                    ),
                    child: const Icon(Icons.person_rounded,
                        size: 44, color: AppColors.subtext),
                  ),
                  const SizedBox(height: 12),
                  const Text('Your Name',
                      style: TextStyle(
                          color: AppColors.text,
                          fontSize: 20,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  const AppStatusBadge(
                      label: 'Verified User',
                      color: AppColors.success,
                      icon: Icons.verified_rounded),

                  const SizedBox(height: 32),

                  Row(
                    children: [
                      _StatCard(value: '0', label: 'Bookings'),
                      const SizedBox(width: 12),
                      _StatCard(value: '—', label: 'Rating'),
                      const SizedBox(width: 12),
                      _StatCard(value: '0', label: 'Saved'),
                    ],
                  ),

                  const SizedBox(height: 24),

                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _MenuTile(
                            icon: Icons.edit_outlined,
                            label: 'Edit Profile',
                            onTap: () {}),
                        const Divider(
                            height: 1,
                            color: AppColors.cardBorder,
                            indent: 56),
                        _MenuTile(
                            icon: Icons.notifications_outlined,
                            label: 'Notifications',
                            onTap: () {}),
                        const Divider(
                            height: 1,
                            color: AppColors.cardBorder,
                            indent: 56),
                        _MenuTile(
                            icon: Icons.help_outline_rounded,
                            label: 'Help & Support',
                            onTap: () {}),
                        const Divider(
                            height: 1,
                            color: AppColors.cardBorder,
                            indent: 56),
                        _MenuTile(
                          icon: Icons.logout_rounded,
                          label: 'Sign Out',
                          color: AppColors.error,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 110),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  const _StatCard({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Text(value,
                style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 22,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(label,
                style: const TextStyle(
                    color: AppColors.subtext,
                    fontSize: 11,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.subtextLight,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 16),
            Expanded(
                child: Text(label,
                    style: TextStyle(
                        color: color,
                        fontSize: 15,
                        fontWeight: FontWeight.w500))),
            Icon(Icons.chevron_right_rounded,
                color: AppColors.subtext, size: 20),
          ],
        ),
      ),
    );
  }
}
