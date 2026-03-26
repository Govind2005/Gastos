import 'package:flutter/material.dart';
import 'package:gastos_app/models/budget_model.dart';
import 'package:gastos_app/screens/main_shell.dart';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:gastos_app/models/category_model.dart';
import 'package:gastos_app/models/transaction_model.dart';
import 'screens/onboarding_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register adapters
  Hive.registerAdapter(CategoryModelAdapter());
  Hive.registerAdapter(TransactionModelAdapter());
  Hive.registerAdapter(BudgetModelAdapter());

  // Open boxes
  await Hive.openBox<CategoryModel>('categories');
  await Hive.openBox<TransactionModel>('transactions');
  await Hive.openBox<BudgetModel>('budgets');
  await Hive.openBox<String>('merchantCategory');

  await Hive.openBox('settings');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsBox = Hive.box('settings');
    final hasSeenOnboarding =
    settingsBox.get('hasSeenOnboarding', defaultValue: false);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: hasSeenOnboarding
          ? const MainShell()
          : const OnboardingScreen(),

    );
  }
}
//to do
//name and logo of app should show