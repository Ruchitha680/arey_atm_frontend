import '../models/reminder_model.dart';

abstract class ReminderEvent {}

class LoadReminders extends ReminderEvent {
  final int userId;
  LoadReminders(this.userId);
}

class DeleteReminder extends ReminderEvent {
  final String reminderId;
  final int userId;
  DeleteReminder(this.reminderId, this.userId);
}

class AddReminder extends ReminderEvent {
  final ReminderModel reminder;
  final int userId;          
  AddReminder(this.reminder, this.userId);
}