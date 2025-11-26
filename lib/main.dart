import 'package:kartastock/providers/requester_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'services/supabase_service.dart';
import 'providers/auth_provider.dart';
import 'providers/product_provider.dart';
import 'providers/request_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/admin/dashboard_screen.dart';
import 'screens/user/user_dashboard_screen.dart';
import 'screens/request_action_result_screen.dart';
import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialiser Supabase
  const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  await SupabaseService.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => RequestProvider()),
        ChangeNotifierProvider(create: (_) => RequesterProvider()),
      ],
      child: MaterialApp(
        title: 'Gestion de Stock',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme.copyWith(
          textTheme: GoogleFonts.interTextTheme(),
        ),
        // ✅ Utiliser onGenerateRoute au lieu de routes fixes
        onGenerateRoute: (settings) {
          // Parse l'URI pour récupérer les query parameters
          final uri = Uri.parse(settings.name ?? '/');

          // Route de confirmation depuis email
          if (uri.path == '/request-action-result') {
            final params = uri.queryParameters;
            return MaterialPageRoute(
              builder: (context) => RequestActionResultScreen(
                type: params['type'] ?? 'error',
                status: params['status'] ?? 'unknown',
                requestId: params['requestId'] ?? '',
                userName: params['userName'],
                department: params['department'],
                itemCount: int.tryParse(params['itemCount'] ?? '0'),
              ),
            );
          }

          // Route admin
          if (uri.path == '/admin') {
            return MaterialPageRoute(
              builder: (context) => const AdminDashboardScreen(),
            );
          }

          // Route utilisateur
          if (uri.path == '/user') {
            return MaterialPageRoute(
              builder: (context) => const UserDashboardScreen(),
            );
          }

          // Route de connexion
          if (uri.path == '/login') {
            return MaterialPageRoute(
              builder: (context) => const LoginScreen(),
            );
          }

          // Route par défaut
          return MaterialPageRoute(
            builder: (context) => const AuthWrapper(),
          );
        },
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initialize();
    });
  }

  Future<void> _initialize() async {
    await context.read<AuthProvider>().initialize();
    if (mounted) {
      setState(() => _isInitialized = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        if (!authProvider.isAuthenticated) {
          return const LoginScreen();
        }

        if (authProvider.isAdmin) {
          return const AdminDashboardScreen();
        }

        return const UserDashboardScreen();
      },
    );
  }
}
