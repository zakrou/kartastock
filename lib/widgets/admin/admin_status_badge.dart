import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../models/request_model.dart';

class AdminStatusBadge extends StatelessWidget {
  final RequestModel request;

  const AdminStatusBadge({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final color = _getStatusColor();
    final text = _getStatusText();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Color _getStatusColor() {
    if (request.isPending) return AppColors.pendingColor;
    if (request.isApproved) return AppColors.approvedColor;
    if (request.isPartial) return AppColors.warning;
    return AppColors.rejectedColor;
  }

  String _getStatusText() {
    if (request.isPending) return 'En attente';
    if (request.isApproved) return 'Validée';
    if (request.isPartial) return 'Partielle';
    return 'Rejetée';
  }
}
