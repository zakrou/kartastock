import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/request_provider.dart';
import '../../providers/product_provider.dart';
import '../../models/request_model.dart';
import '../../models/product_model.dart';
import '../../utils/app_theme.dart';
import 'admin_create_request_screen.dart';

class RequestsManagementScreen extends StatefulWidget {
  const RequestsManagementScreen({super.key});

  @override
  State<RequestsManagementScreen> createState() =>
      _RequestsManagementScreenState();
}

class _RequestsManagementScreenState extends State<RequestsManagementScreen> {
  String _selectedFilter = 'pending';
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWeb = screenWidth > 900;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth <= 900;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          _buildHeader(isWeb, isMobile, isTablet),
          Expanded(
            child: Consumer<RequestProvider>(
              builder: (context, requestProvider, _) {
                if (requestProvider.isLoading &&
                    requestProvider.requests.isEmpty) {
                  return _buildLoadingState();
                }

                var requests = _filterRequests(requestProvider.requests);

                if (_searchQuery.isNotEmpty) {
                  requests = requests.where((r) {
                    return r.userName
                            .toLowerCase()
                            .contains(_searchQuery.toLowerCase()) ||
                        (r.department
                                ?.toLowerCase()
                                .contains(_searchQuery.toLowerCase()) ??
                            false);
                  }).toList();
                }

                if (requests.isEmpty) {
                  return _buildEmptyState(isMobile);
                }

                return RefreshIndicator(
                  onRefresh: () => requestProvider.loadAllRequests(),
                  color: AppColors.primary,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                          maxWidth: isWeb ? 1400 : double.infinity),
                      child: isWeb
                          ? _buildWebGrid(requests, screenWidth)
                          : _buildMobileList(requests, isMobile),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: isMobile
          ? FloatingActionButton.extended(
              onPressed: () => _navigateToCreateRequest(),
              backgroundColor: AppColors.primary,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'Nouvelle',
                style:
                    TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            )
          : null,
    );
  }

  Widget _buildHeader(bool isWeb, bool isMobile, bool isTablet) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey[200]!, width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWeb ? 32 : (isMobile ? 16 : 24),
            vertical: isWeb ? 24 : 16,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints:
                  BoxConstraints(maxWidth: isWeb ? 1400 : double.infinity),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTitleRow(isWeb, isMobile, isTablet),
                  SizedBox(height: isWeb ? 24 : 16),
                  _buildSearchAndFilters(isWeb, isMobile, isTablet),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitleRow(bool isWeb, bool isMobile, bool isTablet) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Gestion des Demandes',
                style: TextStyle(
                  fontSize: isWeb ? 26 : 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Approuvez ou rejetez les demandes de produits',
                style: TextStyle(
                  fontSize: isWeb ? 14 : 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (!isMobile) ...[
          const SizedBox(width: 16),
          _buildCountBadge(),
          const SizedBox(width: 12),
          _buildCreateButton(isWeb, isTablet),
        ] else ...[
          _buildCountBadge(),
        ],
      ],
    );
  }

  Widget _buildCountBadge() {
    return Consumer<RequestProvider>(
      builder: (context, provider, _) {
        var requests = _filterRequests(provider.requests);

        if (_searchQuery.isNotEmpty) {
          requests = requests.where((r) {
            return r.userName
                    .toLowerCase()
                    .contains(_searchQuery.toLowerCase()) ||
                (r.department
                        ?.toLowerCase()
                        .contains(_searchQuery.toLowerCase()) ??
                    false);
          }).toList();
        }

        final count = requests.length;
        if (count == 0) return const SizedBox.shrink();

        Color badgeColor;
        String label;

        switch (_selectedFilter) {
          case 'pending':
            badgeColor = AppColors.pendingColor;
            label = count.toString();
            break;
          case 'approved':
            badgeColor = AppColors.approvedColor;
            label = count.toString();
            break;
          case 'rejected':
            badgeColor = AppColors.rejectedColor;
            label = count.toString();
            break;
          default:
            badgeColor = Colors.grey[700]!;
            label = count.toString();
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: badgeColor.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: badgeColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: badgeColor,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCreateButton(bool isWeb, bool isTablet) {
    return ElevatedButton.icon(
      onPressed: () => _navigateToCreateRequest(),
      icon: const Icon(Icons.add_rounded, size: 18),
      label:
          isTablet ? const SizedBox.shrink() : const Text('Nouvelle demande'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 16 : 20,
          vertical: 12,
        ),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Widget _buildSearchAndFilters(bool isWeb, bool isMobile, bool isTablet) {
    if (isWeb && !isTablet) {
      return Row(
        children: [
          Expanded(flex: 2, child: _buildSearchBar()),
          const SizedBox(width: 16),
          Expanded(flex: 3, child: _buildFilterChips()),
        ],
      );
    }

    return Column(
      children: [
        _buildSearchBar(),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: _buildFilterChips(),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Rechercher...',
          hintStyle: TextStyle(fontSize: 14, color: Colors.grey[400]),
          prefixIcon:
              Icon(Icons.search_rounded, color: Colors.grey[400], size: 20),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.close_rounded,
                      size: 18, color: Colors.grey[400]),
                  onPressed: () {
                    setState(() {
                      _searchController.clear();
                      _searchQuery = '';
                    });
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        onChanged: (value) {
          setState(() => _searchQuery = value);
        },
      ),
    );
  }

  Widget _buildFilterChips() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildFilterChip(
          label: 'En attente',
          value: 'pending',
          icon: Icons.schedule_rounded,
          color: AppColors.pendingColor,
        ),
        const SizedBox(width: 8),
        _buildFilterChip(
          label: 'Validées',
          value: 'approved',
          icon: Icons.check_circle_rounded,
          color: AppColors.approvedColor,
        ),
        const SizedBox(width: 8),
        _buildFilterChip(
          label: 'Rejetées',
          value: 'rejected',
          icon: Icons.cancel_rounded,
          color: AppColors.rejectedColor,
        ),
        const SizedBox(width: 8),
        _buildFilterChip(
          label: 'Toutes',
          value: 'all',
          icon: Icons.apps_rounded,
          color: Colors.grey[700]!,
        ),
      ],
    );
  }

  Widget _buildFilterChip({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final isSelected = _selectedFilter == value;

    return InkWell(
      onTap: () => setState(() => _selectedFilter = value),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color : Colors.grey[300]!,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : color,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              color: AppColors.primary,
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Chargement...',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWebGrid(List<RequestModel> requests, double screenWidth) {
    int crossAxisCount;
    double childAspectRatio;

    if (screenWidth > 1400) {
      crossAxisCount = 3;
      childAspectRatio = 2.2;
    } else if (screenWidth > 1100) {
      crossAxisCount = 2;
      childAspectRatio = 2.0;
    } else {
      crossAxisCount = 2;
      childAspectRatio = 1.8;
    }

    return GridView.builder(
      padding: const EdgeInsets.all(24),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: childAspectRatio,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        return _ModernRequestCard(
          request: requests[index],
          onTap: () => _showApprovalDialog(context, requests[index]),
        );
      },
    );
  }

  Widget _buildMobileList(List<RequestModel> requests, bool isMobile) {
    return ListView.builder(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _ModernRequestCard(
            request: requests[index],
            onTap: () => _showApprovalDialog(context, requests[index]),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(bool isMobile) {
    IconData icon;
    String title;
    String subtitle;

    if (_searchQuery.isNotEmpty) {
      icon = Icons.search_off_rounded;
      title = 'Aucun résultat';
      subtitle = 'Essayez avec un autre terme';
    } else {
      switch (_selectedFilter) {
        case 'pending':
          icon = Icons.task_alt_rounded;
          title = 'Aucune demande en attente';
          subtitle = 'Toutes les demandes ont été traitées';
          break;
        case 'approved':
          icon = Icons.check_circle_outline_rounded;
          title = 'Aucune demande validée';
          subtitle = 'Les demandes validées apparaîtront ici';
          break;
        case 'rejected':
          icon = Icons.cancel_outlined;
          title = 'Aucune demande rejetée';
          subtitle = 'Les demandes rejetées apparaîtront ici';
          break;
        default:
          icon = Icons.inbox_rounded;
          title = 'Aucune demande';
          subtitle = 'Les nouvelles demandes apparaîtront ici';
      }
    }

    return Center(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 32 : 48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToCreateRequest() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminCreateRequestScreen(),
      ),
    ).then((_) {
      if (!mounted) return;
      context.read<RequestProvider>().loadAllRequests();
      context.read<ProductProvider>().loadProducts();
    });
  }

  List<RequestModel> _filterRequests(List<RequestModel> requests) {
    switch (_selectedFilter) {
      case 'pending':
        return requests.where((r) => r.isPending).toList();
      case 'approved':
        return requests.where((r) => r.isApproved || r.isPartial).toList();
      case 'rejected':
        return requests.where((r) => r.isRejected).toList();
      default:
        return requests;
    }
  }

  void _showApprovalDialog(BuildContext context, RequestModel request) {
    if (request.isPending) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => _ApprovalDialog(
          request: request,
          onComplete: () {
            context.read<RequestProvider>().loadAllRequests();
            context.read<ProductProvider>().loadProducts();
          },
        ),
      );
    } else {
      showDialog(
        context: context,
        builder: (context) => _RequestDetailsDialog(request: request),
      );
    }
  }
}

// ============================================
// Card moderne et simple
// ============================================
class _ModernRequestCard extends StatelessWidget {
  final RequestModel request;
  final VoidCallback onTap;

  const _ModernRequestCard({
    required this.request,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    _getStatusColor();
    final isExternal = request.department == 'Externe';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isExternal
                          ? [Colors.orange[400]!, Colors.orange[600]!]
                          : [AppColors.primary, AppColors.primaryDark],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      request.userName.isNotEmpty
                          ? request.userName[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                        color: isExternal
                            ? const Color.fromARGB(255, 255, 255, 255)
                            : const Color.fromARGB(255, 255, 255, 255),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.userName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatDate(request.createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(),
              ],
            ),

            const SizedBox(height: 12),
            Divider(height: 1, color: Colors.grey[200]),
            const SizedBox(height: 12),

            // Stats
            Row(
              children: [
                _buildStat(
                  icon: Icons.inventory_2_outlined,
                  label: '${request.items.length} produits',
                ),
                const SizedBox(width: 16),
                _buildStat(
                  icon: Icons.shopping_bag_outlined,
                  label: request.isPending
                      ? '${request.totalItems} articles'
                      : '${request.totalApprovedItems}/${request.totalItems}',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat({required IconData icon, required String label}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge() {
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

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Aujourd\'hui ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Hier';
    } else if (difference.inDays < 7) {
      return 'Il y a ${difference.inDays}j';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

// ============================================
// Dialog d'approbation simplifié
// ============================================
class _ApprovalDialog extends StatefulWidget {
  final RequestModel request;
  final VoidCallback onComplete;

  const _ApprovalDialog({
    required this.request,
    required this.onComplete,
  });

  @override
  State<_ApprovalDialog> createState() => _ApprovalDialogState();
}

class _ApprovalDialogState extends State<_ApprovalDialog> {
  late List<_EditableItem> _editableItems;
  final _noteController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _editableItems = widget.request.items.map((item) {
      return _EditableItem(
        item: item,
        isApproved: true,
        approvedQuantity: item.quantity,
      );
    }).toList();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  int get _totalApproved {
    return _editableItems
        .where((e) => e.isApproved)
        .fold(0, (sum, e) => sum + e.approvedQuantity);
  }

  int get _approvedCount {
    return _editableItems.where((e) => e.isApproved).length;
  }

  bool get _hasModifications {
    for (var i = 0; i < _editableItems.length; i++) {
      final editable = _editableItems[i];
      final original = widget.request.items[i];
      if (!editable.isApproved ||
          editable.approvedQuantity != original.quantity) {
        return true;
      }
    }
    return false;
  }

  Future<void> _handleApprove() async {
    if (_approvedCount == 0) {
      _showSnackBar(
          'Veuillez approuver au moins un article ou rejeter la demande',
          false);
      return;
    }

    setState(() => _isLoading = true);

    final modifiedItems = <RequestItemModel>[];
    for (var i = 0; i < _editableItems.length; i++) {
      final editable = _editableItems[i];
      final original = widget.request.items[i];

      modifiedItems.add(original.copyWith(
        approvedQuantity: editable.isApproved ? editable.approvedQuantity : 0,
        isApproved: editable.isApproved,
      ));
    }

    final success =
        await context.read<RequestProvider>().approveRequestWithModifications(
              requestId: widget.request.id,
              modifiedItems: modifiedItems,
              adminNote: _noteController.text.trim().isEmpty
                  ? null
                  : _noteController.text.trim(),
            );

    if (mounted) {
      setState(() => _isLoading = false);

      if (success) {
        Navigator.pop(context);
        widget.onComplete();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_hasModifications
                ? 'Demande validée avec modifications'
                : 'Demande validée'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        _showSnackBar(
          context.read<RequestProvider>().error ?? 'Erreur',
          false,
        );
      }
    }
  }

  Future<void> _handleReject() async {
    final note = await showDialog<String>(
      context: context,
      builder: (context) => _RejectNoteDialog(),
    );

    if (note == null) return;

    if (!mounted) return;

    setState(() => _isLoading = true);

    final success = await context.read<RequestProvider>().rejectRequest(
          requestId: widget.request.id,
          adminNote: note,
        );

    if (mounted) {
      setState(() => _isLoading = false);

      if (success) {
        Navigator.pop(context);
        widget.onComplete();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Demande rejetée'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _showSnackBar(String message, bool isSuccess) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isSuccess ? AppColors.success : AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isMobile = screenWidth < 600;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 24,
        vertical: isMobile ? 24 : 40,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isMobile ? screenWidth - 32 : 700,
          maxHeight: screenHeight * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(isMobile),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_hasModifications)
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.warning.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline,
                                color: AppColors.warning, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Modifications détectées: $_totalApproved/${widget.request.totalItems} articles',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.warning,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Text(
                      'Articles',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[200]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: _editableItems.asMap().entries.map((entry) {
                          final index = entry.key;
                          final editable = entry.value;
                          final isLast = index == _editableItems.length - 1;

                          return _buildEditableItem(
                              editable, index, isLast, isMobile);
                        }).toList(),
                      ),
                    ),
                    if (widget.request.note != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Note du demandeur',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Text(
                          widget.request.note!,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Text(
                      'Votre réponse (optionnelle)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _noteController,
                      maxLines: 2,
                      enabled: !_isLoading,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Ajoutez une note...',
                        hintStyle: const TextStyle(fontSize: 13),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide:
                              const BorderSide(color: AppColors.primary),
                        ),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _buildFooter(isMobile),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                widget.request.userName[0].toUpperCase(),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.request.userName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${widget.request.items.length} produits',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: _isLoading ? null : () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableItem(
      _EditableItem editable, int index, bool isLast, bool isMobile) {
    final item = editable.item;

    return Consumer<ProductProvider>(
      builder: (context, productProvider, _) {
        ProductModel? product;
        try {
          product = productProvider.products
              .firstWhere((p) => p.id == item.productId);
        } catch (e) {
          product = null;
        }

        final stockAvailable = product?.currentQuantity ?? 0;
        final isStockInsufficient = editable.approvedQuantity > stockAvailable;

        return Container(
          padding: EdgeInsets.all(isMobile ? 12 : 14),
          decoration: BoxDecoration(
            color: editable.isApproved ? Colors.white : Colors.grey[50],
            border: !isLast
                ? Border(bottom: BorderSide(color: Colors.grey[200]!))
                : null,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Checkbox(
                    value: editable.isApproved,
                    onChanged: _isLoading
                        ? null
                        : (value) {
                            setState(() {
                              _editableItems[index] = editable.copyWith(
                                isApproved: value ?? false,
                              );
                            });
                          },
                    activeColor: AppColors.approvedColor,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.productName,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: editable.isApproved
                                ? AppColors.textPrimary
                                : Colors.grey[500],
                            decoration: editable.isApproved
                                ? null
                                : TextDecoration.lineThrough,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Demandé: ${item.quantity} • Stock: $stockAvailable',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (editable.isApproved) ...[
                    IconButton(
                      icon: const Icon(Icons.remove, size: 16),
                      onPressed: _isLoading || editable.approvedQuantity <= 1
                          ? null
                          : () {
                              setState(() {
                                _editableItems[index] = editable.copyWith(
                                  approvedQuantity:
                                      editable.approvedQuantity - 1,
                                );
                              });
                            },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                    ),
                    SizedBox(
                      width: 40,
                      child: TextField(
                        controller: TextEditingController(
                          text: editable.approvedQuantity.toString(),
                        ),
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        enabled: !_isLoading,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isStockInsufficient ? AppColors.error : null,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: BorderSide(
                              color: isStockInsufficient
                                  ? AppColors.error
                                  : Colors.grey[300]!,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: BorderSide(
                              color: isStockInsufficient
                                  ? AppColors.error
                                  : Colors.grey[300]!,
                            ),
                          ),
                        ),
                        onChanged: (value) {
                          final qty = int.tryParse(value);
                          if (qty != null && qty > 0) {
                            setState(() {
                              _editableItems[index] = editable.copyWith(
                                approvedQuantity: qty,
                              );
                            });
                          }
                        },
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, size: 16),
                      onPressed: _isLoading
                          ? null
                          : () {
                              setState(() {
                                _editableItems[index] = editable.copyWith(
                                  approvedQuantity:
                                      editable.approvedQuantity + 1,
                                );
                              });
                            },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                    ),
                  ],
                ],
              ),
              if (editable.isApproved && isStockInsufficient)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber,
                          color: AppColors.error, size: 14),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'Stock insuffisant',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _editableItems[index] = editable.copyWith(
                              approvedQuantity: stockAvailable,
                            );
                          });
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Ajuster',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFooter(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
      ),
      child: isMobile
          ? Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleApprove,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.approvedColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(_isLoading ? 'Validation...' : 'Valider'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _isLoading ? null : _handleReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.rejectedColor,
                      side: const BorderSide(color: AppColors.rejectedColor),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Rejeter'),
                  ),
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isLoading ? null : _handleReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.rejectedColor,
                      side: const BorderSide(color: AppColors.rejectedColor),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Rejeter'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleApprove,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.approvedColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(_isLoading ? 'Validation...' : 'Valider'),
                  ),
                ),
              ],
            ),
    );
  }
}

class _EditableItem {
  final RequestItemModel item;
  final bool isApproved;
  final int approvedQuantity;

  _EditableItem({
    required this.item,
    required this.isApproved,
    required this.approvedQuantity,
  });

  _EditableItem copyWith({
    RequestItemModel? item,
    bool? isApproved,
    int? approvedQuantity,
  }) {
    return _EditableItem(
      item: item ?? this.item,
      isApproved: isApproved ?? this.isApproved,
      approvedQuantity: approvedQuantity ?? this.approvedQuantity,
    );
  }
}

// ============================================
// Dialog de rejet
// ============================================
class _RejectNoteDialog extends StatefulWidget {
  @override
  State<_RejectNoteDialog> createState() => _RejectNoteDialogState();
}

class _RejectNoteDialogState extends State<_RejectNoteDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 40,
        vertical: isMobile ? 24 : 40,
      ),
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxWidth: isMobile ? screenWidth - 40 : 450),
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 20 : 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cancel_outlined,
                color: AppColors.rejectedColor,
                size: isMobile ? 48 : 56,
              ),
              SizedBox(height: isMobile ? 16 : 20),
              Text(
                'Rejeter la demande',
                style: TextStyle(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Indiquez la raison du rejet',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: isMobile ? 20 : 24),
              TextField(
                controller: _controller,
                maxLines: isMobile ? 3 : 4,
                autofocus: !isMobile,
                decoration: InputDecoration(
                  hintText: 'Raison (obligatoire)',
                  filled: true,
                  fillColor: Colors.grey[50],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        const BorderSide(color: AppColors.rejectedColor),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
              SizedBox(height: isMobile ? 20 : 24),
              isMobile
                  ? Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              final text = _controller.text.trim();
                              if (text.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Veuillez entrer une raison'),
                                    backgroundColor: AppColors.error,
                                  ),
                                );
                                return;
                              }
                              Navigator.pop(context, text);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.rejectedColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text('Confirmer'),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text('Annuler'),
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text('Annuler'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: () {
                              final text = _controller.text.trim();
                              if (text.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Veuillez entrer une raison'),
                                    backgroundColor: AppColors.error,
                                  ),
                                );
                                return;
                              }
                              Navigator.pop(context, text);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.rejectedColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text('Confirmer'),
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
}

// ============================================
// Dialog de détails (demandes traitées)
// ============================================
class _RequestDetailsDialog extends StatelessWidget {
  final RequestModel request;

  const _RequestDetailsDialog({required this.request});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isMobile = screenWidth < 600;
    final statusColor = _getStatusColor();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 24,
        vertical: isMobile ? 24 : 40,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isMobile ? screenWidth - 32 : 600,
          maxHeight: screenHeight * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(isMobile ? 16 : 20),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        request.userName[0].toUpperCase(),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.userName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          _formatDate(request.createdAt),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getStatusText(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Produits',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[200]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: request.items.asMap().entries.map((entry) {
                          final index = entry.key;
                          final item = entry.value;
                          final isLast = index == request.items.length - 1;

                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: item.isApproved
                                  ? Colors.white
                                  : Colors.grey[50],
                              border: !isLast
                                  ? Border(
                                      bottom:
                                          BorderSide(color: Colors.grey[200]!))
                                  : null,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: item.isApproved
                                        ? AppColors.success
                                            .withValues(alpha: 0.1)
                                        : AppColors.rejectedColor
                                            .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    item.isApproved ? Icons.check : Icons.close,
                                    size: 16,
                                    color: item.isApproved
                                        ? AppColors.success
                                        : AppColors.rejectedColor,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.productName,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: item.isApproved
                                              ? AppColors.textPrimary
                                              : Colors.grey[500],
                                          decoration: item.isApproved
                                              ? null
                                              : TextDecoration.lineThrough,
                                        ),
                                      ),
                                      if (item.wasModified)
                                        Text(
                                          'Demandé: ${item.quantity}',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey[500],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                if (item.isApproved)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: item.wasModified
                                          ? AppColors.warning
                                              .withValues(alpha: 0.1)
                                          : AppColors.success
                                              .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      item.wasModified
                                          ? '${item.approvedQuantity}/${item.quantity}'
                                          : '×${item.finalQuantity}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: item.wasModified
                                            ? AppColors.warning
                                            : AppColors.success,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    if (request.note != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Note du demandeur',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Text(
                          request.note!,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                    ],
                    if (request.adminNote != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Réponse de l\'admin',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Text(
                          request.adminNote!,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
