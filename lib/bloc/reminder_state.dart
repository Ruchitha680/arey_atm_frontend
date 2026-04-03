import '../models/reminder_model.dart';

abstract class ReminderState {}

class ReminderInitial extends ReminderState {}

class ReminderLoading extends ReminderState {}

class ReminderLoaded extends ReminderState {
  final List<ReminderModel> reminders;
  ReminderLoaded(this.reminders);
}

class ReminderEmpty extends ReminderState {}

class ReminderError extends ReminderState {
  final String message;
  ReminderError(this.message);
}
