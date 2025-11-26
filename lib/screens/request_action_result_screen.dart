// screens/request_action_result_screen.dart
import 'package:flutter/material.dart';

class RequestActionResultScreen extends StatelessWidget {
  final String type;
  final String status;
  final String requestId;
  final String? userName;
  final String? department;
  final int? itemCount;

  const RequestActionResultScreen({
    super.key,
    required this.type,
    required this.status,
    required this.requestId,
    this.userName,
    this.department,
    this.itemCount,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF667eea), Color(0xFF764ba2)],
          ),
        ),
        child: Center(
          child: Card(
            margin: const EdgeInsets.all(20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            elevation: 20,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 500),
              padding: const EdgeInsets.all(50),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icône
                  Text(
                    _getIcon(),
                    style: const TextStyle(fontSize: 80),
                  ),
                  const SizedBox(height: 20),

                  // Titre
                  Text(
                    _getTitle(),
                    style: TextStyle(
                      color: _getColor(),
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 15),

                  // Message
                  Text(
                    _getMessage(),
                    style: const TextStyle(
                      color: Color(0xFF4b5563),
                      fontSize: 16,
                      height: 1.6,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30),

                  // Informations
                  if (type == 'success' || type == 'already-processed') ...[
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFf3f4f6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          if (userName != null)
                            _buildInfoRow('Demandeur', userName!),
                          if (department != null)
                            _buildInfoRow('Département', department!),
                          if (itemCount != null)
                            _buildInfoRow(
                              'Articles',
                              '$itemCount produit${itemCount! > 1 ? 's' : ''}',
                            ),
                          _buildInfoRow(
                            'Statut',
                            _getStatusText(),
                            valueColor: _getColor(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),
                  ],

                  // Note pour approbation
                  if (type == 'success' && status == 'approved') ...[
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFd1fae5),
                        borderRadius: BorderRadius.circular(8),
                        border: Border(
                          left: BorderSide(
                            color: _getColor(),
                            width: 4,
                          ),
                        ),
                      ),
                      padding: const EdgeInsets.all(15),
                      child: const Row(
                        children: [
                          Text('ℹ️', style: TextStyle(fontSize: 20)),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Le stock a été automatiquement mis à jour. '
                              'Les quantités demandées ont été déduites des produits concernés.',
                              style: TextStyle(
                                color: Color(0xFF065f46),
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),
                  ],

                  // Bouton
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacementNamed('/requests');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1e3a8a),
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 40,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 5,
                      ),
                      child: const Text(
                        '📋 Voir toutes les demandes',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  // Footer
                  const SizedBox(height: 30),
                  Container(
                    padding: const EdgeInsets.only(top: 20),
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Color(0xFFe5e7eb)),
                      ),
                    ),
                    child: Text(
                      'Action effectuée le ${DateTime.now().toString().substring(0, 19).replaceAll('T', ' à ')}',
                      style: const TextStyle(
                        color: Color(0xFF9ca3af),
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF6b7280),
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? const Color(0xFF1f2937),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _getIcon() {
    switch (type) {
      case 'success':
        return status == 'approved' ? '✅' : '❌';
      case 'already-processed':
        return status == 'approved' ? '✅' : '❌';
      case 'error':
        return '⚠️';
      default:
        return 'ℹ️';
    }
  }

  Color _getColor() {
    switch (type) {
      case 'success':
        return status == 'approved'
            ? const Color(0xFF059669)
            : const Color(0xFFdc2626);
      case 'already-processed':
        return status == 'approved'
            ? const Color(0xFF059669)
            : const Color(0xFFdc2626);
      case 'error':
        return const Color(0xFFdc2626);
      default:
        return const Color(0xFF6b7280);
    }
  }

  String _getTitle() {
    switch (type) {
      case 'success':
        return status == 'approved' ? 'Demande Approuvée' : 'Demande Rejetée';
      case 'already-processed':
        return status == 'approved'
            ? 'Demande Déjà Approuvée'
            : 'Demande Déjà Rejetée';
      case 'error':
        return 'Erreur';
      default:
        return 'Information';
    }
  }

  String _getMessage() {
    switch (type) {
      case 'success':
        final action = status == 'approved' ? 'approuvée' : 'rejetée';
        return userName != null
            ? 'La demande de $userName a été $action avec succès.'
            : 'La demande a été $action avec succès.';
      case 'already-processed':
        return 'Cette demande a déjà été traitée. Aucune action supplémentaire n\'est nécessaire.';
      case 'error':
        return status;
      default:
        return 'Une opération a été effectuée.';
    }
  }

  String _getStatusText() {
    if (status == 'approved') return 'APPROUVÉE';
    if (status == 'rejected') return 'REJETÉE';
    return status.toUpperCase();
  }
}
