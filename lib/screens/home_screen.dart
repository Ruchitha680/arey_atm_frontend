import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/reminder_bloc.dart';
import '../bloc/reminder_event.dart';
import '../bloc/reminder_state.dart';

class HomeScreen extends StatelessWidget {
  final int userId;
  final String firstName;

  const HomeScreen({super.key, required this.userId, required this.firstName});

  @override
  Widget build(BuildContext context) {
    context.read<ReminderBloc>().add(LoadReminders(userId));
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          "AreyATM - Reminders",
          style: TextStyle(fontFamily: "georgia"),
        ),
        backgroundColor: const Color.fromARGB(255, 117, 33, 243),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<ReminderBloc, ReminderState>(
              builder: (context, state) {
                if (state is ReminderLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is ReminderEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(30.0),
                      child: Text(
                        "No reminders yet $firstName, click the bottom button to add some!",
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.grey,
                          fontFamily: "georgia",
                        ),
                      ),
                    ),
                  );
                }
                if (state is ReminderLoaded) {
                  return ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: state.reminders.length,
                    itemBuilder: (context, index) {
                      final task = state.reminders[index];
                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          title: Text(
                            task.taskName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              "Type: ${task.isRepeatable ? 'Repeatable' : 'One-time'}\n"
                              "Time: ${task.isRepeatable ? task.repeatInterval : task.dateTime.toString().split(' ')[0]}",
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                          onLongPress: () =>
                              _showDeleteSheet(context, task.id!, userId),
                        ),
                      );
                    },
                  );
                }
                return const Center(child: Text("Error fetching data"));
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20.0),
            child: SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 117, 33, 243),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {},
                child: const Text(
                  "Add New Reminder",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteSheet(BuildContext context, String reminderId, int userId) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text(
                "Delete Reminder",
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontFamily: "georgia"
                ),
              ),
              onTap: () {
                context.read<ReminderBloc>().add(
                  DeleteReminder(reminderId, userId),
                );
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.close),
              title: const Text("Cancel"),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
