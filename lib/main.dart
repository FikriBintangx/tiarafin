import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';
import 'package:tiara_fin/navigation/app_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await initializeDateFormatting('id_ID', null);

  // Ambil status dark mode dari SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('dark_mode') ?? false;

  runApp(TiaraFinApp(isDark: isDark));
}

class TiaraFinApp extends StatefulWidget {
  final bool isDark;
  const TiaraFinApp({super.key, required this.isDark});

  @override
  State<TiaraFinApp> createState() => _TiaraFinAppState();
}

class _TiaraFinAppState extends State<TiaraFinApp> {
  late bool _isDarkMode;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.isDark;
  }

  void _toggleTheme(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
    setState(() => _isDarkMode = value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'TiaraFin',
      debugShowCheckedModeBanner: false,
      theme: _isDarkMode ? getDarkTheme() : getAppTheme(),
      routerConfig: AppRouter.router,
      builder: (context, child) {
        return InheritedThemeController(
          isDark: _isDarkMode,
          onToggle: _toggleTheme,
          child: child!,
        );
      },
    );
  }
}

class InheritedThemeController extends InheritedWidget {
  final bool isDark;
  final void Function(bool) onToggle;

  const InheritedThemeController({
    super.key,
    required this.isDark,
    required this.onToggle,
    required super.child,
  });

  static InheritedThemeController? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<InheritedThemeController>();

  @override
  bool updateShouldNotify(covariant InheritedThemeController oldWidget) =>
      oldWidget.isDark != isDark;
}
