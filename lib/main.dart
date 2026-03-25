import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/theme/app_theme.dart';
import 'features/journal/presentation/calendar_screen.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/data/auth_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Firebase omitido temporalmente para poder probar la UI en Chrome sin que se congele.
  // try {
  //   await Firebase.initializeApp();
  // } catch (e) {
  //   debugPrint("Aviso: Firebase omitido por ahora (falta config): $e");
  // }

  runApp(
    const ProviderScope(
      child: DreamJournalApp(),
    ),
  );
}

class DreamJournalApp extends ConsumerWidget {
  const DreamJournalApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isGuest = ref.watch(skipLoginProvider);
    final authState = ref.watch(authStateProvider);
    final currentThemeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Dream Journal AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: currentThemeMode,
      home: (isGuest || authState) 
        ? const CalendarScreen() 
        : const LoginScreen(),
    );
  }
}
