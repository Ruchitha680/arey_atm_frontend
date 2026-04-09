import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/reminder_model.dart';

class ReminderService {
  final String nosqlUrl = "http://localhost:4005/reminders";

  Future<List<ReminderModel>> getReminders(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    
    try {
      final response = await http.get(Uri.parse('$nosqlUrl/$userId'));     
      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);
        await prefs.setString('cached_reminders', jsonEncode(data));        
        return data.map((item) => ReminderModel.fromJson(item)).toList();
      } else {
        String? cachedData = prefs.getString('cached_reminders');
        if (cachedData != null) {
          List data = jsonDecode(cachedData);
          return data.map((item) => ReminderModel.fromJson(item)).toList();
        }
        return [];
      }
    } catch (error) {
      String? cachedData = prefs.getString('cached_reminders');
      if (cachedData != null) {
        List data = jsonDecode(cachedData);
        return data.map((item) => ReminderModel.fromJson(item)).toList();
      }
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

  Future<ReminderModel?> addReminder(ReminderModel reminder, int userId) async {
    try {
      final Map<String, dynamic> reminderData = reminder.toJson();
      reminderData['userId'] = userId;      
      final response = await http.post(
        Uri.parse(nosqlUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(reminderData),
      );
      if (response.statusCode == 201) {
        return ReminderModel.fromJson(jsonDecode(response.body));
      }
      return null;
    } catch (error) {
      return null;
    }
  }
}
