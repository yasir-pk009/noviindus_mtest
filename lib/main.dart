import 'package:flutter/material.dart';
import 'package:mtest/src/presentation/screens/splash_screen.dart';
import 'package:provider/provider.dart';

import 'src/presentation/providers/auth_provider.dart';
import 'src/presentation/providers/booking_provider.dart';
import 'src/presentation/providers/patients_provider.dart';
import 'src/presentation/providers/lists_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <ChangeNotifierProvider<dynamic>>[
        ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
        ChangeNotifierProvider<BookingProvider>(
          create: (_) => BookingProvider(),
        ),
        ChangeNotifierProvider<PatientsProvider>(
          create: (_) => PatientsProvider(),
        ),
        ChangeNotifierProvider<ListsProvider>(create: (_) => ListsProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Login',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B6B3D)),
          useMaterial3: true,
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
