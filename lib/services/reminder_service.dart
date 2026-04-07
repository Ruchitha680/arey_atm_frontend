import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/reminder_model.dart';

class ReminderService {
  final String nosqlUrl = "http://localhost:4005/reminders";

  Future<List<ReminderModel>> getReminders(int userId) async {
    try {
      final response = await http.get(Uri.parse('$nosqlUrl/$userId'));
      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);
        return data.map((item) => ReminderModel.fromJson(item)).toList();
      } else {
        return [];
      }
    } catch (error) {
      return [];
    }
  }

  Future<bool> deleteReminder(String id) async {
    try {
      final response = await http.delete(Uri.parse('$nosqlUrl/$id'));
      return response.statusCode == 200;
    } catch (error) {
      return false;
    }
  }

  Future<bool> addReminder(ReminderModel reminder, int userId) async {
    try {
      final Map<String, dynamic> reminderData = reminder.toJson();
      reminderData['userId'] = userId;
      final response = await http.post(
        Uri.parse(nosqlUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(reminderData),
      );
      return response.statusCode == 201;
    } catch (error) {
      return false;
    }
  }
}
