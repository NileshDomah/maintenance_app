import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// import 'screens/auth/login_screen.dart'; // TEMP: login disabled, see below
import 'screens/home/home_screen.dart';
import 'screens/home/qr_scan_screen.dart';
import 'demo/bypass_session.dart';
import 'demo/demo_data.dart';
// import 'demo/demo_session.dart'; // TEMP: unused while login is bypassed
import 'screens/admin/admin_home_screen.dart';
import 'screens/checklist/preventive_maintenance_screen.dart';
import 'screens/machine/machine_profile_screen.dart';
import 'screens/machine/manuals_screen.dart';
import 'screens/machine/spare_parts_screen.dart';
import 'firebase_options.dart';
import 'services/app_session.dart';
// import 'services/auth_service.dart'; // TEMP: unused while login is bypassed
// import 'services/session.dart'; // TEMP: unused while login is bypassed
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kDemoMode) {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  }
  runApp(const MaintenanceApp());
}

class MaintenanceApp extends StatelessWidget {
  const MaintenanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // TEMP: login screen is disabled for now (see _RootRouter below)
        // so every session is auto-signed-in as an admin. Restore with:
        //   ChangeNotifierProvider<AppSession>(
        //     create: (_) => kDemoMode ? DemoSession() : Session(AuthService()),
        //   ),
        ChangeNotifierProvider<AppSession>(create: (_) => BypassSession()),
      ],
      child: MaterialApp(
        title: 'RT Knits Maintenance',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const _RootRouter(),
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/scan':
              return MaterialPageRoute(builder: (_) => const QrScanScreen());
            case '/admin':
              return MaterialPageRoute(builder: (_) => const AdminHomeScreen());
            case '/machine':
              return MaterialPageRoute(
                builder: (_) =>
                    MachineProfileScreen(machineId: settings.arguments as String),
              );
            case '/machine/manuals':
              return MaterialPageRoute(
                builder: (_) => ManualsScreen(machineId: settings.arguments as String),
              );
            case '/machine/spare-parts':
              return MaterialPageRoute(
                builder: (_) => SparePartsScreen(machineId: settings.arguments as String),
              );
            case '/machine/maintenance':
              return MaterialPageRoute(
                builder: (_) =>
                    PreventiveMaintenanceScreen(machineId: settings.arguments as String),
              );
            default:
              return null;
          }
        },
      ),
    );
  }
}

class _RootRouter extends StatelessWidget {
  const _RootRouter();

  @override
  Widget build(BuildContext context) {
    // TEMP: login screen disabled for testing. Restore with:
    //   final session = context.watch<AppSession>();
    //   return session.isSignedIn ? const HomeScreen() : const LoginScreen();
    return const HomeScreen();
  }
}
