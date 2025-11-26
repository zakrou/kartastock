import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/request_provider.dart';
import '../../models/product_model.dart';
import '../../widgets/product_card.dart';
import '../../widgets/custom_text_field.dart';
import '../../services/product_export_service.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isExporting = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _exportToPdf(List<ProductModel> products) async {
    setState(() => _isExporting = true);

    try {
      final requestProvider = context.read<RequestProvider>();
      final requests = requestProvider.requests;

      final fileName = await ProductExportService.exportToPDF(
        products: products,
        requests: requests.isNotEmpty ? requests : null,
      );

      if (mounted) {
        setState(() => _isExporting = false);

        if (fileName != null) {
          _showSuccessSnackBar('PDF exporté: $fileName');
        } else {
          _showErrorSnackBar('Erreur lors de l\'export PDF');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isExporting = false);
        _showErrorSnackBar('Erreur: ${e.toString()}');
      }
    }
  }

  Future<void> _exportToExcel(List<ProductModel> products) async {
    setState(() => _isExporting = true);

    try {
      final requestProvider = context.read<RequestProvider>();
      final requests = requestProvider.requests;

      final fileName = await ProductExportService.exportToExcel(
        products: products,
        requests: requests.isNotEmpty ? requests : null,
      );

      if (mounted) {
        setState(() => _isExporting = false);

        if (fileName != null) {
          _showSuccessSnackBar('Excel exporté: $fileName');
        } else {
          _showErrorSnackBar('Erreur lors de l\'export Excel');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isExporting = false);
        _showErrorSnackBar('Erreur: ${e.toString()}');
      }
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _showExportMenu(BuildContext context, List<ProductModel> products) {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final RenderBox overlay =
        Navigator.of(context).overlay!.context.findRenderObject() as RenderBox;
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset.zero, ancestor: overlay),
        button.localToGlobal(button.size.bottomRight(Offset.zero),
            ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );

    showMenu<String>(
      context: context,
      position: position,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      items: [
        const PopupMenuItem<String>(
          value: 'pdf',
          child: Row(
            children: [
              Icon(Icons.picture_as_pdf, size: 20),
              SizedBox(width: 12),
              Text('Exporter en PDF'),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'excel',
          child: Row(
            children: [
              Icon(Icons.table_chart, size: 20),
              SizedBox(width: 12),
              Text('Exporter en Excel'),
            ],
          ),
        ),
      ],
    ).then((value) {
      if (!mounted) return;
      if (value == 'pdf') {
        _exportToPdf(products);
      } else if (value == 'excel') {
        _exportToExcel(products);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth > 1200;
    final bool isTablet = screenWidth > 600 && screenWidth <= 1200;
    final bool isMobile = screenWidth <= 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // En-tête simple
        _buildHeader(context, isDesktop, isTablet, isMobile),

        const SizedBox(height: 20),

        // Liste des produits
        Expanded(
          child: Consumer<ProductProvider>(
            builder: (context, productProvider, _) {
              if (productProvider.isLoading &&
                  productProvider.products.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              final products = _searchQuery.isEmpty
                  ? productProvider.products
                  : productProvider.searchProducts(_searchQuery);

              if (products.isEmpty) {
                return _buildEmptyState(context, isMobile);
              }

              return _buildProductGrid(
                  context, products, isDesktop, isTablet, isMobile);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(
      BuildContext context, bool isDesktop, bool isTablet, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isDesktop
          ? 24
          : isMobile
              ? 16
              : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isDesktop || isTablet)
            _buildDesktopHeader(context, isDesktop)
          else
            _buildMobileHeader(context),

          SizedBox(height: isMobile ? 16 : 20),

          // Barre de recherche
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(10),
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher un produit...',
                hintStyle: TextStyle(color: Colors.grey.shade400),
                prefixIcon: Icon(Icons.search, color: Colors.grey.shade400),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 20),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopHeader(BuildContext context, bool isDesktop) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, _) {
        final products = _searchQuery.isEmpty
            ? productProvider.products
            : productProvider.searchProducts(_searchQuery);

        return Row(
          children: [
            Icon(
              Icons.inventory_2,
              size: isDesktop ? 32 : 28,
              color: Colors.grey.shade700,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gestion des Produits',
                    style: TextStyle(
                      fontSize: isDesktop ? 24 : 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${products.length} produit${products.length > 1 ? 's' : ''}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Builder(
              builder: (buttonContext) => OutlinedButton.icon(
                onPressed: _isExporting || products.isEmpty
                    ? null
                    : () => _showExportMenu(buttonContext, products),
                icon: _isExporting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.download, size: 18),
                label: const Text('Exporter'),
                style: OutlinedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  side: BorderSide(color: Colors.grey.shade300),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: () => _showProductDialog(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Nouveau produit'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade900,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMobileHeader(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, _) {
        final products = _searchQuery.isEmpty
            ? productProvider.products
            : productProvider.searchProducts(_searchQuery);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.inventory_2, size: 28, color: Colors.grey.shade700),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Produits',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade900,
                        ),
                      ),
                      Text(
                        '${products.length} total',
                        style: TextStyle(
                            fontSize: 13, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Builder(
                    builder: (buttonContext) => OutlinedButton.icon(
                      onPressed: _isExporting || products.isEmpty
                          ? null
                          : () => _showExportMenu(buttonContext, products),
                      icon: _isExporting
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.download, size: 16),
                      label: const Text('Export'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () => _showProductDialog(context),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Nouveau'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade900,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isMobile) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        padding: EdgeInsets.all(isMobile ? 24 : 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _searchQuery.isEmpty ? Icons.inventory_2 : Icons.search_off,
                size: 48,
                color: Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _searchQuery.isEmpty ? 'Aucun produit' : 'Aucun résultat',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _searchQuery.isEmpty
                  ? 'Commencez par ajouter des produits'
                  : 'Essayez avec un autre terme',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            if (_searchQuery.isEmpty) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => _showProductDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Ajouter un produit'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade900,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProductGrid(
    BuildContext context,
    List<ProductModel> products,
    bool isDesktop,
    bool isTablet,
    bool isMobile,
  ) {
    // Ajuster le ratio selon la taille d'écran
    double childAspectRatio;
    if (isMobile) {
      childAspectRatio = 1.1; // Cards plus carrées sur mobile
    } else if (isTablet) {
      childAspectRatio = 1.0; // Cards carrées sur tablette
    } else {
      childAspectRatio = 0.85; // Cards plus hautes sur desktop
    }

    return RefreshIndicator(
      onRefresh: () => context.read<ProductProvider>().loadProducts(),
      child: GridView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _getCrossAxisCount(MediaQuery.of(context).size.width),
          crossAxisSpacing: isDesktop ? 20 : 16,
          mainAxisSpacing: isDesktop ? 20 : 16,
          childAspectRatio: childAspectRatio,
        ),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return ProductCard(
            product: product,
            onTap: () => _showProductDialog(context, product: product),
            onEdit: () => _showProductDialog(context, product: product),
            onDelete: () => _confirmDelete(context, product),
          );
        },
      ),
    );
  }

  int _getCrossAxisCount(double width) {
    if (width > 1600) return 5;
    if (width > 1400) return 4;
    if (width > 1000) return 3;
    if (width > 700) return 2;
    return 1;
  }

  void _showProductDialog(BuildContext context, {ProductModel? product}) {
    showDialog(
      context: context,
      builder: (context) => _ProductDialog(product: product),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, ProductModel product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Confirmer la suppression'),
        content: Text('Voulez-vous vraiment supprimer "${product.name}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final success =
          await context.read<ProductProvider>().deleteProduct(product.id);

      if (context.mounted) {
        if (success) {
          _showSuccessSnackBar('Produit supprimé avec succès');
        } else {
          _showErrorSnackBar('Erreur lors de la suppression');
        }
      }
    }
  }
}

class _ProductDialog extends StatefulWidget {
  final ProductModel? product;

  const _ProductDialog({this.product});

  @override
  State<_ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<_ProductDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _quantityController;
  late final TextEditingController _thresholdController;
  late final TextEditingController _unitController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name);
    _descriptionController =
        TextEditingController(text: widget.product?.description);
    _quantityController = TextEditingController(
      text: widget.product?.currentQuantity.toString() ?? '0',
    );
    _thresholdController = TextEditingController(
      text: widget.product?.alertThreshold.toString() ?? '10',
    );
    _unitController = TextEditingController(
      text: widget.product?.unit ?? 'pièce',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _thresholdController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final productProvider = context.read<ProductProvider>();
    final bool success;

    if (widget.product == null) {
      success = await productProvider.createProduct(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        currentQuantity: int.parse(_quantityController.text),
        alertThreshold: int.parse(_thresholdController.text),
        unit: _unitController.text.trim(),
      );
    } else {
      success = await productProvider.updateProduct(
        productId: widget.product!.id,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        currentQuantity: int.parse(_quantityController.text),
        alertThreshold: int.parse(_thresholdController.text),
        unit: _unitController.text.trim(),
      );
    }

    if (mounted) {
      setState(() => _isLoading = false);
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                success ? Icons.check_circle : Icons.error,
                color: Colors.white,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  success
                      ? widget.product == null
                          ? 'Produit créé avec succès'
                          : 'Produit modifié avec succès'
                      : productProvider.error ?? 'Une erreur est survenue',
                ),
              ),
            ],
          ),
          backgroundColor:
              success ? const Color(0xFF10B981) : const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxWidth: isDesktop ? 500 : double.infinity),
        child: Padding(
          padding: EdgeInsets.all(isDesktop ? 24 : 20),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.product == null
                        ? 'Nouveau produit'
                        : 'Modifier le produit',
                    style: TextStyle(
                      fontSize: isDesktop ? 20 : 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade900,
                    ),
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    label: 'Nom du produit *',
                    controller: _nameController,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Veuillez entrer le nom du produit';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Description',
                    controller: _descriptionController,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Quantité actuelle *',
                          controller: _quantityController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Requis';
                            if (int.tryParse(value) == null) return 'Invalide';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomTextField(
                          label: 'Seuil d\'alerte *',
                          controller: _thresholdController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Requis';
                            if (int.tryParse(value) == null) return 'Invalide';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Unité',
                    controller: _unitController,
                    hint: 'pièce, boîte, paquet...',
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed:
                            _isLoading ? null : () => Navigator.pop(context),
                        child: const Text('Annuler'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: _isLoading ? null : _handleSave,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade900,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 14),
                          elevation: 0,
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                                ),
                              )
                            : Text(
                                widget.product == null ? 'Créer' : 'Modifier'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
