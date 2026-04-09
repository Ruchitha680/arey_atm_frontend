import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/reminder_service.dart';
import '../../services/notification_service.dart';
import 'reminder_event.dart';
import 'reminder_state.dart';

class ReminderBloc extends Bloc<ReminderEvent, ReminderState> {
  final ReminderService service;
  final NotificationService notificationService;

  ReminderBloc(this.service, this.notificationService)
    : super(ReminderInitial()) {
    on<LoadReminders>((event, emit) async {
      emit(ReminderLoading());
      try {
        final list = await service.getReminders(event.userId);
        await notificationService.cancelAll();
        if (list.isEmpty) {
          emit(ReminderEmpty());
        } else {
          for (var reminder in list) {
            bool isFuture =
                reminder.dateTime != null &&
                reminder.dateTime!.isAfter(DateTime.now());
            if (reminder.isRepeatable || isFuture) {
              await notificationService.scheduleNotification(
                id: reminder.id!,
                taskName: reminder.taskName,
                isRepeatable: reminder.isRepeatable,
                interval: reminder.repeatInterval,
                dateTime: reminder.dateTime,
              );
            }
          }
          emit(ReminderLoaded(list));
        }
      } catch (error) {
        emit(ReminderError("Could not load reminders: $error"));
      }
    });

    on<AddReminder>((event, emit) async {
      try {
        final savedReminder = await service.addReminder(
          event.reminder,
          event.userId,
        );
        if (savedReminder != null) {
          await notificationService.scheduleNotification(
            id: savedReminder.id!,
            taskName: savedReminder.taskName,
            isRepeatable: savedReminder.isRepeatable,
            interval: savedReminder.repeatInterval,
            dateTime: savedReminder.dateTime,
          );
          add(LoadReminders(event.userId));
        } else {
          emit(ReminderError("Failed to save reminder to backend"));
        }
      } catch (error) {
        emit(ReminderError("Network Error: Could not reach server"));
      }
    });

    on<DeleteReminder>((event, emit) async {
      try {
        final success = await service.deleteReminder(event.reminderId);
        if (success) {
          await notificationService.cancel(event.reminderId);
          add(LoadReminders(event.userId));
        } else {
          emit(ReminderError("Delete failed"));
        }
      } catch (error) {
        emit(ReminderError("Network Error"));
      }
    });
  }
  @override
  Future<void> close() async {
    await notificationService.cancelAll(); 
    return super.close();
  }
}
