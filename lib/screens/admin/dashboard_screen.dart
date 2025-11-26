import 'package:kartastock/screens/admin/profile_screen.dart';
import 'package:kartastock/widgets/dashboard_content.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/request_provider.dart';
import '../../utils/app_theme.dart';
import 'products_screen.dart';
import 'requests_management_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;
  final _searchController = TextEditingController();

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = const [
      DashboardContent(),
      ProductsScreen(),
      RequestsManagementScreen(),
    ];
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    await Future.wait([
      context.read<ProductProvider>().loadProducts(),
      context.read<RequestProvider>().loadAllRequests(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final authProvider = context.watch<AuthProvider>();

    final bool isDesktop = screenWidth > 1200;
    final bool isTablet = screenWidth > 600 && screenWidth <= 1200;
    final bool isMobile = screenWidth <= 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(72),
        child: _buildModernAppBar(
          context,
          authProvider,
          isDesktop,
          isTablet,
          isMobile,
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final horizontalMargin = isDesktop
              ? 80.0
              : isTablet
                  ? 40.0
                  : 20.0;

          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isDesktop ? 1600 : double.infinity,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalMargin,
                  vertical: isMobile ? 16 : 24,
                ),
                child: _screens[_selectedIndex],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: isMobile ? _buildBottomNav() : null,
    );
  }

  Widget _buildModernAppBar(
    BuildContext context,
    AuthProvider authProvider,
    bool isDesktop,
    bool isTablet,
    bool isMobile,
  ) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFE8EBF0),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 80 : (isTablet ? 40 : 20),
            vertical: 16,
          ),
          child: Row(
            children: [
              // Logo
              _buildLogo(isDesktop, isMobile, size: 40, lightMode: false),

              if (!isMobile) const SizedBox(width: 48),

              // Navigation
              if (!isMobile) _buildNavigation(isDesktop, isTablet),

              if (isMobile) const Spacer(),

              // Barre de recherche
              if (isDesktop) ...[
                const SizedBox(width: 32),
                _buildSearchBar(),
              ],

              const Spacer(),

              // Actions
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Notifications
                  _buildActionButton(
                    icon: Icons.notifications_none_rounded,
                    onTap: () => setState(() => _selectedIndex = 2),
                    badge: Consumer<RequestProvider>(
                      builder: (context, provider, _) {
                        final count = provider.pendingCount;
                        if (count == 0) return const SizedBox.shrink();

                        return Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Color(0xFFEF4444),
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              count > 9 ? '9+' : '$count',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Settings
                  if (isDesktop) ...[] else const SizedBox(width: 8),

                  // Profil
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ProfileScreen(),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        height: 40,
                        padding: EdgeInsets.symmetric(
                          horizontal: isDesktop ? 12 : 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFFE8EBF0),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              backgroundColor: const Color(0xFF5B7FFF),
                              radius: 16,
                              child: Text(
                                authProvider.currentUser?.fullName[0]
                                        .toUpperCase() ??
                                    'A',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            if (isDesktop) ...[
                              const SizedBox(width: 10),
                              SizedBox(
                                width: 100,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      authProvider.currentUser?.fullName ?? '',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1A1D2E),
                                        height: 1.0,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      authProvider.currentUser?.role
                                              .toUpperCase() ??
                                          'ADMIN',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF9CA3AF),
                                        height: 1.0,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: Color(0xFF9CA3AF),
                                size: 18,
                              ),
                            ],
                          ],
                        ),
                      ),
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

  Widget _buildLogo(bool showText, bool isMobile,
      {required double size, required bool lightMode}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          padding: EdgeInsets.all(
              size * 0.1), // ← Ajoute de l'espace autour de l'image
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF5B7FFF), Color(0xFF4C6FE8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(size * 0.25),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF5B7FFF).withValues(alpha: 0.3),
                blurRadius: size * 0.2,
                offset: Offset(0, size * 0.05),
              ),
            ],
          ),
          child: Image.asset(
            'assets/app_icon_foreground.png',
            fit: BoxFit.contain, // ← Garde contain
            errorBuilder: (context, error, stackTrace) {
              return Icon(
                Icons.inventory_sharp,
                size: size * 0.5,
                color: lightMode ? Colors.white : AppColors.primary,
              );
            },
          ),
        ),
        if (showText && !isMobile) ...[
          const SizedBox(width: 12),
          const Text(
            'Alice',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1D2E),
              letterSpacing: -0.5,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildNavigation(bool isDesktop, bool isTablet) {
    final items = [
      _NavItem(
        icon: Icons.dashboard_rounded,
        label: 'Tableau de bord',
        index: 0,
      ),
      _NavItem(
        icon: Icons.inventory_2_rounded,
        label: 'Produits',
        index: 1,
      ),
      _NavItem(
        icon: Icons.assignment_rounded,
        label: 'Demandes',
        index: 2,
      ),
    ];

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: items.map((item) {
        final isSelected = _selectedIndex == item.index;

        return Padding(
          padding: const EdgeInsets.only(right: 4),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => setState(() => _selectedIndex = item.index),
              borderRadius: BorderRadius.circular(10),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 20 : 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color:
                      isSelected ? const Color(0xFFF0F4FF) : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      item.icon,
                      color: isSelected
                          ? const Color(0xFF5B7FFF)
                          : const Color(0xFF6B7280),
                      size: 20,
                    ),
                    if (isDesktop) ...[
                      const SizedBox(width: 8),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? const Color(0xFF5B7FFF)
                              : const Color(0xFF6B7280),
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      width: 320,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFE8EBF0),
          width: 1,
        ),
      ),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(
          fontSize: 14,
          color: Color(0xFF1A1D2E),
        ),
        decoration: InputDecoration(
          hintText: 'Rechercher...',
          hintStyle: const TextStyle(
            fontSize: 14,
            color: Color(0xFF9CA3AF),
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Color(0xFF9CA3AF),
            size: 20,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: Color(0xFF9CA3AF),
                  ),
                  onPressed: () {
                    setState(() => _searchController.clear());
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
        ),
        onChanged: (value) => setState(() {}),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required VoidCallback onTap,
    Widget? badge,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFFE8EBF0),
                  width: 1,
                ),
              ),
              child: Icon(
                icon,
                color: const Color(0xFF6B7280),
                size: 20,
              ),
            ),
          ),
        ),
        if (badge != null) badge,
      ],
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Color(0xFFE8EBF0),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildBottomNavItem(
                icon: Icons.dashboard_rounded,
                label: 'Accueil',
                index: 0,
              ),
              _buildBottomNavItem(
                icon: Icons.inventory_2_rounded,
                label: 'Produits',
                index: 1,
              ),
              _buildBottomNavItem(
                icon: Icons.assignment_rounded,
                label: 'Demandes',
                index: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isSelected = _selectedIndex == index;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _selectedIndex = index),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFF0F4FF)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: isSelected
                        ? const Color(0xFF5B7FFF)
                        : const Color(0xFF9CA3AF),
                    size: 24,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? const Color(0xFF5B7FFF)
                        : const Color(0xFF9CA3AF),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final int index;

  _NavItem({
    required this.icon,
    required this.label,
    required this.index,
  });
}
