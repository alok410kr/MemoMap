import 'package:memomap/src/domain/entities/task.dart';

class Note {
  final String noteId;
  final String title;
  final String description;
  final List<Task> taskList;
  double latitude;
  double longitude;
  String address;
  String? label;
  bool isPinned;
  DateTime reminderTime;
  bool isSilent;
  List<String> imagePaths; // Added for photo support

  Note({
    required this.noteId,
    required this.title,
    this.description = '',
    this.taskList = const [],
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.address = '',
    this.label,
    required this.isPinned,
    required this.reminderTime,
    required this.isSilent,
    this.imagePaths = const [],
  });

  Note copyWith({
    String? noteId,
    String? title,
    String? description,
    List<Task>? taskList,
    double? latitude,
    double? longitude,
    String? address,
    String? label,
    bool? isPinned,
    DateTime? reminderTime,
    bool? isSilent,
    List<String>? imagePaths,
  }) {
    return Note(
      noteId: noteId ?? this.noteId,
      title: title ?? this.title,
      description: description ?? this.description,
      taskList: taskList ?? this.taskList,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      label: label ?? this.label,
      isPinned: isPinned ?? this.isPinned,
      reminderTime: reminderTime ?? this.reminderTime,
      isSilent: isSilent ?? this.isSilent,
      imagePaths: imagePaths ?? this.imagePaths,
    );
  }

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      noteId: json['noteId'],
      title: json['title'],
      description: json['description'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      taskList: List<Task>.from(json['taskList'].map((taskJson) => Task.fromJson(taskJson))),
      address: json['address'],
      label: json['label'],
      isPinned: json['isPinned'] ?? false,
      reminderTime: DateTime.parse(json['reminderTime']),
      isSilent: json['isSilent'] ?? false,
      imagePaths: json['imagePaths'] != null 
          ? List<String>.from(json['imagePaths']) 
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'noteId': noteId,
      'title': title,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'taskList': taskList.map((task) => task.toJson()).toList(),
      'address': address,
      'label': label,
      'isPinned': isPinned,
      'reminderTime': reminderTime.toIso8601String(),
      'isSilent': isSilent,
      'imagePaths': imagePaths,
    };
  }
}
