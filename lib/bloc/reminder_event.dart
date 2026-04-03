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
