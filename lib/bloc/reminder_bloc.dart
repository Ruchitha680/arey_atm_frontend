import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/reminder_service.dart';
import 'reminder_event.dart';
import 'reminder_state.dart';

class ReminderBloc extends Bloc<ReminderEvent, ReminderState> {
  final ReminderService service;

  ReminderBloc(this.service) : super(ReminderInitial()) {
    on<LoadReminders>((event, emit) async {
      emit(ReminderLoading());
      try {
        final list = await service.getReminders(event.userId);
        if (list.isEmpty) {
          emit(ReminderEmpty());
        } else {
          emit(ReminderLoaded(list));
        }
      } catch (error) {
        emit(ReminderError("Could not load reminders: $error"));
      }
    });

    on<AddReminder>((event, emit) async {
      try {
        final success = await service.addReminder(event.reminder, event.userId);        
        if (success) {
          add(LoadReminders(event.userId)); 
        } else {
          emit(ReminderError("Failed to save reminder"));
        }
      } catch (error) {
        emit(ReminderError("Network Error: Backend unreachable"));
      }
    });

    on<DeleteReminder>((event, emit) async {
      try {
        final success = await service.deleteReminder(event.reminderId);
        if (success) {
          add(LoadReminders(event.userId));
        } else {
          emit(ReminderError("Delete failed"));
        }
      } catch (error) {
        emit(ReminderError("Network Error"));
      }
    });
  }
}
