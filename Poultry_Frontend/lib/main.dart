
import 'package:flutter/material.dart';

import 'screens/login_page.dart';
import 'utils/app_theme.dart';

void main() {
  runApp(const PoultryFarmApp());
}

class PoultryFarmApp extends StatelessWidget {
  const PoultryFarmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Poultry Farm Monitoring',
      theme: AppTheme.lightTheme,
      home: const LoginPage(),
    );
  }
}
