import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/request_model.dart';
import '../utils/app_theme.dart';

class RequestCard extends StatelessWidget {
  final RequestModel request;
  final VoidCallback? onTap;
  final bool showActions;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  const RequestCard({
    super.key,
    required this.request,
    this.onTap,
    this.showActions = false,
    this.onApprove,
    this.onReject,
  });

  // Helpers responsivité
  bool _isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 600;
  bool _isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= 600 && width < 900;
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = _isMobile(context);
    final isTablet = _isTablet(context);

    final padding = isTablet ? 14.0 : (isMobile ? 12.0 : 16.0);
    final titleSize = isTablet ? 14.0 : (isMobile ? 15.0 : 16.0);
    final subtitleSize = isTablet ? 12.0 : (isMobile ? 13.0 : 14.0);
    final smallTextSize = isTablet ? 11.0 : (isMobile ? 12.0 : 13.0);
    final tinyTextSize = isTablet ? 10.0 : (isMobile ? 11.0 : 12.0);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // En-tête avec utilisateur et statut
              _buildHeader(context, titleSize, subtitleSize, isMobile),

              SizedBox(height: isMobile ? 12 : 16),

              // Liste des articles
              _buildItemsList(context, smallTextSize, tinyTextSize, isMobile),

              // Note de l'utilisateur
              if (request.note != null && request.note!.isNotEmpty) ...[
                SizedBox(height: isMobile ? 8 : 12),
                _buildUserNote(context, smallTextSize, isMobile),
              ],

              // Note admin
              if (request.adminNote != null &&
                  request.adminNote!.isNotEmpty) ...[
                SizedBox(height: isMobile ? 8 : 12),
                _buildAdminNote(context, smallTextSize, isMobile),
              ],

              SizedBox(height: isMobile ? 8 : 12),

              // Date
              _buildDateRow(context, tinyTextSize, isMobile),

              // Actions pour l'admin
              if (showActions && request.isPending) ...[
                SizedBox(height: isMobile ? 12 : 16),
                _buildActions(context, isMobile),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, double titleSize,
      double subtitleSize, bool isMobile) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                request.userName,
                style: TextStyle(
                  fontSize: titleSize,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
              if (request.department != null &&
                  request.department!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  request.department!,
                  style: TextStyle(
                    fontSize: subtitleSize,
                    color: AppColors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        _buildStatusBadge(isMobile),
      ],
    );
  }

  Widget _buildItemsList(BuildContext context, double smallTextSize,
      double tinyTextSize, bool isMobile) {
    final maxItems = isMobile ? 2 : 3;

    return Container(
      padding: EdgeInsets.all(isMobile ? 8 : 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${request.items.length} article(s) - Total: ${request.totalItems}',
            style: TextStyle(
              fontSize: tinyTextSize,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          ...request.items.take(maxItems).map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Icon(
                      item.isAvailable ? Icons.check_circle : Icons.warning,
                      size: isMobile ? 14 : 16,
                      color: item.isAvailable
                          ? AppColors.success
                          : AppColors.warning,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${item.productName} x${item.quantity}',
                        style: TextStyle(fontSize: smallTextSize),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              )),
          if (request.items.length > maxItems)
            Text(
              '+ ${request.items.length - maxItems} autre(s)',
              style: TextStyle(
                fontSize: tinyTextSize,
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildUserNote(BuildContext context, double fontSize, bool isMobile) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.note,
          size: isMobile ? 14 : 16,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            request.note!,
            style: TextStyle(
              fontSize: fontSize,
              color: AppColors.textSecondary,
              fontStyle: FontStyle.italic,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildAdminNote(BuildContext context, double fontSize, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 8 : 12),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.admin_panel_settings,
            size: isMobile ? 14 : 16,
            color: AppColors.info,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              request.adminNote!,
              style: TextStyle(
                fontSize: fontSize,
                color: AppColors.textPrimary,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateRow(BuildContext context, double fontSize, bool isMobile) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.access_time,
                size: isMobile ? 14 : 16, color: AppColors.textSecondary),
            const SizedBox(width: 4),
            Text(
              DateFormat('dd/MM/yyyy HH:mm').format(request.createdAt),
              style: TextStyle(
                fontSize: fontSize,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        if (request.processedAt != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.done,
                  size: isMobile ? 14 : 16, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(
                'Traité le ${DateFormat('dd/MM/yyyy').format(request.processedAt!)}',
                style: TextStyle(
                  fontSize: fontSize,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildActions(BuildContext context, bool isMobile) {
    final buttonPadding = isMobile
        ? const EdgeInsets.symmetric(vertical: 10)
        : const EdgeInsets.symmetric(vertical: 12);
    final iconSize = isMobile ? 16.0 : 18.0;
    final fontSize = isMobile ? 13.0 : 14.0;

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onReject,
            icon: Icon(Icons.close, size: iconSize),
            label: Text('Rejeter', style: TextStyle(fontSize: fontSize)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
              padding: buttonPadding,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onApprove,
            icon: Icon(Icons.check, size: iconSize),
            label: Text('Approuver', style: TextStyle(fontSize: fontSize)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              padding: buttonPadding,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(bool isMobile) {
    Color color;
    String text;
    IconData icon;

    if (request.isPending) {
      color = AppColors.pendingColor;
      text = 'En attente';
      icon = Icons.schedule;
    } else if (request.isApproved) {
      color = AppColors.approvedColor;
      text = 'Approuvée';
      icon = Icons.check_circle;
    } else {
      color = AppColors.rejectedColor;
      text = 'Rejetée';
      icon = Icons.cancel;
    }

    final badgePadding = isMobile
        ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4)
        : const EdgeInsets.symmetric(horizontal: 10, vertical: 4);
    final iconSize = isMobile ? 12.0 : 14.0;
    final fontSize = isMobile ? 10.0 : 12.0;

    return Container(
      padding: badgePadding,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
