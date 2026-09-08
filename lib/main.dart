import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/theme_provider.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding
      .ensureInitialized();

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider =
        context.watch<ThemeProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Facebook Replication',

      themeMode:
          themeProvider.isDarkMode
              ? ThemeMode.dark
              : ThemeMode.light,

      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme:
            ColorScheme.fromSeed(
          seedColor:
              const Color(0xFF1877F2),
          brightness: Brightness.light,
        ),
        fontFamily: 'Frutiger',
        appBarTheme:
            const AppBarTheme(
          centerTitle: false,
        ),
      ),

      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme:
            ColorScheme.fromSeed(
          seedColor:
              const Color(0xFF1877F2),
          brightness: Brightness.dark,
        ),
        fontFamily: 'Frutiger',
      ),

      home: const SplashScreen(),
    );
  }
}