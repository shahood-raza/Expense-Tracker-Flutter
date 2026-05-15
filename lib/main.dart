import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';
import 'package:provider/provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'providers/expense_provider.dart';
import 'screens/category_management_screen.dart';
import 'screens/home_screen.dart';
import 'screens/tag_management_screen.dart';
import 'screens/login_screen.dart';
import 'providers/theme_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initLocalStorage();
  
  const storage = FlutterSecureStorage();
  String? token = await storage.read(key: 'token');

  runApp(MyApp(localStorage: localStorage, hasToken: token != null));
}

class MyApp extends StatelessWidget {
  final LocalStorage localStorage;
  final bool hasToken;

  const MyApp({super.key, required this.localStorage, required this.hasToken});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()), // Naya provider
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Expense Tracker',
            themeMode: themeProvider.themeMode, // Dynamic ThemeMode
            
            // --- LIGHT THEME (Midnight Emerald) ---
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF00695C), // Deep Teal
                primary: const Color(0xFF00695C),
                surface: const Color(0xFFF4F7F6),
              ),
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF00695C),
                foregroundColor: Colors.white,
                centerTitle: true,
              ),
              cardTheme: CardThemeData(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                color: Colors.white,
              ),
            ),

            // --- DARK THEME (Sleek Slate) ---
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                brightness: Brightness.dark,
                seedColor: const Color(0xFF00BFA5),
                surface: const Color(0xFF121212),
              ),
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF1E1E1E),
                foregroundColor: Colors.white,
              ),
              cardTheme: CardThemeData(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                color: const Color(0xFF1E1E1E),
              ),
            ),

            initialRoute: hasToken ? '/' : '/login',
            routes: {
              '/': (context) => const HomeScreen(),
              '/login': (context) =>  LoginScreen(),
              '/manage_categories': (context) => const CategoryManagementScreen(),
              '/manage_tags': (context) => const TagManagementScreen(),
            },
          );
        },
      ),
    );
  }
}