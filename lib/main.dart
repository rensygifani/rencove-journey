import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'screens/auth_page.dart';
import 'screens/onboarding_page.dart';
import 'screens/profile_form_page.dart';
import 'screens/shell.dart';
import 'services/auth_service.dart';
import 'state/app_state.dart';
import 'theme.dart';
import 'widgets/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  // Firebase Authentication bila sudah dikonfigurasi (flutterfire configure);
  // bila belum, otomatis memakai simulasi login lokal agar app tetap berjalan.
  AuthService auth;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    auth = FirebaseAuthService();
  } catch (_) {
    auth = LocalAuthService(prefs);
  }

  final state = AppState(prefs, auth);
  await state.init();
  runApp(RencoveApp(state: state));
}

class RencoveApp extends StatelessWidget {
  const RencoveApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'Rencove Journey',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const _Gate(),
      ),
    );
  }
}

/// Menentukan layar awal: onboarding -> masuk -> profil -> aplikasi.
class _Gate extends StatelessWidget {
  const _Gate();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    if (app.loading) return const Scaffold(body: LoadingView());
    if (!app.onboardingSeen) return const OnboardingPage();
    if (app.user == null) return const AuthPage();
    if (app.profile == null) return const ProfileFormPage(firstTime: true);
    return const Shell();
  }
}
