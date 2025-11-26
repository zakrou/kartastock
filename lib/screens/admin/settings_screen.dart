import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _lowStockAlerts = true;
  bool _newRequestsAlerts = true;
  bool _dailyReports = false;
  String _selectedTheme = 'Clair';
  String _selectedLanguage = 'Français';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(context),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth > 1200;
          final isTablet =
              constraints.maxWidth > 600 && constraints.maxWidth <= 1200;
          final isMobile = constraints.maxWidth <= 600;

          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isDesktop ? 1400 : double.infinity,
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isMobile
                    ? 16
                    : isTablet
                        ? 24
                        : 32),
                child: isDesktop
                    ? _buildDesktopLayout(isDesktop)
                    : _buildMobileLayout(isMobile),
              ),
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      title: const Text(
        'Paramètres',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.black87,
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black87),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  // Layout Desktop (2 colonnes)
  Widget _buildDesktopLayout(bool isDesktop) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Colonne gauche - Notifications & Apparence
        Expanded(
          child: Column(
            children: [
              _buildNotificationsSection(isDesktop: isDesktop),
              const SizedBox(height: 24),
              _buildAppearanceSection(isDesktop: isDesktop),
            ],
          ),
        ),
        const SizedBox(width: 24),
        // Colonne droite - Sécurité, Données & À propos
        Expanded(
          child: Column(
            children: [
              _buildSecuritySection(isDesktop: isDesktop),
              const SizedBox(height: 24),
              _buildDataSection(isDesktop: isDesktop),
              const SizedBox(height: 24),
              _buildAboutSection(isDesktop: isDesktop),
            ],
          ),
        ),
      ],
    );
  }

  // Layout Mobile/Tablet
  Widget _buildMobileLayout(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildNotificationsSection(isDesktop: false),
        SizedBox(height: isMobile ? 20 : 24),
        _buildAppearanceSection(isDesktop: false),
        SizedBox(height: isMobile ? 20 : 24),
        _buildSecuritySection(isDesktop: false),
        SizedBox(height: isMobile ? 20 : 24),
        _buildDataSection(isDesktop: false),
        SizedBox(height: isMobile ? 20 : 24),
        _buildAboutSection(isDesktop: false),
      ],
    );
  }

  // Section Notifications
  Widget _buildNotificationsSection({required bool isDesktop}) {
    return _buildSection(
      title: 'Notifications',
      icon: Icons.notifications_outlined,
      isDesktop: isDesktop,
      children: [
        _buildSwitchTile(
          title: 'Alertes stock faible',
          subtitle:
              'Recevoir des notifications pour les produits en stock faible',
          icon: Icons.inventory_2_outlined,
          value: _lowStockAlerts,
          isDesktop: isDesktop,
          onChanged: (value) {
            setState(() => _lowStockAlerts = value);
          },
        ),
        _buildDivider(),
        _buildSwitchTile(
          title: 'Nouvelles demandes',
          subtitle: 'Être notifié des nouvelles demandes',
          icon: Icons.assignment_outlined,
          value: _newRequestsAlerts,
          isDesktop: isDesktop,
          onChanged: (value) {
            setState(() => _newRequestsAlerts = value);
          },
        ),
        _buildDivider(),
        _buildSwitchTile(
          title: 'Rapports quotidiens',
          subtitle: 'Recevoir un rapport par email chaque jour',
          icon: Icons.email_outlined,
          value: _dailyReports,
          isDesktop: isDesktop,
          onChanged: (value) {
            setState(() => _dailyReports = value);
          },
        ),
      ],
    );
  }

  // Section Apparence
  Widget _buildAppearanceSection({required bool isDesktop}) {
    return _buildSection(
      title: 'Apparence',
      icon: Icons.palette_outlined,
      isDesktop: isDesktop,
      children: [
        _buildSelectTile(
          title: 'Thème',
          subtitle: _selectedTheme,
          icon: Icons.brightness_6_outlined,
          isDesktop: isDesktop,
          onTap: () => _showThemeDialog(),
        ),
        _buildDivider(),
        _buildSelectTile(
          title: 'Langue',
          subtitle: _selectedLanguage,
          icon: Icons.language_outlined,
          isDesktop: isDesktop,
          onTap: () => _showLanguageDialog(),
        ),
      ],
    );
  }

  // Section Sécurité
  Widget _buildSecuritySection({required bool isDesktop}) {
    return _buildSection(
      title: 'Sécurité',
      icon: Icons.security_outlined,
      isDesktop: isDesktop,
      children: [
        _buildActionTile(
          title: 'Authentification à deux facteurs',
          subtitle: 'Ajouter une couche de sécurité supplémentaire',
          icon: Icons.verified_user_outlined,
          isDesktop: isDesktop,
          onTap: () {},
        ),
        _buildDivider(),
        _buildActionTile(
          title: 'Sessions actives',
          subtitle: 'Gérer vos sessions connectées',
          icon: Icons.devices_outlined,
          isDesktop: isDesktop,
          onTap: () {},
        ),
      ],
    );
  }

  // Section Données
  Widget _buildDataSection({required bool isDesktop}) {
    return _buildSection(
      title: 'Données',
      icon: Icons.storage_outlined,
      isDesktop: isDesktop,
      children: [
        _buildActionTile(
          title: 'Exporter les données',
          subtitle: 'Télécharger vos données',
          icon: Icons.download_outlined,
          isDesktop: isDesktop,
          onTap: () {},
        ),
        _buildDivider(),
        _buildActionTile(
          title: 'Effacer le cache',
          subtitle: 'Libérer de l\'espace',
          icon: Icons.cleaning_services_outlined,
          isDesktop: isDesktop,
          onTap: () => _clearCache(),
        ),
      ],
    );
  }

  // Section À propos
  Widget _buildAboutSection({required bool isDesktop}) {
    return _buildSection(
      title: 'À propos',
      icon: Icons.info_outlined,
      isDesktop: isDesktop,
      children: [
        _buildInfoTile(
          title: 'Version',
          value: '1.0.0',
          icon: Icons.app_settings_alt_outlined,
          isDesktop: isDesktop,
        ),
        _buildDivider(),
        _buildActionTile(
          title: 'Conditions d\'utilisation',
          subtitle: 'Lire les conditions',
          icon: Icons.description_outlined,
          isDesktop: isDesktop,
          onTap: () {},
        ),
        _buildDivider(),
        _buildActionTile(
          title: 'Politique de confidentialité',
          subtitle: 'Comment nous protégeons vos données',
          icon: Icons.privacy_tip_outlined,
          isDesktop: isDesktop,
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required bool isDesktop,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Row(
            children: [
              Icon(
                icon,
                size: isDesktop ? 20 : 18,
                color: Colors.grey[700],
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: isDesktop ? 15 : 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 16,
      endIndent: 16,
      color: Colors.grey[200],
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required bool isDesktop,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 20 : 16,
        vertical: isDesktop ? 12 : 8,
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isDesktop ? 12 : 10),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: isDesktop ? 22 : 20,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(width: isDesktop ? 16 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isDesktop ? 16 : 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: isDesktop ? 14 : 13,
                    color: Colors.grey[600],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildSelectTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isDesktop,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 20 : 16,
          vertical: isDesktop ? 16 : 12,
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(isDesktop ? 12 : 10),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: isDesktop ? 22 : 20,
                color: Colors.grey[700],
              ),
            ),
            SizedBox(width: isDesktop ? 16 : 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: isDesktop ? 16 : 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: isDesktop ? 14 : 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isDesktop,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 20 : 16,
          vertical: isDesktop ? 16 : 12,
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(isDesktop ? 12 : 10),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: isDesktop ? 22 : 20,
                color: Colors.grey[700],
              ),
            ),
            SizedBox(width: isDesktop ? 16 : 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: isDesktop ? 16 : 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: isDesktop ? 14 : 13,
                      color: Colors.grey[600],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile({
    required String title,
    required String value,
    required IconData icon,
    required bool isDesktop,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 20 : 16,
        vertical: isDesktop ? 16 : 12,
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isDesktop ? 12 : 10),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: isDesktop ? 22 : 20,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(width: isDesktop ? 16 : 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: isDesktop ? 16 : 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isDesktop ? 15 : 14,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _showThemeDialog() {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Choisir un thème'),
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isDesktop ? 400 : double.infinity,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildRadioOption(
                title: 'Clair',
                value: 'Clair',
                groupValue: _selectedTheme,
                icon: Icons.light_mode,
              ),
              _buildRadioOption(
                title: 'Sombre',
                value: 'Sombre',
                groupValue: _selectedTheme,
                icon: Icons.dark_mode,
              ),
              _buildRadioOption(
                title: 'Automatique',
                value: 'Automatique',
                groupValue: _selectedTheme,
                icon: Icons.brightness_auto,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguageDialog() {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Choisir une langue'),
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isDesktop ? 400 : double.infinity,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildRadioOption(
                title: 'Français',
                value: 'Français',
                groupValue: _selectedLanguage,
                icon: Icons.flag,
              ),
              _buildRadioOption(
                title: 'English',
                value: 'English',
                groupValue: _selectedLanguage,
                icon: Icons.flag,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRadioOption({
    required String title,
    required String value,
    required String groupValue,
    required IconData icon,
  }) {
    return InkWell(
      onTap: () {
        setState(() {
          if (title == 'Clair' || title == 'Sombre' || title == 'Automatique') {
            _selectedTheme = value;
          } else {
            _selectedLanguage = value;
          }
        });
        Navigator.pop(context);
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.grey[600]),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 15),
              ),
            ),
            Radio<String>(
              value: value,
              // ignore: deprecated_member_use
              groupValue: groupValue,
              // ignore: deprecated_member_use
              onChanged: (val) {
                setState(() {
                  if (title == 'Clair' ||
                      title == 'Sombre' ||
                      title == 'Automatique') {
                    _selectedTheme = val!;
                  } else {
                    _selectedLanguage = val!;
                  }
                });
                Navigator.pop(context);
              },
              activeColor: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  void _clearCache() {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.cleaning_services_outlined, color: AppColors.warning),
            SizedBox(width: 12),
            Text('Effacer le cache'),
          ],
        ),
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isDesktop ? 400 : double.infinity,
          ),
          child: const Text('Voulez-vous vraiment effacer le cache ?'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Cache effacé avec succès'),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warning,
            ),
            child: const Text('Effacer'),
          ),
        ],
      ),
    );
  }
}
