import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'services/authentication_service.dart';
import 'bloc/authentication/authentication_bloc.dart';
import 'screens/login_screen.dart';

void main() {
  final authService = AuthService();

  runApp(
    BlocProvider(
      create: (context) => AuthBloc(authService),
      child: const AreyATMApp(),
    ),
  );
}

class AreyATMApp extends StatelessWidget {
  const AreyATMApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AreyATM',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: LoginScreen(), 
    );
  }
}
