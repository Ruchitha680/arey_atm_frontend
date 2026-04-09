import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/reminder_bloc.dart';
import '../bloc/reminder_event.dart';
import '../models/reminder_model.dart';

class AddReminderScreen extends StatefulWidget {
  final int userId;
  const AddReminderScreen({super.key, required this.userId});

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _taskController = TextEditingController();

  bool _isRepeatable = false;
  String _selectedInterval = "Every 1 hour";
  DateTime? _selectedDateTime;

  Future<void> _pickDateTime() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      if (!mounted) return;
      TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (time != null) {
        setState(() {
          _selectedDateTime = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Add New Reminder",
          style: TextStyle(fontFamily: "georgia"),
        ),
        backgroundColor: const Color.fromARGB(255, 117, 33, 243),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _taskController,
                  decoration: const InputDecoration(
                    labelText: "Task Name",
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) =>
                      value!.isEmpty ? "Enter a task name" : null,
                ),
                const SizedBox(height: 20),
                CheckboxListTile(
                  title: const Text("Repeatable Task"),
                  subtitle: const Text("Check if this repeats multiple times"),
                  value: _isRepeatable,
                  activeColor: const Color.fromARGB(255, 117, 33, 243),
                  onChanged: (bool? val) {
                    setState(() {
                      _isRepeatable = val!;
                    });
                  },
                ),

                const Divider(),
                if (_isRepeatable)
                  DropdownButtonFormField<String>(
                    initialValue: _selectedInterval,
                    decoration: const InputDecoration(
                      labelText: "Repeat Interval",
                      border: OutlineInputBorder(),
                    ),
                    items:
                        [
                              "Every 1 minute",
                              "Every 5 minutes",
                              "Every 1 hour",
                              "Every 2 hours",
                              "Daily",
                              "Every Monday",
                              "Every Tuesday",
                            ]
                            .map(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: Text(value),
                              ),
                            )
                            .toList(),
                    onChanged: (value) => setState(() {
                      _selectedInterval = value!;
                    }),
                  )
                else
                  ListTile(
                    title: Text(
                      _selectedDateTime == null
                          ? "Select Specific Date & Time"
                          : "Scheduled: ${_selectedDateTime.toString().split('.')[0]}",
                    ),
                    leading: const Icon(Icons.calendar_month),
                    onTap: _pickDateTime,
                    tileColor: Colors.purple.withAlpha(15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),

                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 117, 33, 243),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        if (!_isRepeatable && _selectedDateTime == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Please select a date and time"),
                            ),
                          );
                          return;
                        }
                        try {
                          final newReminder = ReminderModel(
                            taskName: _taskController.text,
                            isRepeatable: _isRepeatable,
                            repeatInterval: _isRepeatable
                                ? _selectedInterval
                                : null,
                            dateTime: _isRepeatable ? null : _selectedDateTime,
                          );
                          context.read<ReminderBloc>().add(
                            AddReminder(newReminder, widget.userId),
                          );
                          Navigator.pop(context);
                        } catch (error) {
                          debugPrint("Error: $error");
                        }
                      }
                    },
                    child: const Text(
                      "Save Reminder",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
