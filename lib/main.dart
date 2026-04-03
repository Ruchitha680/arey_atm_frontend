import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'services/authentication_service.dart';
import 'services/reminder_service.dart';
import 'bloc/authentication/authentication_bloc.dart';
import 'screens/main_screen.dart';
import 'bloc/reminder_bloc.dart';

void main() {
  final authService = AuthService();
  final reminderService = ReminderService();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(create: (context) => AuthBloc(authService)),
        BlocProvider<ReminderBloc>(
          create: (context) => ReminderBloc(reminderService),
        ),
      ],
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
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: MainScreen(),
    );
  }
}
