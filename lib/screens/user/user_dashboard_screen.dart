import 'package:kartastock/screens/admin/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/request_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/stat_card.dart';
import '../user/create_request_screen.dart';
import '../user/my_requests_screen.dart';

class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({super.key});

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  int _selectedIndex = 0;
  bool _isInitialized = false;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = const [
      _UserHomeContent(),
      MyRequestsScreen(),
    ];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _isInitialized = true;
      // Charger les données après le build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadData();
      });
    }
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId != null) {
      await context.read<RequestProvider>().loadUserRequests(userId);
    }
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
        preferredSize: const Size.fromHeight(64),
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
      floatingActionButton: _buildFAB(isMobile),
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
            horizontal: isDesktop ? 80 : (isTablet ? 40 : 16),
            vertical: 12,
          ),
          child: Row(
            children: [
              // Logo
              _buildLogo(isDesktop, isMobile, size: 40, lightMode: false),

              if (!isMobile) const SizedBox(width: 40),

              // Navigation
              if (!isMobile)
                Flexible(child: _buildNavigation(isDesktop, isTablet)),

              const Spacer(),

              // Actions
              Flexible(
                flex: 0,
                child: _buildActions(authProvider, isDesktop, isMobile),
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
        icon: Icons.home_rounded,
        label: 'Accueil',
        index: 0,
      ),
      _NavItem(
        icon: Icons.assignment_rounded,
        label: 'Mes demandes',
        index: 1,
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: items.map((item) {
          final isSelected = _selectedIndex == item.index;

          return Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  if (_selectedIndex != item.index) {
                    setState(() => _selectedIndex = item.index);
                  }
                },
                borderRadius: BorderRadius.circular(8),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 16 : 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFF0F4FF)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item.icon,
                        color: isSelected
                            ? const Color(0xFF5B7FFF)
                            : const Color(0xFF6B7280),
                        size: 18,
                      ),
                      if (isDesktop) ...[
                        const SizedBox(width: 6),
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 13,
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
      ),
    );
  }

  Widget _buildActions(
      AuthProvider authProvider, bool isDesktop, bool isMobile) {
    return InkWell(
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
        height: 38,
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 10 : 6,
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
              radius: 14,
              child: Text(
                authProvider.currentUser?.fullName.isNotEmpty == true
                    ? authProvider.currentUser!.fullName[0].toUpperCase()
                    : 'U',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
            if (isDesktop) ...[
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 90),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      authProvider.currentUser?.fullName ?? '',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1D2E),
                        height: 1.1,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    Text(
                      authProvider.currentUser?.department ?? 'Utilisateur',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF9CA3AF),
                        height: 1.1,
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
                size: 16,
              ),
            ],
          ],
        ),
      ),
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
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBottomNavItem(
                icon: Icons.home_rounded,
                label: 'Accueil',
                index: 0,
              ),
              _buildBottomNavItem(
                icon: Icons.assignment_rounded,
                label: 'Demandes',
                index: 1,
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
          onTap: () {
            if (_selectedIndex != index) {
              setState(() => _selectedIndex = index);
            }
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  color: isSelected
                      ? const Color(0xFF5B7FFF)
                      : const Color(0xFF9CA3AF),
                  size: 22,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? const Color(0xFF5B7FFF)
                        : const Color(0xFF9CA3AF),
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFAB(bool isMobile) {
    if (isMobile) {
      return FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => const CreateRequestScreen()),
          );
        },
        backgroundColor: const Color(0xFF5B7FFF),
        elevation: 4,
        child: const Icon(Icons.add_rounded, size: 24),
      );
    }

    return FloatingActionButton.extended(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CreateRequestScreen()),
        );
      },
      backgroundColor: const Color(0xFF5B7FFF),
      elevation: 4,
      icon: const Icon(Icons.add_rounded, size: 22),
      label: const Text(
        'Nouvelle demande',
        style: TextStyle(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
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

class _UserHomeContent extends StatefulWidget {
  const _UserHomeContent();

  @override
  State<_UserHomeContent> createState() => _UserHomeContentState();
}

class _UserHomeContentState extends State<_UserHomeContent> {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= 600;
    final authProvider = context.watch<AuthProvider>();

    return RefreshIndicator(
      onRefresh: () async {
        final userId = authProvider.currentUser?.id;
        if (userId != null) {
          await context.read<RequestProvider>().loadUserRequests(userId);
        }
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // En-tête de bienvenue
            _buildWelcomeHeader(authProvider, isMobile),

            SizedBox(height: isMobile ? 24 : 32),

            // Titre des statistiques
            Text(
              'Mes demandes',
              style: TextStyle(
                fontSize: isMobile ? 20 : 22,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1A1D2E),
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 16),

            // Statistiques des demandes
            Consumer<RequestProvider>(
              builder: (context, requestProvider, _) {
                final pendingCount = requestProvider.pendingRequests.length;
                final approvedCount = requestProvider.approvedRequests.length;
                final rejectedCount = requestProvider.rejectedRequests.length;

                return StatCardGrid(
                  mobileColumns: 2, // 2 colonnes sur mobile
                  cards: [
                    StatCard(
                      title: 'En attente',
                      value: '$pendingCount',
                      icon: Icons.pending_actions_rounded,
                      color: const Color(0xFF8B5CF6),
                      subtitle: 'À traiter',
                    ),
                    StatCard(
                      title: 'Approuvées',
                      value: '$approvedCount',
                      icon: Icons.check_circle_rounded,
                      color: const Color(0xFF10B981),
                      subtitle: 'Validées',
                    ),
                    StatCard(
                      title: 'Rejetées',
                      value: '$rejectedCount',
                      icon: Icons.cancel_rounded,
                      color: const Color(0xFFEF4444),
                      subtitle: 'Refusées',
                    ),
                  ],
                );
              },
            ),

            SizedBox(height: isMobile ? 32 : 40),

            // Guide d'utilisation
            Text(
              'Comment ça marche ?',
              style: TextStyle(
                fontSize: isMobile ? 20 : 22,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1A1D2E),
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 16),

            const _StepCard(
              step: '1',
              title: 'Créer une demande',
              description:
                  'Sélectionnez les produits dont vous avez besoin et indiquez les quantités.',
              icon: Icons.add_shopping_cart_rounded,
              color: Color(0xFF5B7FFF),
            ),
            const SizedBox(height: 12),

            const _StepCard(
              step: '2',
              title: 'Attendre la validation',
              description:
                  'L\'administrateur examinera votre demande et vérifiera la disponibilité.',
              icon: Icons.hourglass_empty_rounded,
              color: Color(0xFF8B5CF6),
            ),
            const SizedBox(height: 12),

            const _StepCard(
              step: '3',
              title: 'Récupérer vos produits',
              description:
                  'Une fois approuvée, vous pourrez récupérer vos produits.',
              icon: Icons.inventory_rounded,
              color: Color(0xFF10B981),
            ),

            // Espace en bas pour éviter que le contenu soit coupé par le FAB
            SizedBox(height: isMobile ? 100 : 60),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader(AuthProvider authProvider, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5B7FFF), Color(0xFF4C6FE8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5B7FFF).withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isMobile ? 10 : 16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.waving_hand_rounded,
              size: isMobile ? 24 : 36,
              color: Colors.white,
            ),
          ),
          SizedBox(width: isMobile ? 12 : 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Bonjour, ${authProvider.currentUser?.fullName ?? ""}!',
                  style: TextStyle(
                    fontSize: isMobile ? 18 : 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 4),
                Text(
                  authProvider.currentUser?.department ??
                      'Bienvenue dans votre espace',
                  style: TextStyle(
                    fontSize: isMobile ? 12 : 14,
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final String step;
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  const _StepCard({
    required this.step,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width <= 600;

    return Container(
      padding: EdgeInsets.all(isMobile ? 14 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE8EBF0),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: isMobile ? 40 : 48,
            height: isMobile ? 40 : 48,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                step,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          SizedBox(width: isMobile ? 12 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(icon, size: isMobile ? 16 : 18, color: color),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: isMobile ? 14 : 16,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1A1D2E),
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: isMobile ? 12 : 14,
                    color: const Color(0xFF6B7280),
                    height: 1.4,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
