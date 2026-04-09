abstract class AuthEvent {}

class Register extends AuthEvent {
  final String firstName, lastName, email, password, confirmPassword;
  Register(
    this.firstName,
    this.lastName,
    this.email,
    this.password,
    this.confirmPassword,
  );
}

class Login extends AuthEvent {
  final String email;
  final String password;
  Login(this.email, this.password);
}
class Logout extends AuthEvent {} 
