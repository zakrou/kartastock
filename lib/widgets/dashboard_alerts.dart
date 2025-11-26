import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/product_provider.dart';
import '../../../providers/request_provider.dart';

class DashboardAlerts extends StatefulWidget {
  const DashboardAlerts({super.key});

  @override
  State<DashboardAlerts> createState() => _DashboardAlertsState();
}

class _DashboardAlertsState extends State<DashboardAlerts>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  bool _showAllLowStock = false;
  bool _showAllPending = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<ProductProvider, RequestProvider>(
      builder: (context, productProvider, requestProvider, _) {
        final lowStockProducts = productProvider.lowStockProducts;
        final pendingRequests = requestProvider.pendingRequests;

        final displayedLowStock = _showAllLowStock
            ? lowStockProducts
            : lowStockProducts.take(3).toList();
        final displayedPending = _showAllPending
            ? pendingRequests
            : pendingRequests.take(3).toList();

        final totalAlerts = lowStockProducts.length + pendingRequests.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header avec badge de compteur
            Row(
              children: [
                const Text(
                  'Alertes & Notifications',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
                if (totalAlerts > 0) ...[
                  const SizedBox(width: 12),
                  TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 600),
                    tween: Tween(begin: 0.0, end: 1.0),
                    curve: Curves.elasticOut,
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: value,
                        child: child,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.red[400]!, Colors.red[600]!],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.red.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.notifications_active,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '$totalAlerts',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),

            // État vide
            if (lowStockProducts.isEmpty && pendingRequests.isEmpty)
              _buildEmptyState(),

            // Produits en stock faible
            if (lowStockProducts.isNotEmpty) ...[
              _buildAnimatedAlert(
                index: 0,
                child: _buildLowStockAlert(
                  displayedLowStock,
                  lowStockProducts.length,
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Demandes en attente
            if (pendingRequests.isNotEmpty)
              _buildAnimatedAlert(
                index: lowStockProducts.isEmpty ? 0 : 1,
                child: _buildPendingRequestsAlert(
                  displayedPending,
                  pendingRequests.length,
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildAnimatedAlert({required int index, required Widget child}) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 400 + (index * 200)),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green[50]!, Colors.teal[50]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.green[200]!, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green[400]!, Colors.green[600]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tout est en ordre ! 🎉',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[700],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Aucune alerte ou action requise pour le moment',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.green[600],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLowStockAlert(List products, int totalCount) {
    return _ModernAlertCard(
      title: 'Stock faible',
      subtitle:
          '$totalCount produit${totalCount > 1 ? 's' : ''} à réapprovisionner',
      icon: Icons.inventory_2_outlined,
      iconColor: Colors.orange,
      count: totalCount,
      headerAction: totalCount > 3
          ? TextButton.icon(
              onPressed: () {
                setState(() => _showAllLowStock = !_showAllLowStock);
              },
              icon: Icon(
                _showAllLowStock ? Icons.expand_less : Icons.expand_more,
                size: 18,
              ),
              label: Text(_showAllLowStock ? 'Voir moins' : 'Voir tout'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.orange[700],
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            )
          : null,
      children: products.map((product) {
        return _ProductAlertItem(product: product);
      }).toList(),
    );
  }

  Widget _buildPendingRequestsAlert(List requests, int totalCount) {
    return _ModernAlertCard(
      title: 'Demandes en attente',
      subtitle: '$totalCount demande${totalCount > 1 ? 's' : ''} à traiter',
      icon: Icons.pending_actions_outlined,
      iconColor: Colors.purple,
      count: totalCount,
      headerAction: totalCount > 3
          ? TextButton.icon(
              onPressed: () {
                setState(() => _showAllPending = !_showAllPending);
              },
              icon: Icon(
                _showAllPending ? Icons.expand_less : Icons.expand_more,
                size: 18,
              ),
              label: Text(_showAllPending ? 'Voir moins' : 'Voir tout'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.purple[700],
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            )
          : null,
      children: requests.map((request) {
        return _RequestAlertItem(request: request);
      }).toList(),
    );
  }
}

class _ModernAlertCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final int count;
  final Widget? headerAction;
  final List<Widget> children;

  const _ModernAlertCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.count,
    this.headerAction,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.05),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [iconColor, iconColor.withValues(alpha: 0.7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: iconColor.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: iconColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$count',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: iconColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                if (headerAction != null) headerAction!,
              ],
            ),
          ),

          // Items
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(12),
            itemCount: children.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) => children[index],
          ),
        ],
      ),
    );
  }
}

class _ProductAlertItem extends StatefulWidget {
  final dynamic product;

  const _ProductAlertItem({required this.product});

  @override
  State<_ProductAlertItem> createState() => _ProductAlertItemState();
}

class _ProductAlertItemState extends State<_ProductAlertItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final stockPercentage =
        (widget.product.currentQuantity / widget.product.alertThreshold * 100)
            .clamp(0, 100);
    final isUrgent = stockPercentage < 50;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _isHovered ? Colors.orange[50] : Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _isHovered ? Colors.orange[200]! : Colors.grey[200]!,
          ),
        ),
        child: Row(
          children: [
            // Icône avec indicateur de priorité
            Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.orange[100],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.inventory_2_outlined,
                    size: 22,
                    color: Colors.orange[700],
                  ),
                ),
                if (isUrgent)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),

            // Info produit
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.warning_amber,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Seuil: ${widget.product.alertThreshold} ${widget.product.unit ?? "unité"}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Barre de progression
                  Row(
                    children: [
                      Expanded(
                        child: Stack(
                          children: [
                            Container(
                              height: 6,
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            FractionallySizedBox(
                              widthFactor: stockPercentage / 100,
                              child: Container(
                                height: 6,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: isUrgent
                                        ? [
                                            Colors.red[400]!,
                                            Colors.orange[400]!
                                          ]
                                        : [
                                            Colors.orange[400]!,
                                            Colors.yellow[600]!
                                          ],
                                  ),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${stockPercentage.toInt()}%',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Badge de quantité
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isUrgent
                      ? [Colors.red[400]!, Colors.red[600]!]
                      : [Colors.orange[400]!, Colors.orange[600]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: (isUrgent ? Colors.red : Colors.orange)
                        .withValues(alpha: 0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    '${widget.product.currentQuantity}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    widget.product.unit ?? 'unité',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestAlertItem extends StatefulWidget {
  final dynamic request;

  const _RequestAlertItem({required this.request});

  @override
  State<_RequestAlertItem> createState() => _RequestAlertItemState();
}

class _RequestAlertItemState extends State<_RequestAlertItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final itemCount = widget.request.items.length;
    final totalQuantity = widget.request.items.fold<int>(
      0,
      (int sum, dynamic item) => sum + (item.quantity as int),
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _isHovered ? Colors.purple[50] : Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _isHovered ? Colors.purple[200]! : Colors.grey[200]!,
          ),
        ),
        child: InkWell(
          onTap: () {
            // TODO: Naviguer vers les détails
          },
          borderRadius: BorderRadius.circular(12),
          child: Row(
            children: [
              // Avatar utilisateur
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.purple[400]!, Colors.purple[600]!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),

              // Info demande
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.request.userName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _buildInfoChip(
                          Icons.inventory_2_outlined,
                          '$itemCount produit${itemCount > 1 ? 's' : ''}',
                          Colors.purple,
                        ),
                        const SizedBox(width: 8),
                        _buildInfoChip(
                          Icons.shopping_cart_outlined,
                          '$totalQuantity article${totalQuantity > 1 ? 's' : ''}',
                          Colors.blue,
                        ),
                      ],
                    ),
                    if (widget.request.department != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.business_outlined,
                            size: 12,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.request.department,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              // Flèche avec animation
              AnimatedRotation(
                duration: const Duration(milliseconds: 200),
                turns: _isHovered ? 0 : -0.125,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.purple[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.arrow_forward,
                    size: 18,
                    color: Colors.purple[700],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
