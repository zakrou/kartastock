import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class StatCard extends StatefulWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? subtitle;
  final VoidCallback? onTap;
  final String? trend;
  final bool? isTrendPositive;
  final bool compact;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.subtitle,
    this.onTap,
    this.trend,
    this.isTrendPositive,
    this.compact = false,
  });

  @override
  State<StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<StatCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isVerySmall = screenWidth < 380;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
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
              color: const Color(0xFF1E3A8A).withValues(
                  alpha: _isHovered && widget.onTap != null ? 0.4 : 0.25),
              blurRadius: _isHovered && widget.onTap != null ? 20 : 12,
              offset: Offset(0, _isHovered && widget.onTap != null ? 6 : 4),
              spreadRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        transform: _isHovered && widget.onTap != null
            ? Matrix4.translationValues(0, -2, 0)
            : Matrix4.identity(),
        child: Stack(
          children: [
            // Effet de brillance subtle
            Positioned(
              top: -50,
              right: -50,
              child: Container(
                width: 150,
                height: 150,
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
            // Motif décoratif type carte bancaire
            Positioned(
              bottom: -20,
              left: -20,
              child: Container(
                width: 100,
                height: 100,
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
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onTap,
                borderRadius: BorderRadius.circular(16),
                splashColor: Colors.white.withValues(alpha: 0.1),
                highlightColor: Colors.white.withValues(alpha: 0.05),
                child: Padding(
                  padding:
                      EdgeInsets.all(isVerySmall ? 12 : (isMobile ? 14 : 18)),
                  child: widget.compact
                      ? _buildCompactLayout()
                      : _buildVerticalLayout(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactLayout() {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Row(
      children: [
        Container(
          width: isMobile ? 36 : 48,
          height: isMobile ? 36 : 48,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            widget.icon,
            color: Colors.white,
            size: isMobile ? 18 : 24,
          ),
        ),
        SizedBox(width: isMobile ? 10 : 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: isMobile ? 10 : 13,
                        color: Colors.white.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (widget.trend != null) ...[
                    const SizedBox(width: 4),
                    _buildCompactTrend(),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    widget.value,
                    style: TextStyle(
                      fontSize: isMobile ? 18 : 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.1,
                    ),
                  ),
                  if (widget.subtitle != null) ...[
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        widget.subtitle!,
                        style: TextStyle(
                          fontSize: isMobile ? 9 : 12,
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        if (widget.onTap != null)
          Icon(
            Icons.chevron_right,
            size: isMobile ? 16 : 20,
            color: Colors.white.withValues(alpha: 0.6),
          ),
      ],
    );
  }

  Widget _buildVerticalLayout() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isVerySmall = screenWidth < 380;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header avec icône et trend
        Row(
          children: [
            Container(
              width: isVerySmall ? 32 : (isMobile ? 36 : 44),
              height: isVerySmall ? 32 : (isMobile ? 36 : 44),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: Icon(
                widget.icon,
                color: Colors.white,
                size: isVerySmall ? 16 : (isMobile ? 18 : 24),
              ),
            ),
            const Spacer(),
            if (widget.trend != null && !isVerySmall) _buildTrendBadge(),
          ],
        ),
        SizedBox(height: isVerySmall ? 8 : (isMobile ? 10 : 16)),

        // Valeur
        Text(
          widget.value,
          style: TextStyle(
            fontSize: isVerySmall ? 20 : (isMobile ? 24 : 32),
            fontWeight: FontWeight.bold,
            color: Colors.white,
            height: 1.0,
            letterSpacing: -0.5,
          ),
        ),
        SizedBox(height: isMobile ? 4 : 6),

        // Titre
        Text(
          widget.title,
          style: TextStyle(
            fontSize: isVerySmall ? 10 : (isMobile ? 11 : 14),
            color: Colors.white.withValues(alpha: 0.8),
            fontWeight: FontWeight.w500,
            letterSpacing: 0.2,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),

        // Subtitle
        if (widget.subtitle != null && !isVerySmall) ...[
          SizedBox(height: isMobile ? 2 : 6),
          Text(
            widget.subtitle!,
            style: TextStyle(
              fontSize: isMobile ? 10 : 12,
              color: Colors.white.withValues(alpha: 0.65),
              fontWeight: FontWeight.w400,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }

  Widget _buildTrendBadge() {
    if (widget.trend == null) return const SizedBox.shrink();

    final isMobile = MediaQuery.of(context).size.width < 600;
    final isPositive = widget.isTrendPositive ?? widget.trend!.startsWith('+');
    final trendColor =
        isPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 6 : 8,
        vertical: isMobile ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPositive ? Icons.arrow_upward : Icons.arrow_downward,
            size: isMobile ? 11 : 13,
            color: trendColor,
          ),
          SizedBox(width: isMobile ? 3 : 4),
          Text(
            widget.trend!.replaceAll('+', '').replaceAll('-', ''),
            style: TextStyle(
              fontSize: isMobile ? 10 : 12,
              fontWeight: FontWeight.w700,
              color: trendColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactTrend() {
    if (widget.trend == null) return const SizedBox.shrink();

    final isMobile = MediaQuery.of(context).size.width < 600;
    final isPositive = widget.isTrendPositive ?? widget.trend!.startsWith('+');
    final trendColor =
        isPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 4 : 6,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        widget.trend!,
        style: TextStyle(
          fontSize: isMobile ? 8 : 10,
          fontWeight: FontWeight.w700,
          color: trendColor,
        ),
      ),
    );
  }
}

// Grid responsive utilisant Wrap pour éviter les débordements
class StatCardGrid extends StatelessWidget {
  final List<StatCard> cards;
  final bool forceCompact;
  final int? mobileColumns;

  const StatCardGrid({
    super.key,
    required this.cards,
    this.forceCompact = false,
    this.mobileColumns,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;

    // Sur mobile, utiliser Wrap au lieu de GridView pour éviter les débordements
    if (isMobile) {
      // Limiter à 2 colonnes maximum sur mobile
      final mobileCols = (mobileColumns ?? 2).clamp(1, 2);
      const spacing = 10.0;

      // Calculer la largeur disponible pour chaque carte
      final availableWidth =
          screenWidth - 40; // padding horizontal approximatif
      final cardWidth =
          mobileCols == 1 ? availableWidth : (availableWidth - spacing) / 2;

      return Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: cards.map((card) {
          return SizedBox(
            width: cardWidth,
            child: StatCard(
              title: card.title,
              value: card.value,
              icon: card.icon,
              color: card.color,
              subtitle: card.subtitle,
              onTap: card.onTap,
              trend: card.trend,
              isTrendPositive: card.isTrendPositive,
              compact: mobileCols == 1,
            ),
          );
        }).toList(),
      );
    }

    // Tablette et Desktop: utiliser GridView avec aspect ratio plus généreux
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isTablet ? 2 : 4,
        childAspectRatio: forceCompact ? 2.5 : (isTablet ? 1.4 : 1.5),
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: cards.length,
      itemBuilder: (context, index) {
        final card = cards[index];
        return StatCard(
          title: card.title,
          value: card.value,
          icon: card.icon,
          color: card.color,
          subtitle: card.subtitle,
          onTap: card.onTap,
          trend: card.trend,
          isTrendPositive: card.isTrendPositive,
          compact: forceCompact,
        );
      },
    );
  }
}

// Widget pour une liste horizontale scrollable de cards
class StatCardRow extends StatelessWidget {
  final List<StatCard> cards;
  final double height;

  const StatCardRow({
    super.key,
    required this.cards,
    this.height = 110,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: cards.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final card = cards[index];
          return SizedBox(
            width: 140,
            child: StatCard(
              title: card.title,
              value: card.value,
              icon: card.icon,
              color: card.color,
              subtitle: card.subtitle,
              onTap: card.onTap,
              trend: card.trend,
              isTrendPositive: card.isTrendPositive,
            ),
          );
        },
      ),
    );
  }
}

// Section de stats pour dashboard
class DashboardStatsSection extends StatelessWidget {
  const DashboardStatsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Vue d\'ensemble',
              style: TextStyle(
                fontSize: isMobile ? 18 : 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            if (!isMobile)
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Actualiser'),
              ),
          ],
        ),
        SizedBox(height: isMobile ? 12 : 16),
        StatCardGrid(
          mobileColumns: 2,
          cards: [
            StatCard(
              title: 'Produits',
              value: '156',
              icon: Icons.inventory_2,
              color: const Color(0xFF5B7FFF),
              trend: '+12%',
              onTap: () {},
            ),
            const StatCard(
              title: 'Alertes',
              value: '8',
              icon: Icons.warning_amber,
              color: Color(0xFFF59E0B),
              trend: '-3%',
              isTrendPositive: false,
            ),
            const StatCard(
              title: 'Demandes',
              value: '24',
              icon: Icons.assignment,
              color: Color(0xFF8B5CF6),
            ),
            const StatCard(
              title: 'Valeur',
              value: '8.2M',
              icon: Icons.attach_money,
              color: Color(0xFF10B981),
              subtitle: 'FCFA',
            ),
          ],
        ),
      ],
    );
  }
}
