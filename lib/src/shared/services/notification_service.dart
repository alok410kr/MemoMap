import 'dart:ui';
import 'package:awesome_notifications/awesome_notifications.dart';

import '../../domain/entities/note.dart';

class NotificationService {
  static final AwesomeNotifications _notifications = AwesomeNotifications();

  /// Initialize notifications
  static Future<void> initialize() async {
    await _notifications.initialize(
      null, // Use default icon
      [
        NotificationChannel(
          channelKey: 'geofence_channel',
          channelName: 'Location Reminders',
          channelDescription: 'Notifications for location-based reminders',
          defaultColor: const Color(0xFF156FEE),
          ledColor: const Color(0xFF156FEE),
          importance: NotificationImportance.High,
        ),
        NotificationChannel(
          channelKey: 'reminder_channel',
          channelName: 'Time Reminders',
          channelDescription: 'Notifications for time-based reminders',
          defaultColor: const Color(0xFFFF9800),
          ledColor: const Color(0xFFFF9800),
          importance: NotificationImportance.High,
        ),
      ],
    );
  }

  /// Show notification when user is near a note location
  void showNoteFoundNotification(Note note) async {
    if (note.isSilent) return; // Don't show if silent mode is enabled

    int remainingTasks =
        note.taskList.where((task) => task.isCompleted == false).length;
    _notifications.createNotification(
      content: NotificationContent(
        id: note.noteId.hashCode,
        channelKey: 'geofence_channel',
        title: '📍 ${note.title}',
        body: remainingTasks > 0
            ? 'You have $remainingTasks tasks remaining'
            : 'You are near this note location',
        notificationLayout: NotificationLayout.BigText,
        payload: {'noteId': note.noteId},
      ),
      actionButtons: [
        NotificationActionButton(
          key: 'OPEN_NOTE',
          label: 'Open Note',
        ),
      ],
    );
  }

  /// Schedule a time-based reminder notification
  static Future<void> scheduleReminder(Note note) async {
    if (note.isSilent) return; // Don't schedule if silent mode is enabled

    // Cancel any existing scheduled notification for this note
    await cancelReminder(note.noteId);

    // Only schedule if reminder time is in the future
    if (note.reminderTime.isAfter(DateTime.now())) {
      int remainingTasks =
          note.taskList.where((task) => !task.isCompleted).length;

      await _notifications.createNotification(
        content: NotificationContent(
          id: note.noteId.hashCode,
          channelKey: 'reminder_channel',
          title: '⏰ ${note.title}',
          body: remainingTasks > 0
              ? 'Reminder: You have $remainingTasks tasks remaining'
              : 'Time for your reminder!',
          notificationLayout: NotificationLayout.BigText,
          payload: {'noteId': note.noteId},
        ),
        schedule: NotificationCalendar.fromDate(date: note.reminderTime),
        actionButtons: [
          NotificationActionButton(
            key: 'OPEN_NOTE',
            label: 'Open Note',
          ),
          NotificationActionButton(
            key: 'DISMISS',
            label: 'Dismiss',
          ),
        ],
      );
    }
  }

  /// Cancel a scheduled reminder
  static Future<void> cancelReminder(String noteId) async {
    await _notifications.cancel(noteId.hashCode);
  }

  /// Request notification permissions
  static Future<bool> requestPermission() async {
    return await _notifications.requestPermissionToSendNotifications();
  }
}
