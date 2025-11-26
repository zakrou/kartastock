// lib/services/product_export_service.dart
import 'package:kartastock/services/request_service.dart';
import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../models/product_model.dart';
import '../models/request_model.dart';

// ✅ Import conditionnel pour le téléchargement
import 'download/download_helper.dart' as download;

// Classe pour le plan d'approvisionnement
class SupplyPlan {
  final String productId;
  final String productName;
  final int totalRequested;
  final double monthlyAverage;
  final int suggestedStock;
  final int currentStock;
  final int deficit;
  final String priority;
  final int requestCount;

  SupplyPlan({
    required this.productId,
    required this.productName,
    required this.totalRequested,
    required this.monthlyAverage,
    required this.suggestedStock,
    required this.currentStock,
    required this.deficit,
    required this.priority,
    required this.requestCount,
  });
}

class ProductExportService {
  // Palette de couleurs professionnelle (style Edge Function)
  static final navyBlue = PdfColor.fromHex('#1e3a8a');
  static final darkGray = PdfColor.fromHex('#262626');
  static final mediumGray = PdfColor.fromHex('#595959');
  static final lightGray = PdfColor.fromHex('#a6a6a6');
  static final veryLightGray = PdfColor.fromHex('#f2f2f2');
  static final criticalRed = PdfColor.fromHex('#dc2626');
  static final warningOrange = PdfColor.fromHex('#ea580c');
  static final successGreen = PdfColor.fromHex('#059669');

  // ==================== CALCUL DU PLAN D'APPROVISIONNEMENT ====================

  static List<SupplyPlan> _calculateSupplyPlan({
    required List<ProductModel> products,
    required List<RequestModel> requests,
  }) {
    final Map<String, Map<String, dynamic>> productData = {};

    // Initialiser avec les produits existants
    for (var product in products) {
      productData[product.id] = {
        'name': product.name,
        'currentStock': product.currentQuantity,
        'totalRequested': 0,
        'requestCount': 0,
        'dates': <DateTime>[],
      };
    }

    // Analyser TOUTES les demandes
    for (var request in requests) {
      for (var item in request.items) {
        if (productData.containsKey(item.productId)) {
          productData[item.productId]!['totalRequested'] += item.quantity;
          productData[item.productId]!['requestCount'] += 1;
          (productData[item.productId]!['dates'] as List<DateTime>)
              .add(request.createdAt);
        }
      }
    }

    // Calculer les plans
    final List<SupplyPlan> plans = [];
    productData.forEach((id, data) {
      final dates = data['dates'] as List<DateTime>;
      double months = 1.0;

      if (dates.isNotEmpty && dates.length > 1) {
        dates.sort();
        final daysDiff = dates.last.difference(dates.first).inDays;
        months = daysDiff / 30.0;
        if (months < 1) months = 1.0;
      }

      final totalRequested = data['totalRequested'] as int;
      final requestCount = data['requestCount'] as int;
      final monthlyAvg = (totalRequested / months).ceil();

      // Stock suggéré = 2 mois de consommation + 20% de marge de sécurité
      final suggested = (monthlyAvg * 2 * 1.2).ceil();
      final current = data['currentStock'] as int;
      final deficit = suggested - current;

      // Déterminer la priorité
      String priority = 'Normale';
      if (deficit > 0 && current < monthlyAvg) {
        priority = 'Urgente';
      } else if (deficit > 0) {
        priority = 'Haute';
      } else if (current < suggested * 0.5) {
        priority = 'Moyenne';
      }

      plans.add(SupplyPlan(
        productId: id,
        productName: data['name'] as String,
        totalRequested: totalRequested,
        monthlyAverage: monthlyAvg.toDouble(),
        suggestedStock: suggested,
        currentStock: current,
        deficit: deficit > 0 ? deficit : 0,
        priority: priority,
        requestCount: requestCount,
      ));
    });

    // Trier par priorité puis par déficit
    plans.sort((a, b) {
      final order = {'Urgente': 0, 'Haute': 1, 'Moyenne': 2, 'Normale': 3};
      final comp = order[a.priority]!.compareTo(order[b.priority]!);
      return comp != 0 ? comp : b.deficit.compareTo(a.deficit);
    });

    return plans;
  }

  // ==================== EXPORT PDF ====================

  static Future<String?> exportToPDF({
    required List<ProductModel> products,
    List<RequestModel>? requests,
  }) async {
    try {
      final pdf = pw.Document();

      // Si les demandes ne sont pas fournies, les récupérer automatiquement
      List<RequestModel> allRequests = requests ?? [];
      if (allRequests.isEmpty) {
        try {
          final requestService = RequestService();
          allRequests = await requestService.getAllRequests();
          debugPrint(
              '✅ ${allRequests.length} demandes récupérées automatiquement');
        } catch (e) {
          debugPrint('⚠️ Impossible de récupérer les demandes: $e');
        }
      }

      // Calculer le plan d'approvisionnement si des demandes existent
      List<SupplyPlan> supplyPlans = [];
      if (allRequests.isNotEmpty) {
        supplyPlans =
            _calculateSupplyPlan(products: products, requests: allRequests);
      }

      // Page 1: Synthèse exécutive
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(50),
          build: (context) => _buildExecutiveSummary(
            products,
            allRequests,
            supplyPlans,
          ),
        ),
      );

      // Page 2: Alertes stocks faibles
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(50),
          build: (context) => _buildLowStockPage(products),
        ),
      );

      // Page 3+: TOUTES LES DEMANDES (avec pagination automatique)
      if (allRequests.isNotEmpty) {
        _addAllRequestsPages(pdf, allRequests);
      }

      // Page suivante: Plan d'approvisionnement mensuel
      if (supplyPlans.isNotEmpty) {
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(50),
            build: (context) => _buildSupplyPlanPage(supplyPlans),
          ),
        );
      }

      // Pages suivantes: Inventaire complet
      _addInventoryPages(pdf, products);

      final bytes = await pdf.save();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final fileName = 'rapport_inventaire_$timestamp.pdf';

      // ✅ Utilisation de l'import conditionnel
      await download.downloadFile(
        bytes,
        fileName,
        mimeType: 'application/pdf',
      );

      return fileName;
    } catch (e) {
      debugPrint('❌ Erreur lors de l\'export PDF: $e');
      return null;
    }
  }

  // ==================== TOUTES LES DEMANDES ====================

  static void _addAllRequestsPages(
      pw.Document pdf, List<RequestModel> requests) {
    // Créer une liste plate de toutes les demandes avec leurs items
    final List<Map<String, dynamic>> allRequestItems = [];

    for (var request in requests) {
      for (var item in request.items) {
        allRequestItems.add({
          'date': DateFormat('dd/MM/yyyy').format(request.createdAt),
          'time': DateFormat('HH:mm').format(request.createdAt),
          'userName': request.userName,
          'department': request.department ?? '-',
          'productName': item.productName,
          'quantity': item.quantity,
          'unit': item.unit ?? 'pièce',
          'status': request.status,
          'note': request.note ?? '',
        });
      }
    }

    // Statistiques
    final pendingCount = requests.where((r) => r.isPending).length;
    final approvedCount = requests.where((r) => r.isApproved).length;
    final rejectedCount = requests.where((r) => r.isRejected).length;
    final totalUnits = allRequestItems.fold<int>(
        0, (sum, item) => sum + (item['quantity'] as int));

    // Pagination: 22 items sur page 1 (avec stats), 26 items sur les autres pages
    const itemsFirstPage = 22;
    const itemsPerPage = 26;

    if (allRequestItems.isEmpty) {
      // Page vide si pas de demandes
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(50),
          build: (context) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'HISTORIQUE DES DEMANDES',
                style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                    color: darkGray),
              ),
              pw.SizedBox(height: 5),
              pw.Container(height: 2, width: 180, color: navyBlue),
              pw.SizedBox(height: 30),
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(15),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#ecfdf5'),
                  border: pw.Border.all(color: successGreen, width: 1),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Text(
                  'Aucune demande enregistrée',
                  style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: successGreen),
                ),
              ),
              pw.Spacer(),
              _buildPageFooter(3),
            ],
          ),
        ),
      );
      return;
    }

    // Calculer le nombre de pages
    int totalPages = 1;
    int remainingItems = allRequestItems.length - itemsFirstPage;
    if (remainingItems > 0) {
      totalPages += (remainingItems / itemsPerPage).ceil();
    }

    int currentIndex = 0;

    for (int pageIndex = 0; pageIndex < totalPages; pageIndex++) {
      final isFirstPage = pageIndex == 0;
      final itemsOnThisPage = isFirstPage ? itemsFirstPage : itemsPerPage;
      final endIndex = (currentIndex + itemsOnThisPage > allRequestItems.length)
          ? allRequestItems.length
          : currentIndex + itemsOnThisPage;
      final pageItems = allRequestItems.sublist(currentIndex, endIndex);
      currentIndex = endIndex;

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Titre
                pw.Text(
                  'HISTORIQUE DES DEMANDES',
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                    color: darkGray,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Container(height: 2, width: 180, color: navyBlue),

                pw.SizedBox(height: 10),

                // Statistiques (seulement sur la première page)
                if (isFirstPage)
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                        vertical: 8, horizontal: 10),
                    margin: const pw.EdgeInsets.only(bottom: 10),
                    decoration: pw.BoxDecoration(
                      color: PdfColor.fromHex('#f8fafc'),
                      border: pw.Border.all(
                          color: PdfColor.fromHex('#e2e8f0'), width: 1),
                      borderRadius: pw.BorderRadius.circular(4),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatBox(
                            'Total', requests.length.toString(), navyBlue),
                        _buildStatBox('En attente', pendingCount.toString(),
                            warningOrange),
                        _buildStatBox('Approuvées', approvedCount.toString(),
                            successGreen),
                        _buildStatBox(
                            'Rejetées', rejectedCount.toString(), criticalRed),
                        _buildStatBox('Articles',
                            allRequestItems.length.toString(), mediumGray),
                        _buildStatBox(
                            'Unités', totalUnits.toString(), navyBlue),
                      ],
                    ),
                  ),

                // En-tête du tableau
                pw.Container(
                  padding:
                      const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 5),
                  decoration: pw.BoxDecoration(
                    color: navyBlue,
                    borderRadius: const pw.BorderRadius.only(
                      topLeft: pw.Radius.circular(4),
                      topRight: pw.Radius.circular(4),
                    ),
                  ),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text('DATE',
                            style: pw.TextStyle(
                                fontSize: 7,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.white)),
                      ),
                      pw.Expanded(
                        flex: 3,
                        child: pw.Text('DEMANDEUR',
                            style: pw.TextStyle(
                                fontSize: 7,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.white)),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text('DÉPARTEMENT',
                            style: pw.TextStyle(
                                fontSize: 7,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.white)),
                      ),
                      pw.Expanded(
                        flex: 4,
                        child: pw.Text('PRODUIT',
                            style: pw.TextStyle(
                                fontSize: 7,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.white)),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text('QUANTITÉ',
                            textAlign: pw.TextAlign.center,
                            style: pw.TextStyle(
                                fontSize: 7,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.white)),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text('STATUT',
                            textAlign: pw.TextAlign.center,
                            style: pw.TextStyle(
                                fontSize: 7,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.white)),
                      ),
                    ],
                  ),
                ),

                // Lignes du tableau
                ...pageItems.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  final isEven = index % 2 == 0;
                  final status = item['status'] as String;

                  PdfColor statusBgColor;
                  PdfColor statusTextColor;
                  String statusText;

                  switch (status) {
                    case 'approved':
                      statusBgColor = PdfColor.fromHex('#dcfce7');
                      statusTextColor = successGreen;
                      statusText = 'Approuvée';
                      break;
                    case 'rejected':
                      statusBgColor = PdfColor.fromHex('#fee2e2');
                      statusTextColor = criticalRed;
                      statusText = 'Rejetée';
                      break;
                    default:
                      statusBgColor = PdfColor.fromHex('#fef3c7');
                      statusTextColor = warningOrange;
                      statusText = 'En attente';
                  }

                  return pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                        vertical: 5, horizontal: 5),
                    decoration: pw.BoxDecoration(
                      color: isEven ? PdfColors.white : veryLightGray,
                      border: pw.Border(
                        bottom: pw.BorderSide(
                            color: PdfColor.fromHex('#e5e5e5'), width: 0.5),
                      ),
                    ),
                    child: pw.Row(
                      children: [
                        pw.Expanded(
                          flex: 2,
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(item['date'] as String,
                                  style: pw.TextStyle(
                                      fontSize: 7, color: darkGray)),
                              pw.Text(item['time'] as String,
                                  style: pw.TextStyle(
                                      fontSize: 6, color: lightGray)),
                            ],
                          ),
                        ),
                        pw.Expanded(
                          flex: 3,
                          child: pw.Text(
                            (item['userName'] as String).length > 15
                                ? '${(item['userName'] as String).substring(0, 12)}...'
                                : item['userName'] as String,
                            style: pw.TextStyle(fontSize: 7, color: darkGray),
                          ),
                        ),
                        pw.Expanded(
                          flex: 2,
                          child: pw.Text(
                            (item['department'] as String).length > 12
                                ? '${(item['department'] as String).substring(0, 9)}...'
                                : item['department'] as String,
                            style: pw.TextStyle(fontSize: 7, color: mediumGray),
                          ),
                        ),
                        pw.Expanded(
                          flex: 4,
                          child: pw.Text(
                            (item['productName'] as String).length > 25
                                ? '${(item['productName'] as String).substring(0, 22)}...'
                                : item['productName'] as String,
                            style: pw.TextStyle(fontSize: 7, color: darkGray),
                          ),
                        ),
                        pw.Expanded(
                          flex: 2,
                          child: pw.Center(
                            child: pw.Text(
                              '${item['quantity']} ${item['unit']}',
                              style: pw.TextStyle(
                                  fontSize: 7,
                                  fontWeight: pw.FontWeight.bold,
                                  color: navyBlue),
                            ),
                          ),
                        ),
                        pw.Expanded(
                          flex: 2,
                          child: pw.Center(
                            child: pw.Container(
                              padding: const pw.EdgeInsets.symmetric(
                                  vertical: 2, horizontal: 4),
                              decoration: pw.BoxDecoration(
                                color: statusBgColor,
                                borderRadius: pw.BorderRadius.circular(8),
                              ),
                              child: pw.Text(
                                statusText,
                                style: pw.TextStyle(
                                    fontSize: 6,
                                    fontWeight: pw.FontWeight.bold,
                                    color: statusTextColor),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                // Remplir l'espace restant avec des lignes vides si nécessaire
                if (pageItems.length < itemsOnThisPage)
                  ...List.generate(itemsOnThisPage - pageItems.length, (index) {
                    final isEven = (pageItems.length + index) % 2 == 0;
                    return pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                          vertical: 5, horizontal: 5),
                      decoration: pw.BoxDecoration(
                        color: isEven ? PdfColors.white : veryLightGray,
                        border: pw.Border(
                          bottom: pw.BorderSide(
                              color: PdfColor.fromHex('#e5e5e5'), width: 0.5),
                        ),
                      ),
                      child: pw.Row(
                        children: [
                          pw.Expanded(flex: 2, child: pw.Text('')),
                          pw.Expanded(flex: 3, child: pw.Text('')),
                          pw.Expanded(flex: 2, child: pw.Text('')),
                          pw.Expanded(flex: 4, child: pw.Text('')),
                          pw.Expanded(flex: 2, child: pw.Text('')),
                          pw.Expanded(flex: 2, child: pw.Text('')),
                        ],
                      ),
                    );
                  }),

                // Bordure bas du tableau
                pw.Container(
                  height: 1,
                  color: navyBlue,
                ),

                pw.SizedBox(height: 8),

                // Indicateur de pagination
                pw.Center(
                  child: pw.Text(
                    totalPages > 1
                        ? 'Page ${pageIndex + 1} sur $totalPages (${allRequestItems.length} articles)'
                        : '${allRequestItems.length} article(s) au total',
                    style: pw.TextStyle(
                        fontSize: 7,
                        color: mediumGray,
                        fontStyle: pw.FontStyle.italic),
                  ),
                ),

                pw.Spacer(),

                // Pied de page
                _buildPageFooter(3 + pageIndex),
              ],
            );
          },
        ),
      );
    }
  }

  static pw.Widget _buildStatBox(String label, String value, PdfColor color) {
    return pw.Column(
      children: [
        pw.Text(
          value,
          style: pw.TextStyle(
              fontSize: 12, fontWeight: pw.FontWeight.bold, color: color),
        ),
        pw.SizedBox(height: 1),
        pw.Text(
          label,
          style: pw.TextStyle(fontSize: 6, color: mediumGray),
        ),
      ],
    );
  }

  // ==================== EXPORT EXCEL ====================

  static Future<String?> exportToExcel({
    required List<ProductModel> products,
    List<RequestModel>? requests,
  }) async {
    try {
      var excel = Excel.createExcel();
      excel.delete('Sheet1');

      _createProductListSheet(excel, products);
      _createLowStockSheet(excel, products);
      _createStatisticsSheet(excel, products, requests);

      if (requests != null && requests.isNotEmpty) {
        _createRequestsSheet(excel, requests);
        final plans =
            _calculateSupplyPlan(products: products, requests: requests);
        _createSupplyPlanSheet(excel, plans);
      }

      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final fileName = 'produits_export_$timestamp.xlsx';

      final fileBytes = excel.encode();
      if (fileBytes == null) {
        throw Exception('Impossible de générer le fichier Excel');
      }

      // ✅ Utilisation de l'import conditionnel
      await download.downloadFile(
        Uint8List.fromList(fileBytes),
        fileName,
        mimeType:
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );

      return fileName;
    } catch (e) {
      debugPrint('❌ Erreur lors de l\'export Excel: $e');
      return null;
    }
  }

  // ==================== PAGE 1: SYNTHÈSE EXÉCUTIVE ====================

  static pw.Widget _buildExecutiveSummary(
    List<ProductModel> products,
    List<RequestModel>? requests,
    List<SupplyPlan> supplyPlans,
  ) {
    final totalProducts = products.length;
    final totalStock =
        products.fold<int>(0, (sum, p) => sum + p.currentQuantity);
    final lowStockCount = products.where((p) => p.isLowStock).length;
    final pendingCount = requests?.where((r) => r.isPending).length ?? 0;

    final today = DateFormat('dd/MM/yyyy').format(DateTime.now());

    // Récupérer les produits en stock faible (max 5)
    final lowStockProducts = products.where((p) => p.isLowStock).toList()
      ..sort((a, b) => a.currentQuantity.compareTo(b.currentQuantity));
    final displayedLowStock = lowStockProducts.take(5).toList();

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // EN-TÊTE PROFESSIONNEL
        pw.Container(
          width: double.infinity,
          height: 100,
          decoration: pw.BoxDecoration(
            color: navyBlue,
            borderRadius: pw.BorderRadius.circular(0),
          ),
          child: pw.Padding(
            padding: const pw.EdgeInsets.all(20),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                // Logo carré
                pw.Container(
                  width: 50,
                  height: 50,
                  decoration: pw.BoxDecoration(
                    color: PdfColors.white,
                    border: pw.Border.all(color: navyBlue, width: 2),
                  ),
                  child: pw.Center(
                    child: pw.Text(
                      'GS',
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                        color: navyBlue,
                      ),
                    ),
                  ),
                ),
                pw.SizedBox(width: 20),
                // Titres
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    children: [
                      pw.Text(
                        'RAPPORT QUOTIDIEN',
                        style: pw.TextStyle(
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.white,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Gestion de Stock & Inventaire',
                        style: const pw.TextStyle(
                          fontSize: 10,
                          color: PdfColor.fromInt(0xFFE0E0E0),
                        ),
                      ),
                    ],
                  ),
                ),
                // Date
                pw.Text(
                  today,
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                ),
              ],
            ),
          ),
        ),

        pw.SizedBox(height: 25),

        // Ligne de séparation
        pw.Container(
          height: 2,
          color: navyBlue,
        ),

        pw.SizedBox(height: 25),

        // SYNTHESE EXECUTIVE
        pw.Text(
          'SYNTHÈSE EXÉCUTIVE',
          style: pw.TextStyle(
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
            color: darkGray,
          ),
        ),
        pw.SizedBox(height: 5),
        pw.Container(
          height: 2,
          width: 140,
          color: navyBlue,
        ),

        pw.SizedBox(height: 20),

        // KPIs Grid
        pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColor.fromHex('#d9d9d9'), width: 1),
          ),
          child: pw.Column(
            children: [
              // En-tête gris
              pw.Container(
                height: 20,
                color: veryLightGray,
                child: pw.Row(
                  children: [
                    _buildKpiHeader('TOTAL PRODUITS'),
                    _buildKpiHeader('STOCK TOTAL'),
                    _buildKpiHeader('STOCKS FAIBLES'),
                    _buildKpiHeader('DEMANDES'),
                  ],
                ),
              ),
              // Valeurs
              pw.Container(
                height: 50,
                child: pw.Row(
                  children: [
                    _buildKpiValue(totalProducts.toString()),
                    _buildKpiValue(totalStock.toString()),
                    _buildKpiValue(lowStockCount.toString()),
                    _buildKpiValue(pendingCount.toString()),
                  ],
                ),
              ),
            ],
          ),
        ),

        pw.SizedBox(height: 30),

        // Résumé du plan d'approvisionnement
        if (supplyPlans.isNotEmpty) ...[
          pw.Text(
            'RÉSUMÉ DU PLAN D\'APPROVISIONNEMENT',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: darkGray,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Container(
            height: 2,
            width: 240,
            color: warningOrange,
          ),
          pw.SizedBox(height: 15),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#fef3c7'),
              border:
                  pw.Border.all(color: PdfColor.fromHex('#fbbf24'), width: 1),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
              children: [
                _buildSupplySummaryItem(
                  'Urgents',
                  supplyPlans
                      .where((p) => p.priority == 'Urgente')
                      .length
                      .toString(),
                  criticalRed,
                ),
                _buildSupplySummaryItem(
                  'Haute priorité',
                  supplyPlans
                      .where((p) => p.priority == 'Haute')
                      .length
                      .toString(),
                  warningOrange,
                ),
                _buildSupplySummaryItem(
                  'À commander',
                  supplyPlans
                      .fold<int>(0, (sum, p) => sum + p.deficit)
                      .toString(),
                  navyBlue,
                ),
                _buildSupplySummaryItem(
                  'Analysés',
                  supplyPlans.length.toString(),
                  mediumGray,
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 30),
        ],

        // ALERTES - STOCKS FAIBLES
        pw.Text(
          'ALERTES - STOCKS FAIBLES',
          style: pw.TextStyle(
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
            color: darkGray,
          ),
        ),
        pw.SizedBox(height: 5),
        pw.Container(
          height: 2,
          width: 170,
          color: warningOrange,
        ),

        pw.SizedBox(height: 15),

        if (displayedLowStock.isEmpty)
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#ecfdf5'),
              border: pw.Border.all(color: successGreen, width: 1),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Text(
              'STATUS : Tous les produits sont au-dessus du seuil d\'alerte',
              style: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: successGreen,
              ),
            ),
          )
        else
          pw.Container(
            decoration: pw.BoxDecoration(
              border:
                  pw.Border.all(color: PdfColor.fromHex('#e5e5e5'), width: 1),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Column(
              children: [
                // En-tête du tableau
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                      vertical: 8, horizontal: 10),
                  decoration: pw.BoxDecoration(
                    color: veryLightGray,
                    borderRadius: const pw.BorderRadius.only(
                      topLeft: pw.Radius.circular(4),
                      topRight: pw.Radius.circular(4),
                    ),
                  ),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        flex: 4,
                        child: pw.Text(
                          'PRODUIT',
                          style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.bold,
                              color: darkGray),
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                          'STOCK ACTUEL',
                          style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.bold,
                              color: darkGray),
                        ),
                      ),
                      pw.Expanded(
                        flex: 1,
                        child: pw.Text(
                          'SEUIL',
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.bold,
                              color: darkGray),
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                          'NIVEAU',
                          textAlign: pw.TextAlign.right,
                          style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.bold,
                              color: darkGray),
                        ),
                      ),
                    ],
                  ),
                ),

                // Lignes de produits
                ...displayedLowStock.map((product) {
                  final percentage =
                      (product.currentQuantity / product.alertThreshold * 100)
                          .round();
                  final barColor = percentage == 0
                      ? criticalRed
                      : percentage < 50
                          ? warningOrange
                          : successGreen;

                  return pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                        vertical: 8, horizontal: 10),
                    decoration: pw.BoxDecoration(
                      border: pw.Border(
                        bottom: pw.BorderSide(
                            color: PdfColor.fromHex('#e5e5e5'), width: 0.5),
                      ),
                    ),
                    child: pw.Row(
                      children: [
                        pw.Expanded(
                          flex: 4,
                          child: pw.Text(
                            product.name.length > 25
                                ? '${product.name.substring(0, 22)}...'
                                : product.name,
                            style: pw.TextStyle(fontSize: 9, color: darkGray),
                          ),
                        ),
                        pw.Expanded(
                          flex: 2,
                          child: pw.Text(
                            '${product.currentQuantity} ${product.unit ?? 'pièce'}',
                            style: pw.TextStyle(
                                fontSize: 9,
                                fontWeight: pw.FontWeight.bold,
                                color: darkGray),
                          ),
                        ),
                        pw.Expanded(
                          flex: 1,
                          child: pw.Text(
                            product.alertThreshold.toString(),
                            textAlign: pw.TextAlign.center,
                            style: pw.TextStyle(fontSize: 9, color: mediumGray),
                          ),
                        ),
                        pw.Expanded(
                          flex: 2,
                          child: pw.Row(
                            mainAxisAlignment: pw.MainAxisAlignment.end,
                            children: [
                              pw.Container(
                                width: 35,
                                height: 6,
                                decoration: pw.BoxDecoration(
                                  color: PdfColor.fromHex('#e5e5e5'),
                                ),
                                child: pw.Stack(
                                  children: [
                                    pw.Container(
                                      width: 35 *
                                          (percentage / 100).clamp(0.0, 1.0),
                                      height: 6,
                                      color: barColor,
                                    ),
                                  ],
                                ),
                              ),
                              pw.SizedBox(width: 5),
                              pw.Text(
                                '$percentage%',
                                style: pw.TextStyle(
                                  fontSize: 8,
                                  fontWeight: pw.FontWeight.bold,
                                  color: barColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),

        if (lowStockProducts.length > 5)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 8),
            child: pw.Text(
              '... et ${lowStockProducts.length - 5} autre(s) produit(s) en alerte (voir page 2)',
              style: pw.TextStyle(
                fontSize: 8,
                color: mediumGray,
                fontStyle: pw.FontStyle.italic,
              ),
            ),
          ),

        pw.Spacer(),

        // PIED DE PAGE
        _buildPageFooter(1),
      ],
    );
  }

  // ==================== PAGE 2: ALERTES STOCKS FAIBLES ====================

  static pw.Widget _buildLowStockPage(List<ProductModel> products) {
    final lowStockProducts = products.where((p) => p.isLowStock).toList()
      ..sort((a, b) => a.currentQuantity.compareTo(b.currentQuantity));

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'ALERTES - STOCKS FAIBLES',
          style: pw.TextStyle(
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
            color: darkGray,
          ),
        ),
        pw.SizedBox(height: 5),
        pw.Container(
          height: 2,
          width: 170,
          color: warningOrange,
        ),

        pw.SizedBox(height: 25),

        if (lowStockProducts.isEmpty)
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(15),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#ecfdf5'),
              border: pw.Border.all(color: successGreen, width: 1),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Text(
              'STATUS : Tous les produits sont au-dessus du seuil d\'alerte',
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: successGreen,
              ),
            ),
          )
        else
          pw.Expanded(
            child: pw.Column(
              children: [
                // En-tête du tableau
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                      vertical: 10, horizontal: 8),
                  decoration: pw.BoxDecoration(
                    color: veryLightGray,
                  ),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        flex: 4,
                        child: pw.Text(
                          'PRODUIT',
                          style: pw.TextStyle(
                              fontSize: 9,
                              fontWeight: pw.FontWeight.bold,
                              color: darkGray),
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                          'STOCK ACTUEL',
                          style: pw.TextStyle(
                              fontSize: 9,
                              fontWeight: pw.FontWeight.bold,
                              color: darkGray),
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                          'SEUIL',
                          style: pw.TextStyle(
                              fontSize: 9,
                              fontWeight: pw.FontWeight.bold,
                              color: darkGray),
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                          'NIVEAU',
                          textAlign: pw.TextAlign.right,
                          style: pw.TextStyle(
                              fontSize: 9,
                              fontWeight: pw.FontWeight.bold,
                              color: darkGray),
                        ),
                      ),
                    ],
                  ),
                ),

                // Lignes de produits
                ...lowStockProducts.take(15).map((product) {
                  final percentage =
                      (product.currentQuantity / product.alertThreshold * 100)
                          .round();
                  final barColor = percentage == 0
                      ? criticalRed
                      : percentage < 50
                          ? warningOrange
                          : successGreen;

                  return pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                        vertical: 12, horizontal: 8),
                    decoration: pw.BoxDecoration(
                      border: pw.Border(
                        bottom: pw.BorderSide(
                            color: PdfColor.fromHex('#e5e5e5'), width: 0.5),
                      ),
                    ),
                    child: pw.Row(
                      children: [
                        pw.Expanded(
                          flex: 4,
                          child: pw.Text(
                            product.name.length > 30
                                ? '${product.name.substring(0, 27)}...'
                                : product.name,
                            style: pw.TextStyle(fontSize: 10, color: darkGray),
                          ),
                        ),
                        pw.Expanded(
                          flex: 2,
                          child: pw.Text(
                            '${product.currentQuantity} ${product.unit ?? ''}',
                            style: pw.TextStyle(
                                fontSize: 10,
                                fontWeight: pw.FontWeight.bold,
                                color: darkGray),
                          ),
                        ),
                        pw.Expanded(
                          flex: 2,
                          child: pw.Text(
                            product.alertThreshold.toString(),
                            style:
                                pw.TextStyle(fontSize: 10, color: mediumGray),
                          ),
                        ),
                        pw.Expanded(
                          flex: 2,
                          child: pw.Row(
                            mainAxisAlignment: pw.MainAxisAlignment.end,
                            children: [
                              pw.Container(
                                width: 40,
                                height: 8,
                                decoration: pw.BoxDecoration(
                                  color: PdfColor.fromHex('#e5e5e5'),
                                ),
                                child: pw.Stack(
                                  children: [
                                    pw.Container(
                                      width: 40 *
                                          (percentage / 100).clamp(0.0, 1.0),
                                      height: 8,
                                      color: barColor,
                                    ),
                                  ],
                                ),
                              ),
                              pw.SizedBox(width: 5),
                              pw.Text(
                                '$percentage%',
                                style: pw.TextStyle(
                                  fontSize: 9,
                                  fontWeight: pw.FontWeight.bold,
                                  color: barColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),

        pw.Spacer(),

        // Pied de page
        _buildPageFooter(2),
      ],
    );
  }

  // ==================== PAGE 3: DEMANDES EN ATTENTE ====================

  // ==================== PAGE 4: PLAN D'APPROVISIONNEMENT ====================

  static pw.Widget _buildSupplyPlanPage(List<SupplyPlan> plans) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'PLAN D\'APPROVISIONNEMENT MENSUEL',
          style: pw.TextStyle(
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
            color: darkGray,
          ),
        ),
        pw.SizedBox(height: 5),
        pw.Container(
          height: 2,
          width: 235,
          color: PdfColor.fromHex('#2980b9'),
        ),

        pw.SizedBox(height: 15),

        // Note explicative
        pw.Container(
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            color: PdfColor.fromHex('#dbeafe'),
            border: pw.Border.all(color: PdfColor.fromHex('#3b82f6'), width: 1),
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Text(
            'Basé sur l\'analyse de toutes les demandes historiques. Stock suggéré = 2 mois de consommation moyenne + 20% de marge de sécurité.',
            style: pw.TextStyle(fontSize: 8, color: darkGray),
          ),
        ),

        pw.SizedBox(height: 20),

        // Tableau
        pw.Expanded(
          child: pw.Column(
            children: [
              // En-tête
              pw.Container(
                padding:
                    const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                decoration: pw.BoxDecoration(
                  color: veryLightGray,
                ),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      flex: 3,
                      child: pw.Text(
                        'PRODUIT',
                        style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                            color: darkGray),
                      ),
                    ),
                    pw.Expanded(
                      flex: 1,
                      child: pw.Text(
                        'MOY/MOIS',
                        textAlign: pw.TextAlign.right,
                        style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                            color: darkGray),
                      ),
                    ),
                    pw.Expanded(
                      flex: 1,
                      child: pw.Text(
                        'ACTUEL',
                        textAlign: pw.TextAlign.right,
                        style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                            color: darkGray),
                      ),
                    ),
                    pw.Expanded(
                      flex: 1,
                      child: pw.Text(
                        'SUGGÉRÉ',
                        textAlign: pw.TextAlign.right,
                        style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                            color: darkGray),
                      ),
                    ),
                    pw.Expanded(
                      flex: 1,
                      child: pw.Text(
                        'DÉFICIT',
                        textAlign: pw.TextAlign.right,
                        style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                            color: darkGray),
                      ),
                    ),
                    pw.Expanded(
                      flex: 1,
                      child: pw.Text(
                        'PRIORITÉ',
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                            color: darkGray),
                      ),
                    ),
                  ],
                ),
              ),

              // Lignes de données
              ...plans.take(20).map((plan) {
                PdfColor priorityColor;
                switch (plan.priority) {
                  case 'Urgente':
                    priorityColor = criticalRed;
                    break;
                  case 'Haute':
                    priorityColor = warningOrange;
                    break;
                  case 'Moyenne':
                    priorityColor = PdfColor.fromHex('#f1c40f');
                    break;
                  default:
                    priorityColor = successGreen;
                }

                return pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                      vertical: 10, horizontal: 8),
                  decoration: pw.BoxDecoration(
                    border: pw.Border(
                      bottom: pw.BorderSide(
                          color: PdfColor.fromHex('#e5e5e5'), width: 0.5),
                    ),
                  ),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        flex: 3,
                        child: pw.Text(
                          plan.productName.length > 30
                              ? '${plan.productName.substring(0, 27)}...'
                              : plan.productName,
                          style: pw.TextStyle(fontSize: 9, color: darkGray),
                        ),
                      ),
                      pw.Expanded(
                        flex: 1,
                        child: pw.Text(
                          plan.monthlyAverage.toInt().toString(),
                          textAlign: pw.TextAlign.right,
                          style: pw.TextStyle(fontSize: 9, color: darkGray),
                        ),
                      ),
                      pw.Expanded(
                        flex: 1,
                        child: pw.Text(
                          plan.currentStock.toString(),
                          textAlign: pw.TextAlign.right,
                          style: pw.TextStyle(
                              fontSize: 9,
                              fontWeight: pw.FontWeight.bold,
                              color: darkGray),
                        ),
                      ),
                      pw.Expanded(
                        flex: 1,
                        child: pw.Text(
                          plan.suggestedStock.toString(),
                          textAlign: pw.TextAlign.right,
                          style: pw.TextStyle(fontSize: 9, color: mediumGray),
                        ),
                      ),
                      pw.Expanded(
                        flex: 1,
                        child: pw.Text(
                          plan.deficit.toString(),
                          textAlign: pw.TextAlign.right,
                          style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                            color:
                                plan.deficit > 0 ? criticalRed : successGreen,
                          ),
                        ),
                      ),
                      pw.Expanded(
                        flex: 1,
                        child: pw.Center(
                          child: pw.Container(
                            padding: const pw.EdgeInsets.symmetric(
                                vertical: 3, horizontal: 6),
                            decoration: pw.BoxDecoration(
                              color: _lightenColor(priorityColor, 0.9),
                              borderRadius: pw.BorderRadius.circular(4),
                            ),
                            child: pw.Text(
                              plan.priority,
                              style: pw.TextStyle(
                                fontSize: 8,
                                fontWeight: pw.FontWeight.bold,
                                color: priorityColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),

        pw.SizedBox(height: 10),

        // Statistiques récapitulatives
        pw.Container(
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: PdfColor.fromHex('#f9fafb'),
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
            children: [
              _buildSupplyStatItem(
                'Total à commander',
                plans.fold<int>(0, (sum, p) => sum + p.deficit).toString(),
              ),
              _buildSupplyStatItem(
                'Produits urgents',
                plans.where((p) => p.priority == 'Urgente').length.toString(),
              ),
              _buildSupplyStatItem(
                'Demandes analysées',
                plans.fold<int>(0, (sum, p) => sum + p.requestCount).toString(),
              ),
            ],
          ),
        ),

        pw.Spacer(),

        // Pied de page
        _buildPageFooter(4),
      ],
    );
  }

  // ==================== PAGES 5+: INVENTAIRE COMPLET ====================

  static void _addInventoryPages(pw.Document pdf, List<ProductModel> products) {
    const itemsPerPage = 25;
    final totalPages = (products.length / itemsPerPage).ceil();

    for (int pageIndex = 0; pageIndex < totalPages; pageIndex++) {
      final start = pageIndex * itemsPerPage;
      final end = (start + itemsPerPage > products.length)
          ? products.length
          : start + itemsPerPage;
      final pageProducts = products.sublist(start, end);

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(50),
          build: (context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'INVENTAIRE COMPLET',
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                    color: darkGray,
                  ),
                ),
                pw.SizedBox(height: 5),
                pw.Container(
                  height: 2,
                  width: 130,
                  color: navyBlue,
                ),

                pw.SizedBox(height: 20),

                // Tableau
                pw.Expanded(
                  child: pw.Column(
                    children: [
                      // En-tête
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                            vertical: 10, horizontal: 8),
                        decoration: pw.BoxDecoration(
                          color: veryLightGray,
                        ),
                        child: pw.Row(
                          children: [
                            pw.Expanded(
                              flex: 5,
                              child: pw.Text(
                                'PRODUIT',
                                style: pw.TextStyle(
                                    fontSize: 9,
                                    fontWeight: pw.FontWeight.bold,
                                    color: darkGray),
                              ),
                            ),
                            pw.Expanded(
                              flex: 2,
                              child: pw.Text(
                                'QUANTITÉ EN STOCK',
                                textAlign: pw.TextAlign.right,
                                style: pw.TextStyle(
                                    fontSize: 9,
                                    fontWeight: pw.FontWeight.bold,
                                    color: darkGray),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Lignes
                      ...pageProducts.map((product) {
                        return pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                              vertical: 10, horizontal: 8),
                          decoration: pw.BoxDecoration(
                            color: pageProducts.indexOf(product) % 2 == 0
                                ? PdfColors.white
                                : veryLightGray,
                            border: pw.Border(
                              bottom: pw.BorderSide(
                                  color: PdfColor.fromHex('#e5e5e5'),
                                  width: 0.5),
                            ),
                          ),
                          child: pw.Row(
                            children: [
                              pw.Expanded(
                                flex: 5,
                                child: pw.Text(
                                  product.name.length > 50
                                      ? '${product.name.substring(0, 47)}...'
                                      : product.name,
                                  style: pw.TextStyle(
                                      fontSize: 9, color: darkGray),
                                ),
                              ),
                              pw.Expanded(
                                flex: 2,
                                child: pw.Text(
                                  '${product.currentQuantity} ${product.unit ?? ''}',
                                  textAlign: pw.TextAlign.right,
                                  style: pw.TextStyle(
                                      fontSize: 10,
                                      fontWeight: pw.FontWeight.bold,
                                      color: navyBlue),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                pw.SizedBox(height: 10),

                // Pied de page
                _buildPageFooter(5 + pageIndex),
              ],
            );
          },
        ),
      );
    }
  }

  // ==================== MÉTHODES AUXILIAIRES ====================

  static pw.Widget _buildKpiHeader(String title) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 5),
        decoration: pw.BoxDecoration(
          border: pw.Border(
            right: pw.BorderSide(color: PdfColor.fromHex('#d9d9d9'), width: 1),
          ),
        ),
        child: pw.Center(
          child: pw.Text(
            title,
            style: pw.TextStyle(
                fontSize: 8, fontWeight: pw.FontWeight.bold, color: mediumGray),
          ),
        ),
      ),
    );
  }

  static pw.Widget _buildKpiValue(String value) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 10),
        decoration: pw.BoxDecoration(
          border: pw.Border(
            right: pw.BorderSide(color: PdfColor.fromHex('#d9d9d9'), width: 1),
          ),
        ),
        child: pw.Center(
          child: pw.Text(
            value,
            style: pw.TextStyle(
                fontSize: 24, fontWeight: pw.FontWeight.bold, color: navyBlue),
          ),
        ),
      ),
    );
  }

  static pw.Widget _buildSupplySummaryItem(
    String label,
    String value,
    PdfColor color,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(fontSize: 8, color: mediumGray),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          value,
          style: pw.TextStyle(
              fontSize: 16, fontWeight: pw.FontWeight.bold, color: color),
        ),
      ],
    );
  }

  static pw.Widget _buildSupplyStatItem(String label, String value) {
    return pw.Column(
      children: [
        pw.Text(
          value,
          style: pw.TextStyle(
              fontSize: 14, fontWeight: pw.FontWeight.bold, color: navyBlue),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          label,
          style: pw.TextStyle(fontSize: 7, color: mediumGray),
        ),
      ],
    );
  }

  static pw.Widget _buildPageFooter(int pageNumber) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 15),
      decoration: pw.BoxDecoration(
        border: pw.Border(
          top: pw.BorderSide(color: PdfColor.fromHex('#e5e7eb'), width: 0.5),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Gestion de Stock',
            style: pw.TextStyle(fontSize: 7, color: lightGray),
          ),
          pw.Text(
            'Page $pageNumber',
            style: pw.TextStyle(
                fontSize: 8, fontWeight: pw.FontWeight.bold, color: lightGray),
          ),
          pw.Text(
            'Document confidentiel',
            style: pw.TextStyle(fontSize: 7, color: lightGray),
          ),
        ],
      ),
    );
  }

  static PdfColor _lightenColor(PdfColor color, double amount) {
    return PdfColor(
      color.red + (1 - color.red) * amount,
      color.green + (1 - color.green) * amount,
      color.blue + (1 - color.blue) * amount,
    );
  }

  // ==================== FEUILLES EXCEL ====================

  static void _createProductListSheet(
      Excel excel, List<ProductModel> products) {
    final sheet = excel['Liste des Produits'];

    final headerStyle = CellStyle(
      bold: true,
      backgroundColorHex: ExcelColor.fromHexString('#2C3E50'),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
    );

    final headers = [
      'Nom du Produit',
      'Description',
      'Quantité Actuelle',
      'Seuil d\'Alerte',
      'Unité',
      'Statut',
      'Date de Création',
      'Dernière Mise à Jour',
    ];

    for (int i = 0; i < headers.length; i++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
        ..value = TextCellValue(headers[i])
        ..cellStyle = headerStyle;
    }

    for (int i = 0; i < products.length; i++) {
      final product = products[i];
      final row = i + 1;

      String status;
      String statusColor;
      if (product.isOutOfStock) {
        status = 'Rupture de stock';
        statusColor = '#E74C3C';
      } else if (product.isLowStock) {
        status = 'Stock bas';
        statusColor = '#F39C12';
      } else {
        status = 'Stock normal';
        statusColor = '#27AE60';
      }

      final statusStyle = CellStyle(
        backgroundColorHex: ExcelColor.fromHexString(statusColor),
        fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
        horizontalAlign: HorizontalAlign.Center,
      );

      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
          .value = TextCellValue(product.name);
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row))
          .value = TextCellValue(product.description ?? 'N/A');
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: row))
          .value = IntCellValue(product.currentQuantity);
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: row))
          .value = IntCellValue(product.alertThreshold);
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: row))
          .value = TextCellValue(product.unit ?? 'pièce');
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: row))
        ..value = TextCellValue(status)
        ..cellStyle = statusStyle;
      sheet
              .cell(CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: row))
              .value =
          TextCellValue(
              DateFormat('dd/MM/yyyy HH:mm').format(product.createdAt));
      sheet
              .cell(CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: row))
              .value =
          TextCellValue(
              DateFormat('dd/MM/yyyy HH:mm').format(product.updatedAt));
    }

    sheet.setColumnWidth(0, 25);
    sheet.setColumnWidth(1, 35);
    sheet.setColumnWidth(2, 18);
    sheet.setColumnWidth(3, 18);
    sheet.setColumnWidth(4, 12);
    sheet.setColumnWidth(5, 18);
    sheet.setColumnWidth(6, 20);
    sheet.setColumnWidth(7, 20);
  }

  static void _createLowStockSheet(Excel excel, List<ProductModel> products) {
    final sheet = excel['Stocks Bas'];

    final headerStyle = CellStyle(
      bold: true,
      backgroundColorHex: ExcelColor.fromHexString('#E74C3C'),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
      horizontalAlign: HorizontalAlign.Center,
    );

    final lowStockProducts = products.where((p) => p.isLowStock).toList()
      ..sort((a, b) => a.currentQuantity.compareTo(b.currentQuantity));

    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0))
      ..value = TextCellValue('PRODUITS EN STOCK BAS OU RUPTURE')
      ..cellStyle = CellStyle(
        bold: true,
        fontSize: 14,
        horizontalAlign: HorizontalAlign.Center,
      );
    sheet.merge(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0),
      CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: 0),
    );

    final headers = [
      'Nom',
      'Quantité Actuelle',
      'Seuil d\'Alerte',
      'Unité',
      'Urgence'
    ];
    for (int i = 0; i < headers.length; i++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 2))
        ..value = TextCellValue(headers[i])
        ..cellStyle = headerStyle;
    }

    for (int i = 0; i < lowStockProducts.length; i++) {
      final product = lowStockProducts[i];
      final row = i + 3;

      String urgency;
      String urgencyColor;
      if (product.isOutOfStock) {
        urgency = 'Critique';
        urgencyColor = '#E74C3C';
      } else if (product.currentQuantity < product.alertThreshold / 2) {
        urgency = 'Haute';
        urgencyColor = '#F39C12';
      } else {
        urgency = 'Moyenne';
        urgencyColor = '#F1C40F';
      }

      final urgencyStyle = CellStyle(
        backgroundColorHex: ExcelColor.fromHexString(urgencyColor),
        fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
        horizontalAlign: HorizontalAlign.Center,
        bold: true,
      );

      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
          .value = TextCellValue(product.name);
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row))
          .value = IntCellValue(product.currentQuantity);
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: row))
          .value = IntCellValue(product.alertThreshold);
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: row))
          .value = TextCellValue(product.unit ?? 'pièce');
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: row))
        ..value = TextCellValue(urgency)
        ..cellStyle = urgencyStyle;
    }

    sheet.setColumnWidth(0, 30);
    sheet.setColumnWidth(1, 18);
    sheet.setColumnWidth(2, 18);
    sheet.setColumnWidth(3, 12);
    sheet.setColumnWidth(4, 15);
  }

  static void _createStatisticsSheet(
    Excel excel,
    List<ProductModel> products,
    List<RequestModel>? requests,
  ) {
    final sheet = excel['Statistiques'];

    final headerStyle = CellStyle(
      bold: true,
      backgroundColorHex: ExcelColor.fromHexString('#3498DB'),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
      horizontalAlign: HorizontalAlign.Center,
    );

    int row = 0;

    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = TextCellValue('STATISTIQUES DE L\'INVENTAIRE')
      ..cellStyle = CellStyle(
        bold: true,
        fontSize: 16,
        horizontalAlign: HorizontalAlign.Center,
      );
    sheet.merge(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row),
      CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: row),
    );
    row += 2;

    final totalProducts = products.length;
    final totalQuantity =
        products.fold<int>(0, (sum, p) => sum + p.currentQuantity);
    final lowStockCount = products.where((p) => p.isLowStock).length;
    final outOfStockCount = products.where((p) => p.isOutOfStock).length;
    final normalStockCount = totalProducts - lowStockCount;

    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = TextCellValue('INDICATEURS PRODUITS')
      ..cellStyle = headerStyle;
    sheet.merge(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row),
      CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: row),
    );
    row++;

    final stats = [
      ['Nombre total de produits', totalProducts.toString()],
      ['Quantité totale en stock', totalQuantity.toString()],
      ['Produits en stock normal', normalStockCount.toString()],
      ['Produits en stock bas', lowStockCount.toString()],
      ['Produits en rupture', outOfStockCount.toString()],
      [
        'Taux de stock bas',
        totalProducts > 0
            ? '${((lowStockCount / totalProducts) * 100).toStringAsFixed(1)}%'
            : '0%',
      ],
    ];

    for (var stat in stats) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
        ..value = TextCellValue(stat[0])
        ..cellStyle = CellStyle(bold: true);
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row))
          .value = TextCellValue(stat[1]);
      row++;
    }

    if (requests != null && requests.isNotEmpty) {
      row += 2;
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
        ..value = TextCellValue('STATISTIQUES DES DEMANDES')
        ..cellStyle = headerStyle;
      sheet.merge(
        CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row),
        CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: row),
      );
      row++;

      final totalRequests = requests.length;
      final pendingRequests = requests.where((r) => r.isPending).length;
      final approvedRequests = requests.where((r) => r.isApproved).length;
      final rejectedRequests = requests.where((r) => r.isRejected).length;

      final requestStats = [
        ['Total demandes', totalRequests.toString()],
        ['En attente', pendingRequests.toString()],
        ['Approuvées', approvedRequests.toString()],
        ['Rejetées', rejectedRequests.toString()],
        [
          'Taux d\'approbation',
          totalRequests > 0
              ? '${((approvedRequests / totalRequests) * 100).toStringAsFixed(1)}%'
              : '0%',
        ],
      ];

      for (var stat in requestStats) {
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
          ..value = TextCellValue(stat[0])
          ..cellStyle = CellStyle(bold: true);
        sheet
            .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row))
            .value = TextCellValue(stat[1]);
        row++;
      }
    }

    sheet.setColumnWidth(0, 30);
    sheet.setColumnWidth(1, 20);
  }

  static void _createRequestsSheet(Excel excel, List<RequestModel> requests) {
    final sheet = excel['Demandes'];
    final headerStyle = CellStyle(
      bold: true,
      backgroundColorHex: ExcelColor.fromHexString('#9B59B6'),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
      horizontalAlign: HorizontalAlign.Center,
    );

    final headers = ['Date', 'Demandeur', 'Département', 'Articles', 'Statut'];
    for (int i = 0; i < headers.length; i++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
        ..value = TextCellValue(headers[i])
        ..cellStyle = headerStyle;
    }

    for (int i = 0; i < requests.length; i++) {
      final req = requests[i];
      final row = i + 1;

      final statusColor = req.isApproved
          ? '#27AE60'
          : req.isRejected
              ? '#E74C3C'
              : '#F39C12';
      final statusStyle = CellStyle(
        backgroundColorHex: ExcelColor.fromHexString(statusColor),
        fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
        horizontalAlign: HorizontalAlign.Center,
      );

      sheet
              .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
              .value =
          TextCellValue(DateFormat('dd/MM/yyyy').format(req.createdAt));
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row))
          .value = TextCellValue(req.userName);
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: row))
          .value = TextCellValue(req.department ?? 'N/A');
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: row))
          .value = TextCellValue('${req.totalItems} articles');
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: row))
        ..value = TextCellValue(req.status.toUpperCase())
        ..cellStyle = statusStyle;
    }

    sheet.setColumnWidth(0, 15);
    sheet.setColumnWidth(1, 25);
    sheet.setColumnWidth(2, 20);
    sheet.setColumnWidth(3, 15);
    sheet.setColumnWidth(4, 15);
  }

  static void _createSupplyPlanSheet(Excel excel, List<SupplyPlan> plans) {
    final sheet = excel['Plan Approvisionnement'];
    final headerStyle = CellStyle(
      bold: true,
      backgroundColorHex: ExcelColor.fromHexString('#2980B9'),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
      horizontalAlign: HorizontalAlign.Center,
    );

    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0))
      ..value = TextCellValue('PLAN D\'APPROVISIONNEMENT MENSUEL')
      ..cellStyle = CellStyle(
        bold: true,
        fontSize: 14,
        horizontalAlign: HorizontalAlign.Center,
      );
    sheet.merge(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0),
      CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: 0),
    );

    final headers = [
      'Produit',
      'Moy/Mois',
      'Stock Actuel',
      'Stock Suggéré',
      'À Commander',
      'Priorité'
    ];
    for (int i = 0; i < headers.length; i++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 2))
        ..value = TextCellValue(headers[i])
        ..cellStyle = headerStyle;
    }

    for (int i = 0; i < plans.length; i++) {
      final plan = plans[i];
      final row = i + 3;

      final priorityColor = plan.priority == 'Urgente'
          ? '#E74C3C'
          : plan.priority == 'Haute'
              ? '#F39C12'
              : plan.priority == 'Moyenne'
                  ? '#F1C40F'
                  : '#27AE60';

      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
          .value = TextCellValue(plan.productName);
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row))
          .value = IntCellValue(plan.monthlyAverage.toInt());
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: row))
          .value = IntCellValue(plan.currentStock);
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: row))
          .value = IntCellValue(plan.suggestedStock);
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: row))
          .value = IntCellValue(plan.deficit);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: row))
        ..value = TextCellValue(plan.priority)
        ..cellStyle = CellStyle(
          backgroundColorHex: ExcelColor.fromHexString(priorityColor),
          fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
          horizontalAlign: HorizontalAlign.Center,
          bold: true,
        );
    }

    sheet.setColumnWidth(0, 30);
    sheet.setColumnWidth(1, 15);
    sheet.setColumnWidth(2, 15);
    sheet.setColumnWidth(3, 15);
    sheet.setColumnWidth(4, 15);
    sheet.setColumnWidth(5, 15);
  }
}
