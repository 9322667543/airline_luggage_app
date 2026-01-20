import 'package:airline_luggage_app/providers/luggage_provider.dart';
import 'package:airline_luggage_app/screens/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async {
 
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(
    ChangeNotifierProvider(
    
      create: (context) => LuggageProvider(),
      child: const LuggageApp(),
    ),
  );
}

class LuggageApp extends StatelessWidget {
  const LuggageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Airline Luggage Tracker',
      theme: ThemeData(
    
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4A69E2),
          primary: const Color(0xFF4A69E2),
          secondary: const Color(0xFFFF9F43),
        ),
        fontFamily: 'SF Pro Display', 
        useMaterial3: true,
      
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      home: const DashboardScreen(),
    );
  }
}