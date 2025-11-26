// models/supply_plan_model.dart

class SupplyPlanItem {
  final String productId;
  final String productName;
  final int currentStock;
  final int alertThreshold;
  final String? unit;
  final int monthlyAverage; // Consommation moyenne mensuelle
  final int totalRequested; // Total demandé (historique)
  final int requestCount; // Nombre de demandes
  final int recommendedStock; // Stock recommandé
  final int toOrder; // Quantité à commander
  final String priority; // 'critical', 'high', 'medium', 'low'
  final double coverageDays; // Jours de couverture avec le stock actuel

  SupplyPlanItem({
    required this.productId,
    required this.productName,
    required this.currentStock,
    required this.alertThreshold,
    this.unit,
    required this.monthlyAverage,
    required this.totalRequested,
    required this.requestCount,
    required this.recommendedStock,
    required this.toOrder,
    required this.priority,
    required this.coverageDays,
  });

  bool get isCritical => priority == 'critical';
  bool get needsOrdering => toOrder > 0;
}

class SupplyPlanStatistics {
  final int totalProducts;
  final int productsNeedingOrder;
  final int criticalProducts;
  final int totalUnitsToOrder;
  final double averageStockCoverage; // En jours

  SupplyPlanStatistics({
    required this.totalProducts,
    required this.productsNeedingOrder,
    required this.criticalProducts,
    required this.totalUnitsToOrder,
    required this.averageStockCoverage,
  });
}