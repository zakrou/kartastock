import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../providers/request_provider.dart';
import '../models/request_model.dart';

class DashboardStats extends StatefulWidget {
  const DashboardStats({super.key});

  @override
  State<DashboardStats> createState() => _DashboardStatsState();
}

class _DashboardStatsState extends State<DashboardStats> {
  final PageController _pageController = PageController(viewportFraction: 0.85);
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // ==================== Helpers Responsivité ====================
  bool _isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 600;
  bool _isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= 600 && width < 1024;
  }

  bool _isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1024;

  @override
  Widget build(BuildContext context) {
    final isMobile = _isMobile(context);
    final isTablet = _isTablet(context);
    final isDesktop = _isDesktop(context);

    return Consumer2<ProductProvider, RequestProvider>(
      builder: (context, productProvider, requestProvider, _) {
        // Préparer les données des stats principales
        final mainStats = [
          _StatData(
            title: 'Total Produits',
            value: '${productProvider.totalProducts}',
            icon: Icons.inventory_2_rounded,
            color: const Color(0xFF5B7FFF),
            subtitle: 'En catalogue',
          ),
          _StatData(
            title: 'Stock faible',
            value: '${productProvider.lowStockCount}',
            icon: Icons.warning_amber_rounded,
            color: const Color(0xFFF59E0B),
            subtitle: productProvider.lowStockCount > 0
                ? 'À réapprovisionner'
                : 'RAS',
            isAlert: productProvider.lowStockCount > 0,
          ),
          _StatData(
            title: 'Rupture',
            value: '${productProvider.outOfStockCount}',
            icon: Icons.report_problem_rounded,
            color: const Color(0xFFEF4444),
            subtitle:
                productProvider.outOfStockCount > 0 ? 'Action requise' : 'RAS',
            isAlert: productProvider.outOfStockCount > 0,
          ),
          _StatData(
            title: 'En attente',
            value: '${requestProvider.pendingCount}',
            icon: Icons.pending_actions_rounded,
            color: const Color(0xFF8B5CF6),
            subtitle: '${requestProvider.pendingRequests.length} demande(s)',
            isAlert: requestProvider.pendingCount > 0,
          ),
        ];

        // Calculer les stats par demandeur
        final requesterStats =
            _calculateRequesterStats(requestProvider.requests);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ==================== Stats Principales ====================
            _buildSectionTitle(
                context, 'Vue d\'ensemble', Icons.analytics_outlined),
            const SizedBox(height: 16),

            if (isDesktop)
              _buildDesktopStatsGrid(mainStats)
            else
              _buildCarouselStats(context, mainStats, isMobile),

            SizedBox(height: isMobile ? 28 : 36),

            // ==================== Stats par Demandeur ====================
            _buildSectionTitle(context, 'Activité par demandeur',
                Icons.people_outline_rounded),
            const SizedBox(height: 16),

            if (requesterStats.isEmpty)
              _buildEmptyRequesterStats(context, isMobile)
            else
              _buildRequesterStatsSection(
                  context, requesterStats, isMobile, isTablet, isDesktop),
          ],
        );
      },
    );
  }

  // ==================== Section Title ====================
  Widget _buildSectionTitle(BuildContext context, String title, IconData icon) {
    final isMobile = _isMobile(context);

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF5B7FFF).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: const Color(0xFF5B7FFF),
            size: isMobile ? 18 : 20,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: isMobile ? 18 : 20,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1A1D2E),
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }

  // ==================== Desktop Stats Grid ====================
  Widget _buildDesktopStatsGrid(List<_StatData> stats) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.4,
      ),
      itemCount: stats.length,
      itemBuilder: (context, index) =>
          _buildStatCard(context, stats[index], false),
    );
  }

  // ==================== Carousel Stats (Mobile/Tablet) ====================
  Widget _buildCarouselStats(
      BuildContext context, List<_StatData> stats, bool isMobile) {
    final cardHeight = isMobile ? 160.0 : 180.0;

    return Column(
      children: [
        SizedBox(
          height: cardHeight,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemCount: stats.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: _buildStatCard(context, stats[index], true),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        _buildCarouselIndicators(stats.length),
      ],
    );
  }

  Widget _buildCarouselIndicators(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == _currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF5B7FFF) : const Color(0xFFE8EBF0),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  // ==================== Stat Card ====================
  Widget _buildStatCard(BuildContext context, _StatData stat, bool isCarousel) {
    final isMobile = _isMobile(context);
    final padding = isMobile ? 16.0 : 20.0;
    final iconSize = isMobile ? 22.0 : 24.0;
    final valueSize = isMobile ? 28.0 : 32.0;
    final titleSize = isMobile ? 13.0 : 14.0;

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1E3A8A), // Bleu foncé
            Color(0xFF1E40AF), // Bleu moyen
            Color(0xFF2563EB), // Bleu plus clair
          ],
          stops: [0.0, 0.5, 1.0],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E3A8A).withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Effet de brillance subtle
          Positioned(
            top: -30,
            right: -30,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.1),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Motif décoratif
          Positioned(
            bottom: -15,
            left: -15,
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.05),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Contenu
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.all(isMobile ? 10 : 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    child: Icon(stat.icon, color: Colors.white, size: iconSize),
                  ),
                  if (stat.isAlert)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: stat.color.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: stat.color.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.priority_high_rounded,
                              size: 14, color: stat.color),
                          const SizedBox(width: 2),
                          Text(
                            'Alerte',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: stat.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stat.value,
                    style: TextStyle(
                      fontSize: valueSize,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1,
                      height: 1,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stat.title,
                    style: TextStyle(
                      fontSize: titleSize,
                      color: Colors.white.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                  if (stat.subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      stat.subtitle!,
                      style: TextStyle(
                        fontSize: isMobile ? 11 : 12,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==================== Calcul Stats par Demandeur ====================
  List<_RequesterStat> _calculateRequesterStats(List<RequestModel> requests) {
    final Map<String, _RequesterStat> statsMap = {};

    for (final request in requests) {
      final key = request.userName;
      final isExternal = request.department == 'Externe';

      if (!statsMap.containsKey(key)) {
        statsMap[key] = _RequesterStat(
          name: request.userName,
          department: request.department ?? '',
          isExternal: isExternal,
        );
      }

      final stat = statsMap[key]!;
      stat.totalRequests++;

      if (request.isPending) {
        stat.pendingCount++;
      } else if (request.status == 'approved') {
        stat.approvedCount++;
      } else if (request.isPartial) {
        stat.partialCount++;
      } else if (request.isRejected) {
        stat.rejectedCount++;
      }
    }

    // Trier par nombre total de demandes (décroissant) et prendre le top 5
    final sortedStats = statsMap.values.toList()
      ..sort((a, b) => b.totalRequests.compareTo(a.totalRequests));

    return sortedStats.take(5).toList();
  }

  // ==================== Empty Requester Stats ====================
  Widget _buildEmptyRequesterStats(BuildContext context, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 24 : 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EBF0)),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.people_outline_rounded,
              size: isMobile ? 48 : 56,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              'Aucune demande enregistrée',
              style: TextStyle(
                fontSize: isMobile ? 14 : 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Les statistiques apparaîtront ici',
              style: TextStyle(
                fontSize: isMobile ? 12 : 13,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== Requester Stats Section (Carousel) ====================
  Widget _buildRequesterStatsSection(
    BuildContext context,
    List<_RequesterStat> stats,
    bool isMobile,
    bool isTablet,
    bool isDesktop,
  ) {
    final cardHeight = isMobile ? 165.0 : 175.0;
    final viewportFraction = isMobile ? 0.88 : (isTablet ? 0.45 : 0.32);

    return Column(
      children: [
        SizedBox(
          height: cardHeight,
          child: PageView.builder(
            controller: PageController(viewportFraction: viewportFraction),
            itemCount: stats.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child:
                    _buildRequesterCard(context, stats[index], index, isMobile),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        // Indicateur du nombre de demandeurs
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FC),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.emoji_events_rounded,
                size: 14,
                color: Color(0xFFF59E0B),
              ),
              const SizedBox(width: 6),
              Text(
                'Top ${stats.length} demandeur${stats.length > 1 ? 's' : ''}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==================== Requester Card ====================
  Widget _buildRequesterCard(
      BuildContext context, _RequesterStat stat, int index, bool isMobile) {
    final avatarColor =
        stat.isExternal ? const Color(0xFFF59E0B) : const Color(0xFF5B7FFF);
    final initial = stat.name.isNotEmpty ? stat.name[0].toUpperCase() : '?';

    // Couleurs pour le podium
    final rankColors = [
      const Color(0xFFFFD700), // Or - 1er
      const Color(0xFFC0C0C0), // Argent - 2ème
      const Color(0xFFCD7F32), // Bronze - 3ème
      const Color(0xFF6B7280), // Gris - 4ème+
      const Color(0xFF6B7280), // Gris - 5ème
    ];
    final rankColor = rankColors[index];

    return Container(
      padding: EdgeInsets.all(isMobile ? 14 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: index < 3
              ? rankColor.withValues(alpha: 0.3)
              : const Color(0xFFE8EBF0),
          width: index < 3 ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Rang + Avatar + Nom + Badge
          Row(
            children: [
              // Badge rang
              Container(
                width: isMobile ? 28 : 32,
                height: isMobile ? 28 : 32,
                decoration: BoxDecoration(
                  color: rankColor.withValues(alpha: index < 3 ? 0.15 : 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: index < 3
                      ? Border.all(
                          color: rankColor.withValues(alpha: 0.5), width: 1.5)
                      : null,
                ),
                child: Center(
                  child: index < 3
                      ? Icon(
                          Icons.emoji_events_rounded,
                          size: isMobile ? 16 : 18,
                          color: rankColor,
                        )
                      : Text(
                          '#${index + 1}',
                          style: TextStyle(
                            fontSize: isMobile ? 11 : 12,
                            fontWeight: FontWeight.w700,
                            color: rankColor,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 10),

              // Avatar
              Container(
                width: isMobile ? 38 : 42,
                height: isMobile ? 38 : 42,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [avatarColor, avatarColor.withValues(alpha: 0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    initial,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: isMobile ? 15 : 17,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Nom + Département
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            stat.name,
                            style: TextStyle(
                              fontSize: isMobile ? 13 : 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1A1D2E),
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        if (stat.isExternal) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 5, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF59E0B)
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'Ext.',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFF59E0B),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      stat.isExternal ? 'Demandeur externe' : stat.department,
                      style: TextStyle(
                        fontSize: isMobile ? 10 : 11,
                        color: Colors.grey[500],
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Total demandes
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 8 : 10,
                  vertical: isMobile ? 6 : 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF5B7FFF).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Text(
                      '${stat.totalRequests}',
                      style: TextStyle(
                        fontSize: isMobile ? 16 : 18,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF5B7FFF),
                        height: 1,
                      ),
                    ),
                    Text(
                      'total',
                      style: TextStyle(
                        fontSize: isMobile ? 8 : 9,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),
          const Divider(height: 1, color: Color(0xFFE8EBF0)),
          const SizedBox(height: 10),

          // Stats mini badges
          Row(
            children: [
              _buildMiniStat(
                icon: Icons.check_circle_outline_rounded,
                value: stat.approvedCount,
                color: const Color(0xFF10B981),
                isMobile: isMobile,
              ),
              const SizedBox(width: 6),
              _buildMiniStat(
                icon: Icons.rule_rounded,
                value: stat.partialCount,
                color: const Color(0xFFF59E0B),
                isMobile: isMobile,
              ),
              const SizedBox(width: 6),
              _buildMiniStat(
                icon: Icons.cancel_outlined,
                value: stat.rejectedCount,
                color: const Color(0xFFEF4444),
                isMobile: isMobile,
              ),
              const SizedBox(width: 6),
              _buildMiniStat(
                icon: Icons.schedule_rounded,
                value: stat.pendingCount,
                color: const Color(0xFF8B5CF6),
                isMobile: isMobile,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat({
    required IconData icon,
    required int value,
    required Color color,
    required bool isMobile,
  }) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: isMobile ? 6 : 8,
          horizontal: 4,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: isMobile ? 14 : 16, color: color),
            const SizedBox(width: 4),
            Text(
              '$value',
              style: TextStyle(
                fontSize: isMobile ? 13 : 14,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== Data Classes ====================
class _StatData {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? subtitle;
  final bool isAlert;

  _StatData({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.subtitle,
    this.isAlert = false,
  });
}

class _RequesterStat {
  final String name;
  final String department;
  final bool isExternal;
  int totalRequests = 0;
  int pendingCount = 0;
  int approvedCount = 0;
  int partialCount = 0;
  int rejectedCount = 0;

  _RequesterStat({
    required this.name,
    required this.department,
    required this.isExternal,
  });
}
