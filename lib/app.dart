import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';

class CiviSpeakApp extends StatefulWidget {
  const CiviSpeakApp({
    super.key,
    this.showSplash = true,
    this.authService,
  });

  final bool showSplash;
  final AuthService? authService;

  @override
  State<CiviSpeakApp> createState() => _CiviSpeakAppState();
}

class _CiviSpeakAppState extends State<CiviSpeakApp> {
  late final AuthService _authService = widget.authService ?? AuthService();

  @override
  Widget build(BuildContext context) {
    final home = widget.showSplash
        ? const SplashScreen()
        : (_authService.isAuthenticated
              ? const MainShell()
              : const LoginScreen());

    return AuthScope(
      authService: _authService,
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: home,
      ),
    );
  }
}
