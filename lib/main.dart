import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/authentication_service.dart';
import 'services/reminder_service.dart';
import 'services/notification_service.dart';
import 'bloc/authentication/authentication_bloc.dart';
import 'bloc/reminder_bloc.dart';
import 'screens/main_screen.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final int? savedUserId = prefs.getInt('userId');
  final String? savedName = prefs.getString('fullName');

  final authService = AuthService();
  final reminderService = ReminderService();
  final notificationService = NotificationService();

  await notificationService.init();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(create: (context) => AuthBloc(authService)),
        BlocProvider<ReminderBloc>(
          create: (context) =>
              ReminderBloc(reminderService, notificationService),
        ),
      ],
      child: AreyATMApp(savedUserId: savedUserId, savedName: savedName),
    ),
  );
}

class AreyATMApp extends StatelessWidget {
  final int? savedUserId;
  final String? savedName;

  const AreyATMApp({super.key, this.savedUserId, this.savedName});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AreyATM',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 117, 33, 243),
        ),
        useMaterial3: true,
      ),
      home: savedUserId != null
          ? HomeScreen(userId: savedUserId!, firstName: savedName ?? "")
          : const MainScreen(),
    );
  }
}
