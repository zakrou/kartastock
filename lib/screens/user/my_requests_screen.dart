import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/request_provider.dart';
import '../../models/request_model.dart';
import '../../utils/app_theme.dart';

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  String _selectedFilter = 'all';
  bool _isInitialized = false;

  // ==================== Helpers Responsivité ====================
  double _screenWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;
  bool _isMobile(BuildContext context) => _screenWidth(context) < 600;
  bool _isTablet(BuildContext context) =>
      _screenWidth(context) >= 600 && _screenWidth(context) < 900;
  bool _isDesktop(BuildContext context) => _screenWidth(context) >= 900;

  double _contentMaxWidth(BuildContext context) {
    if (_screenWidth(context) >= 1200) return 1400;
    if (_isDesktop(context)) return 1200;
    return double.infinity;
  }

  double _horizontalPadding(BuildContext context) {
    if (_screenWidth(context) >= 1200) return 32;
    if (_isDesktop(context)) return 24;
    if (_isTablet(context)) return 20;
    return 16;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _isInitialized = true;
      // Charger les demandes après le build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _refreshRequests(context);
      });
    }
  }

  // ==================== Build Principal ====================
  @override
  Widget build(BuildContext context) {
    final padding = _horizontalPadding(context);
    final maxWidth = _contentMaxWidth(context);
    final isMobile = _isMobile(context);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // Header
          _buildHeader(context, padding, maxWidth, isMobile),

          // Liste des demandes
          Expanded(
            child: Consumer<RequestProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading && provider.requests.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                final requests = _filterRequests(provider.requests);

                if (requests.isEmpty) {
                  return _buildEmptyState(context);
                }

                return RefreshIndicator(
                  onRefresh: () => _refreshRequests(context),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxWidth),
                      child: _buildRequestsList(context, requests),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ==================== Header ====================
  Widget _buildHeader(
      BuildContext context, double padding, double maxWidth, bool isMobile) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeaderTitle(context, isMobile),
                  SizedBox(height: isMobile ? 16 : 20),
                  _buildFilters(context, isMobile),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderTitle(BuildContext context, bool isMobile) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(isMobile ? 10 : 12),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.assignment_outlined,
            color: AppColors.primary,
            size: isMobile ? 24 : 28,
          ),
        ),
        SizedBox(width: isMobile ? 12 : 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Mes demandes',
                style: TextStyle(
                  fontSize: isMobile ? 20 : 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Suivez l\'état de vos demandes',
                style: TextStyle(
                  fontSize: isMobile ? 13 : 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () => _refreshRequests(context),
          tooltip: 'Actualiser',
          iconSize: isMobile ? 20 : 24,
        ),
      ],
    );
  }

  // ==================== Filtres ====================
  Widget _buildFilters(BuildContext context, bool isMobile) {
    final filters = [
      _FilterData('Toutes', 'all', AppColors.primary, Icons.grid_view),
      _FilterData(
          'En attente', 'pending', AppColors.pendingColor, Icons.schedule),
      _FilterData(
          'Validées', 'approved', AppColors.approvedColor, Icons.check_circle),
      _FilterData('Partielles', 'partial', AppColors.warning, Icons.rule),
      _FilterData(
          'Rejetées', 'rejected', AppColors.rejectedColor, Icons.cancel),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters
            .map((f) => Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: _buildFilterChip(context, f, isMobile),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildFilterChip(
      BuildContext context, _FilterData filter, bool isMobile) {
    final isSelected = _selectedFilter == filter.value;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          if (_selectedFilter != filter.value) {
            setState(() => _selectedFilter = filter.value);
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 14 : 18,
            vertical: isMobile ? 10 : 12,
          ),
          decoration: BoxDecoration(
            color: isSelected ? filter.color : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? filter.color : Colors.grey[300]!,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: filter.color.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                filter.icon,
                size: isMobile ? 16 : 18,
                color: isSelected ? Colors.white : filter.color,
              ),
              const SizedBox(width: 8),
              Text(
                filter.label,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  fontSize: isMobile ? 13 : 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== Liste des demandes ====================
  Widget _buildRequestsList(BuildContext context, List<RequestModel> requests) {
    final padding = _horizontalPadding(context);

    // Utiliser uniquement ListView pour éviter les problèmes d'aspect ratio
    return ListView.builder(
      padding: EdgeInsets.all(padding),
      itemCount: requests.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: _RequestCard(request: requests[index]),
      ),
    );
  }

  // ==================== État vide ====================
  Widget _buildEmptyState(BuildContext context) {
    final isMobile = _isMobile(context);

    final Map<String, Map<String, dynamic>> emptyStates = {
      'pending': {
        'icon': Icons.schedule_outlined,
        'title': 'Aucune demande en attente',
        'subtitle': 'Toutes vos demandes ont été traitées',
      },
      'approved': {
        'icon': Icons.check_circle_outline,
        'title': 'Aucune demande validée',
        'subtitle': 'Vos demandes validées apparaîtront ici',
      },
      'partial': {
        'icon': Icons.rule_outlined,
        'title': 'Aucune demande partielle',
        'subtitle': 'Les demandes partiellement validées apparaîtront ici',
      },
      'rejected': {
        'icon': Icons.cancel_outlined,
        'title': 'Aucune demande rejetée',
        'subtitle': 'C\'est une bonne nouvelle !',
      },
      'all': {
        'icon': Icons.assignment_outlined,
        'title': 'Aucune demande',
        'subtitle': 'Créez votre première demande pour commencer',
      },
    };

    final state = emptyStates[_selectedFilter] ?? emptyStates['all']!;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 24 : 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(isMobile ? 24 : 32),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: Icon(
                state['icon'] as IconData,
                size: isMobile ? 60 : 80,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              state['title'] as String,
              style: TextStyle(
                fontSize: isMobile ? 18 : 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              state['subtitle'] as String,
              style: TextStyle(
                fontSize: isMobile ? 13 : 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ==================== Utilitaires ====================
  List<RequestModel> _filterRequests(List<RequestModel> requests) {
    switch (_selectedFilter) {
      case 'pending':
        return requests.where((r) => r.isPending).toList();
      case 'approved':
        return requests.where((r) => r.status == 'approved').toList();
      case 'partial':
        return requests.where((r) => r.isPartial).toList();
      case 'rejected':
        return requests.where((r) => r.isRejected).toList();
      default:
        return requests;
    }
  }

  Future<void> _refreshRequests(BuildContext context) async {
    final authProvider = context.read<AuthProvider>();
    final userId = authProvider.currentUser?.id;
    if (userId != null) {
      await context.read<RequestProvider>().loadUserRequests(userId);
    }
  }
}

// ==================== Filter Data ====================
class _FilterData {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  _FilterData(this.label, this.value, this.color, this.icon);
}

// ==================== Carte de demande ====================
class _RequestCard extends StatelessWidget {
  final RequestModel request;

  const _RequestCard({required this.request});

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
    final cardPadding = isTablet ? 14.0 : (isMobile ? 16.0 : 18.0);

    final statusInfo = _getStatusInfo();
    final totalItems = request.items.length;
    final totalQuantity =
        request.items.fold<int>(0, (sum, item) => sum + item.quantity);
    final approvedCount = request.approvedItemsCount;
    final rejectedCount = request.rejectedItemsCount;
    final hasModifications = request.hasModifications;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showDetails(context),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: EdgeInsets.all(cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header avec statut
                _buildHeader(context, statusInfo, isTablet, isMobile),

                SizedBox(height: isTablet ? 10 : 12),
                Divider(color: Colors.grey[200], height: 1),
                SizedBox(height: isTablet ? 10 : 12),

                // Infos principales
                _buildInfoChips(
                    context, totalItems, totalQuantity, isTablet, isMobile),

                // Indicateurs de modifications
                if (!request.isPending &&
                    (hasModifications || rejectedCount > 0)) ...[
                  SizedBox(height: isTablet ? 8 : 10),
                  _buildModificationIndicators(context, approvedCount,
                      rejectedCount, hasModifications, isTablet, isMobile),
                ],

                // Note utilisateur
                if (request.note != null && request.note!.isNotEmpty) ...[
                  SizedBox(height: isMobile ? 10 : 12),
                  _buildNote(context, request.note!, Icons.note_outlined,
                      Colors.grey, isMobile),
                ],

                // Note admin
                if (request.adminNote != null &&
                    request.adminNote!.isNotEmpty) ...[
                  SizedBox(height: isMobile ? 10 : 12),
                  _buildNote(context, request.adminNote!,
                      Icons.admin_panel_settings, AppColors.info, isMobile),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  _StatusInfo _getStatusInfo() {
    if (request.isPending) {
      return _StatusInfo(
        color: AppColors.pendingColor,
        text: 'En attente',
        icon: Icons.schedule,
      );
    } else if (request.isPartial) {
      return _StatusInfo(
        color: AppColors.warning,
        text: 'Partielle',
        icon: Icons.rule,
      );
    } else if (request.status == 'approved') {
      return _StatusInfo(
        color: AppColors.approvedColor,
        text: 'Validée',
        icon: Icons.check_circle,
      );
    } else {
      return _StatusInfo(
        color: AppColors.rejectedColor,
        text: 'Rejetée',
        icon: Icons.cancel,
      );
    }
  }

  Widget _buildHeader(
      BuildContext context, _StatusInfo status, bool isTablet, bool isMobile) {
    final iconSize = isTablet ? 16.0 : (isMobile ? 18.0 : 20.0);
    final titleSize = isTablet ? 13.0 : (isMobile ? 14.0 : 16.0);
    final dateSize = isTablet ? 10.0 : (isMobile ? 11.0 : 12.0);
    final badgeSize = isTablet ? 10.0 : (isMobile ? 11.0 : 12.0);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(isTablet ? 6 : (isMobile ? 8 : 10)),
          decoration: BoxDecoration(
            color: status.color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(status.icon, color: status.color, size: iconSize),
        ),
        SizedBox(width: isTablet ? 8 : 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Demande #${request.id.length > 8 ? request.id.substring(0, 8) : request.id}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: titleSize,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
              SizedBox(height: isTablet ? 2 : 4),
              Text(
                _formatDate(request.createdAt),
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: dateSize,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          flex: 0,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? 8 : (isMobile ? 10 : 12),
              vertical: isTablet ? 4 : 6,
            ),
            decoration: BoxDecoration(
              color: status.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: status.color.withValues(alpha: 0.3)),
            ),
            child: Text(
              status.text,
              style: TextStyle(
                color: status.color,
                fontWeight: FontWeight.bold,
                fontSize: badgeSize,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChips(BuildContext context, int totalItems,
      int totalQuantity, bool isTablet, bool isMobile) {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        _buildChip(
          context,
          Icons.inventory_2_outlined,
          '$totalItems produit${totalItems > 1 ? 's' : ''}',
          AppColors.primary,
          isTablet,
          isMobile,
        ),
        _buildChip(
          context,
          Icons.shopping_cart_outlined,
          '$totalQuantity article${totalQuantity > 1 ? 's' : ''}',
          Colors.orange,
          isTablet,
          isMobile,
        ),
      ],
    );
  }

  Widget _buildChip(BuildContext context, IconData icon, String text,
      Color color, bool isTablet, bool isMobile) {
    final fontSize = isTablet ? 10.0 : (isMobile ? 11.0 : 12.0);
    final iconSize = isTablet ? 13.0 : (isMobile ? 14.0 : 16.0);
    final hPadding = isTablet ? 8.0 : (isMobile ? 10.0 : 12.0);
    final vPadding = isTablet ? 5.0 : (isMobile ? 6.0 : 8.0);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: vPadding),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModificationIndicators(
    BuildContext context,
    int approvedCount,
    int rejectedCount,
    bool hasModifications,
    bool isTablet,
    bool isMobile,
  ) {
    final fontSize = isTablet ? 9.0 : (isMobile ? 10.0 : 11.0);
    final iconSize = isTablet ? 12.0 : (isMobile ? 13.0 : 14.0);

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        if (approvedCount > 0)
          _buildMiniIndicator(
            Icons.check_circle_outline,
            '$approvedCount validé${approvedCount > 1 ? 's' : ''}',
            AppColors.approvedColor,
            fontSize,
            iconSize,
          ),
        if (rejectedCount > 0)
          _buildMiniIndicator(
            Icons.cancel_outlined,
            '$rejectedCount refusé${rejectedCount > 1 ? 's' : ''}',
            AppColors.rejectedColor,
            fontSize,
            iconSize,
          ),
        if (hasModifications)
          _buildMiniIndicator(
            Icons.edit_outlined,
            'Qté modifiée',
            AppColors.warning,
            fontSize,
            iconSize,
          ),
      ],
    );
  }

  Widget _buildMiniIndicator(IconData icon, String text, Color color,
      double fontSize, double iconSize) {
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
          Icon(icon, size: iconSize, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNote(BuildContext context, String note, IconData icon,
      Color color, bool isMobile) {
    final fontSize = isMobile ? 12.0 : 13.0;
    final iconSize = isMobile ? 14.0 : 16.0;
    final padding = isMobile ? 10.0 : 12.0;

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: color == Colors.grey
            ? Colors.grey[50]
            : color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color == Colors.grey
              ? Colors.grey[200]!
              : color.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: iconSize,
            color: color == Colors.grey ? Colors.grey[600] : color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              note,
              style: TextStyle(
                fontSize: fontSize,
                color: color == Colors.grey ? Colors.grey[700] : color,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Aujourd\'hui à ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Hier à ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays < 7) {
      return 'Il y a ${difference.inDays} jours';
    }
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _RequestDetailsDialog(request: request),
    );
  }
}

class _StatusInfo {
  final Color color;
  final String text;
  final IconData icon;

  _StatusInfo({required this.color, required this.text, required this.icon});
}

// ==================== Dialog Détails ====================
class _RequestDetailsDialog extends StatelessWidget {
  final RequestModel request;

  const _RequestDetailsDialog({required this.request});

  bool _isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 600;

  double _dialogMaxWidth(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 600) return width * 0.95;
    if (width < 900) return 600;
    return 700;
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = _isMobile(context);
    final status = _getStatusInfo();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: EdgeInsets.all(isMobile ? 16 : 40),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: _dialogMaxWidth(context),
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDialogHeader(context, status, isMobile),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildGeneralInfo(context, isMobile),
                    SizedBox(height: isMobile ? 20 : 24),
                    _buildProductsSection(context, isMobile),
                    if (request.note != null && request.note!.isNotEmpty) ...[
                      SizedBox(height: isMobile ? 20 : 24),
                      _buildNoteCard(context, 'Votre note', request.note!,
                          Icons.note_outlined, AppColors.primary, isMobile),
                    ],
                    if (request.adminNote != null &&
                        request.adminNote!.isNotEmpty) ...[
                      SizedBox(height: isMobile ? 20 : 24),
                      _buildNoteCard(
                          context,
                          'Réponse de l\'administrateur',
                          request.adminNote!,
                          Icons.admin_panel_settings,
                          AppColors.info,
                          isMobile),
                    ],
                    SizedBox(height: isMobile ? 20 : 24),
                    _buildCloseButton(context, isMobile),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _StatusInfo _getStatusInfo() {
    if (request.isPending) {
      return _StatusInfo(
          color: AppColors.pendingColor,
          text: 'En attente',
          icon: Icons.schedule);
    } else if (request.isPartial) {
      return _StatusInfo(
          color: AppColors.warning, text: 'Partielle', icon: Icons.rule);
    } else if (request.status == 'approved') {
      return _StatusInfo(
          color: AppColors.approvedColor,
          text: 'Validée',
          icon: Icons.check_circle);
    }
    return _StatusInfo(
        color: AppColors.rejectedColor, text: 'Rejetée', icon: Icons.cancel);
  }

  Widget _buildDialogHeader(
      BuildContext context, _StatusInfo status, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            status.color.withValues(alpha: 0.1),
            status.color.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(isMobile ? 10 : 12),
                decoration: BoxDecoration(
                  color: status.color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(status.icon,
                    color: status.color, size: isMobile ? 24 : 28),
              ),
              SizedBox(width: isMobile ? 12 : 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Détails de la demande',
                      style: TextStyle(
                        fontSize: isMobile ? 18 : 20,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ID: ${request.id.length > 8 ? request.id.substring(0, 8) : request.id}',
                      style: TextStyle(
                        fontSize: isMobile ? 12 : 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              if (!isMobile)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: status.color,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status.text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
          if (isMobile) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: status.color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status.text,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
          if (!request.isPending && request.hasModifications) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border:
                    Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      color: AppColors.warning, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Certaines quantités ont été ajustées par l\'administrateur',
                      style: TextStyle(
                        color: AppColors.warning,
                        fontSize: isMobile ? 12 : 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGeneralInfo(BuildContext context, bool isMobile) {
    return _buildSection(
      context,
      'Informations générales',
      Icons.info_outline,
      [
        _buildInfoRow(context, Icons.person_outline, 'Demandeur',
            request.userName, isMobile),
        _buildInfoRow(context, Icons.business_outlined, 'Département',
            request.department ?? 'Non spécifié', isMobile),
        _buildInfoRow(context, Icons.calendar_today, 'Date de création',
            _formatDateTime(request.createdAt), isMobile),
        if (!request.isPending)
          _buildInfoRow(
            context,
            Icons.summarize_outlined,
            'Résumé',
            '${request.approvedItemsCount} validé(s), ${request.rejectedItemsCount} refusé(s)',
            isMobile,
          ),
      ],
      isMobile,
    );
  }

  Widget _buildProductsSection(BuildContext context, bool isMobile) {
    return _buildSection(
      context,
      'Produits demandés',
      Icons.inventory_2_outlined,
      request.items
          .map<Widget>((item) => _buildProductItem(context, item, isMobile))
          .toList(),
      isMobile,
    );
  }

  Widget _buildSection(BuildContext context, String title, IconData icon,
      List<Widget> children, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(icon, size: isMobile ? 18 : 20, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: isMobile ? 15 : 16,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        SizedBox(height: isMobile ? 12 : 16),
        ...children,
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label,
      String value, bool isMobile) {
    return Padding(
      padding: EdgeInsets.only(bottom: isMobile ? 10 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child:
                Icon(icon, size: isMobile ? 16 : 18, color: Colors.grey[700]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: isMobile ? 11 : 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: isMobile ? 13 : 14,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductItem(
      BuildContext context, RequestItemModel item, bool isMobile) {
    final wasRejected = item.wasRejected;
    final wasModified = item.wasModified;
    final isPending = request.isPending;

    Color itemColor;
    IconData itemIcon;

    if (isPending) {
      itemColor = AppColors.pendingColor;
      itemIcon = Icons.schedule;
    } else if (wasRejected) {
      itemColor = AppColors.rejectedColor;
      itemIcon = Icons.cancel;
    } else if (wasModified) {
      itemColor = AppColors.warning;
      itemIcon = Icons.edit;
    } else {
      itemColor = AppColors.approvedColor;
      itemIcon = Icons.check_circle;
    }

    return Container(
      margin: EdgeInsets.only(bottom: isMobile ? 10 : 12),
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: wasRejected ? Colors.grey[50] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: wasRejected
              ? Colors.grey[300]!
              : itemColor.withValues(alpha: 0.3),
          width: wasModified || wasRejected ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isMobile ? 8 : 10),
            decoration: BoxDecoration(
              color: itemColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(itemIcon, color: itemColor, size: isMobile ? 18 : 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.productName,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: isMobile ? 13 : 14,
                    decoration: wasRejected ? TextDecoration.lineThrough : null,
                    color: wasRejected ? Colors.grey[500] : null,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 4),
                if (isPending)
                  Text(
                    'Quantité: ${item.quantity} ${item.unit ?? 'unité(s)'}',
                    style: TextStyle(
                      fontSize: isMobile ? 11 : 12,
                      color: Colors.grey[600],
                    ),
                  )
                else if (wasRejected)
                  Text(
                    'Demandé: ${item.quantity} — Non accordé',
                    style: TextStyle(
                      fontSize: isMobile ? 11 : 12,
                      color: Colors.grey[500],
                    ),
                  )
                else if (wasModified)
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Demandé: ${item.quantity}',
                        style: TextStyle(
                          fontSize: isMobile ? 11 : 12,
                          color: Colors.grey[500],
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const Icon(Icons.arrow_forward,
                          size: 12, color: AppColors.warning),
                      Text(
                        'Accordé: ${item.approvedQuantity}',
                        style: TextStyle(
                          fontSize: isMobile ? 11 : 12,
                          color: AppColors.warning,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    'Accordé: ${item.finalQuantity} ${item.unit ?? 'unité(s)'}',
                    style: TextStyle(
                      fontSize: isMobile ? 11 : 12,
                      color: AppColors.approvedColor,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _buildQuantityBadge(
              item, isPending, wasRejected, wasModified, isMobile),
        ],
      ),
    );
  }

  Widget _buildQuantityBadge(RequestItemModel item, bool isPending,
      bool wasRejected, bool wasModified, bool isMobile) {
    if (wasRejected) {
      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 8 : 10,
          vertical: isMobile ? 4 : 5,
        ),
        decoration: BoxDecoration(
          color: AppColors.rejectedColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border:
              Border.all(color: AppColors.rejectedColor.withValues(alpha: 0.3)),
        ),
        child: Text(
          'Refusé',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.rejectedColor,
            fontSize: isMobile ? 10 : 11,
          ),
        ),
      );
    }

    if (wasModified) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 10 : 12,
              vertical: isMobile ? 5 : 6,
            ),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${item.approvedQuantity}/${item.quantity}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.warning,
                fontSize: isMobile ? 13 : 14,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Modifié',
            style: TextStyle(
              color: AppColors.warning,
              fontSize: isMobile ? 9 : 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 10 : 12,
        vertical: isMobile ? 5 : 6,
      ),
      decoration: BoxDecoration(
        color: (isPending ? AppColors.primary : AppColors.approvedColor)
            .withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '×${item.finalQuantity}',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: isPending ? AppColors.primary : AppColors.approvedColor,
          fontSize: isMobile ? 13 : 14,
        ),
      ),
    );
  }

  Widget _buildNoteCard(BuildContext context, String title, String content,
      IconData icon, Color color, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: isMobile ? 18 : 20, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: isMobile ? 13 : 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: TextStyle(
              fontSize: isMobile ? 13 : 14,
              color: Colors.grey[800],
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCloseButton(BuildContext context, bool isMobile) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => Navigator.pop(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: isMobile ? 14 : 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: Text(
          'Fermer',
          style: TextStyle(
            fontSize: isMobile ? 14 : 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  String _formatDateTime(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} à ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
