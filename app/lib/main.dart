import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/di.dart';
import 'presentation/screens/area_screen.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/view_models/app_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  runApp(const GazaPricesApp());
}

class GazaPricesApp extends StatelessWidget {
  const GazaPricesApp({super.key});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF1F7A5A);
    final hasArea = sl<AppViewModel>().areaId != null;
    return MaterialApp(
      title: 'أسعار غزة',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: green, primary: green),
        scaffoldBackgroundColor: const Color(0xFFF6F7F6),
        appBarTheme: const AppBarTheme(backgroundColor: green, foregroundColor: Colors.white, centerTitle: false),
        useMaterial3: true,
      ),
      home: hasArea ? const HomeScreen() : const AreaScreen(),
    );
  }
}
