import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/authentication_service.dart';
import '../../models/user_model.dart';
import 'authentication_event.dart';
import 'authentication_state.dart';
import '../../services/notification_service.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthService authService = AuthService();
  final NotificationService _notificationService = NotificationService(); 

  AuthBloc(this.authService) : super(AuthInitial()) {
    on<Register>((event, emit) async {
      emit(AuthLoading());
      try {
        final user = UserModel(
          firstName: event.firstName,
          lastName: event.lastName,
          email: event.email,
          password: event.password,
          confirmPassword: event.confirmPassword,
        );
        final success = await authService.register(user);
        if (success) {
          emit(AuthInitial());
        } else {
          emit(AuthError("Email already exists."));
        }
      } catch (error) {
        emit(AuthError("Could not connect to server."));
      }
    });

    on<Login>((event, emit) async {
      emit(AuthLoading());
      try {
        var loginData = await authService.login(event.email, event.password);
        if (loginData != null) {
          var userId = loginData['userId'];
          var fullName = loginData['fullName'];
          emit(AuthSuccess(userId, fullName));
        } else {
          emit(AuthError("Invalid Email or Password."));
        }
      } catch (error) {
        emit(AuthError("Server is unreachable"));
      }
    });
    on<Logout>((event, emit) async {
      await _notificationService.cancelAll();
      emit(AuthInitial());
    });
  }
}
