import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'providers/app_providers.dart';
import 'screens/screens.dart';

class ResumeIqApp extends StatelessWidget {
  final bool firebaseReady;
  const ResumeIqApp({super.key, required this.firebaseReady});
  @override
  Widget build(BuildContext context) => MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider(firebaseReady)),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => ResumeProvider(firebaseReady)),
        ],
        child: Consumer<ThemeProvider>(
          builder: (_, theme, __) => MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'ResumeAI',
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: theme.dark ? ThemeMode.dark : ThemeMode.light,
            home: const SplashScreen(),
          ),
        ),
      );
}
