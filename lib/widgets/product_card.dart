import 'package:flutter/material.dart';
import '../models/product_model.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth;

        final isVerySmallCard = cardWidth < 160;
        final isSmallCard = cardWidth >= 160 && cardWidth < 200;
        final isMediumCard = cardWidth >= 200 && cardWidth < 280;

        final iconSize = isVerySmallCard
            ? 36.0
            : isSmallCard
                ? 44.0
                : isMediumCard
                    ? 52.0
                    : 60.0;
        final titleSize = isVerySmallCard
            ? 12.0
            : isSmallCard
                ? 13.0
                : isMediumCard
                    ? 14.0
                    : 15.0;
        final descSize = isVerySmallCard
            ? 10.0
            : isSmallCard
                ? 10.5
                : 11.0;
        final padding = isVerySmallCard
            ? 10.0
            : isSmallCard
                ? 12.0
                : isMediumCard
                    ? 14.0
                    : 16.0;
        final stockValueSize = isVerySmallCard
            ? 16.0
            : isSmallCard
                ? 18.0
                : isMediumCard
                    ? 20.0
                    : 22.0;
        final stockLabelSize = isVerySmallCard
            ? 9.5
            : isSmallCard
                ? 10.0
                : 10.5;

        final showDescription = !isVerySmallCard &&
            product.description != null &&
            product.description!.isNotEmpty;
        final showButtons = onEdit != null || onDelete != null;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.grey.shade200,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: EdgeInsets.all(padding),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Badge de statut
                    Center(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isVerySmallCard ? 8 : 10,
                          vertical: isVerySmallCard ? 3 : 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getStockColor().withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _getStatusText(),
                          style: TextStyle(
                            fontSize: isVerySmallCard ? 9 : 10,
                            fontWeight: FontWeight.w600,
                            color: _getStockColor(),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),

                    SizedBox(height: isVerySmallCard ? 8 : 10),

                    // Icône
                    Center(
                      child: Container(
                        width: iconSize,
                        height: iconSize,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _getProductIcon(),
                          size: iconSize * 0.55,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),

                    SizedBox(height: isVerySmallCard ? 8 : 10),

                    // Nom du produit
                    Text(
                      product.name,
                      style: TextStyle(
                        fontSize: titleSize,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade900,
                        height: 1.3,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    if (showDescription) ...[
                      SizedBox(height: isVerySmallCard ? 3 : 4),
                      Text(
                        product.description!,
                        style: TextStyle(
                          fontSize: descSize,
                          color: Colors.grey.shade500,
                          height: 1.3,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],

                    SizedBox(height: isVerySmallCard ? 10 : 12),

                    // Ligne de séparation
                    Container(
                      height: 1,
                      color: Colors.grey.shade100,
                    ),

                    SizedBox(height: isVerySmallCard ? 10 : 12),

                    // Stock actuel et seuil
                    IntrinsicHeight(
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildStockInfo(
                              label: 'Stock',
                              value: product.currentQuantity.toString(),
                              unit: product.unit ?? '',
                              labelSize: stockLabelSize,
                              valueSize: stockValueSize,
                              isVerySmall: isVerySmallCard,
                            ),
                          ),
                          Container(
                            width: 1,
                            color: Colors.grey.shade100,
                          ),
                          Expanded(
                            child: _buildStockInfo(
                              label: 'Seuil',
                              value: product.alertThreshold.toString(),
                              unit: product.unit ?? '',
                              labelSize: stockLabelSize,
                              valueSize: stockValueSize,
                              isVerySmall: isVerySmallCard,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: isVerySmallCard ? 10 : 12),

                    // Barre de progression
                    _buildSimpleProgress(
                        isVerySmall: isVerySmallCard, isSmall: isSmallCard),

                    if (showButtons) ...[
                      SizedBox(height: isVerySmallCard ? 10 : 12),
                      _buildActionButtons(
                        isVerySmall: isVerySmallCard,
                        isSmall: isSmallCard,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStockInfo({
    required String label,
    required String value,
    required String unit,
    required double labelSize,
    required double valueSize,
    required bool isVerySmall,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: labelSize,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w500,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: valueSize,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade900,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (unit.isNotEmpty && !isVerySmall) ...[
              const SizedBox(width: 2),
              Flexible(
                child: Text(
                  unit,
                  style: TextStyle(
                    fontSize: labelSize,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildSimpleProgress({
    required bool isVerySmall,
    required bool isSmall,
  }) {
    final progress = _getStockProgress();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Niveau',
              style: TextStyle(
                fontSize: isVerySmall ? 10 : 11,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade500,
              ),
            ),
            Text(
              '${(progress * 100).toInt()}%',
              style: TextStyle(
                fontSize: isVerySmall ? 10 : 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 6,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(3),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: progress,
            child: Container(
              decoration: BoxDecoration(
                color: _getStockColor(),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons({
    required bool isVerySmall,
    required bool isSmall,
  }) {
    final iconSize = isVerySmall ? 16.0 : 18.0;
    final fontSize = isVerySmall ? 11.0 : 12.0;

    if (isVerySmall) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (onEdit != null)
            IconButton(
              onPressed: onEdit,
              icon: Icon(Icons.edit_outlined, size: iconSize),
              color: Colors.grey.shade600,
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(),
              tooltip: 'Modifier',
            ),
          if (onEdit != null && onDelete != null) const SizedBox(width: 8),
          if (onDelete != null)
            IconButton(
              onPressed: onDelete,
              icon: Icon(Icons.delete_outline, size: iconSize),
              color: Colors.grey.shade600,
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(),
              tooltip: 'Supprimer',
            ),
        ],
      );
    }

    return Row(
      children: [
        if (onEdit != null)
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onEdit,
              icon: Icon(Icons.edit_outlined, size: iconSize),
              label: Text(
                isSmall ? 'Edit' : 'Modifier',
                style: TextStyle(fontSize: fontSize),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.grey.shade700,
                side: BorderSide(color: Colors.grey.shade300),
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        if (onEdit != null && onDelete != null) const SizedBox(width: 8),
        if (onDelete != null)
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onDelete,
              icon: Icon(Icons.delete_outline, size: iconSize),
              label: Text(
                isSmall ? 'Suppr' : 'Supprimer',
                style: TextStyle(fontSize: fontSize),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.grey.shade700,
                side: BorderSide(color: Colors.grey.shade300),
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
      ],
    );
  }

  IconData _getProductIcon() {
    final name = product.name.toLowerCase();

    if (name.contains('stylo') ||
        name.contains('crayon') ||
        name.contains('feutre')) {
      return Icons.edit;
    } else if (name.contains('cahier') ||
        name.contains('papier') ||
        name.contains('ramette')) {
      return Icons.description;
    } else if (name.contains('agrafeuse') || name.contains('agrafe')) {
      return Icons.attach_file;
    } else if (name.contains('gomme')) {
      return Icons.cleaning_services;
    } else if (name.contains('post-it')) {
      return Icons.sticky_note_2;
    } else {
      return Icons.inventory_2;
    }
  }

  String _getStatusText() {
    if (product.isOutOfStock) return 'Rupture';
    if (product.isLowStock) return 'Stock faible';
    return 'Disponible';
  }

  Color _getStockColor() {
    if (product.isOutOfStock) return const Color(0xFFEF4444);
    if (product.isLowStock) return const Color(0xFFF59E0B);
    return const Color(0xFF10B981);
  }

  double _getStockProgress() {
    if (product.alertThreshold == 0) return 1.0;
    final maxStock = product.alertThreshold * 2;
    return (product.currentQuantity / maxStock).clamp(0.0, 1.0);
  }
}
