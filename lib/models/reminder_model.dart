class ReminderModel {
  final String? id;
  final String taskName;
  final bool isRepeatable;
  final String? repeatInterval;
  final DateTime? dateTime;

  ReminderModel({
    this.id,
    required this.taskName,
    required this.isRepeatable,
    this.repeatInterval,
    this.dateTime,
  });

  factory ReminderModel.fromJson(Map<String, dynamic> json) {
    return ReminderModel(
      id: json['id']?.toString() ?? json['_id']?.toString(),
      taskName: json['taskName'] ?? '',
      isRepeatable: json['isRepeatable'] is int
          ? json['isRepeatable'] == 1
          : (json['isRepeatable'] ?? false),
      repeatInterval: json['repeatInterval'],
      dateTime: json['dateTime'] != null
          ? DateTime.parse(json['dateTime'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'taskName': taskName,
      'isRepeatable': isRepeatable,
      'repeatInterval': repeatInterval,
      'dateTime': dateTime?.toIso8601String(),
    };
  }
}
