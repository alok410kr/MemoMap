import 'package:flutter/material.dart';
import 'package:location/location.dart';
import 'package:memomap/src/core/utils/save_note_options.dart';
import 'package:memomap/src/domain/entities/note.dart';
import 'package:memomap/src/domain/entities/task.dart';
import 'package:memomap/src/presentation/providers/note_provider.dart';
import 'package:memomap/src/shared/services/notification_service.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image_picker/image_picker.dart';
import '../../shared/services/image_service.dart';

class ActionButtonUtils {
  static void backButtonAction(
      BuildContext context,
      TextEditingController titleController,
      TextEditingController descriptionController,
      List<Task> tasks,
      Note? note,
      String address,
      LocationData locationData) {
    Navigator.pop(context);
    NoteUtils.saveNote(context, titleController, descriptionController, tasks,
        note, address, locationData);
  }

  static void shareButtonAction(String content) {
    Share.share(content);
  }

  static void pinButtonAction(Note note, NoteProvider noteProvider) async {
    note.isPinned = !note.isPinned;
    noteProvider.updateNote(
        noteProvider.notes.indexWhere((n) => n.noteId == note.noteId), note);

    // NoteUtils.saveNote(note);
  }

  static Future<void> showOptions(
      BuildContext context, NoteProvider noteProvider, Note note) async {
    print("🔵 ========== SHOW OPTIONS CLICKED ==========");
    print("📝 Note ID: ${note.noteId}");
    print("📝 Note Title: ${note.title}");
    print("📸 Current images: ${note.imagePaths.length}");

    Option? result = await showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Theme.of(context).cardColor,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Add Photo Option
              ListTile(
                leading:
                    Icon(Icons.camera_alt_outlined, color: Color(0xFF156FEE)),
                title: Text('Add Photo'),
                onTap: () {
                  print("📸 ========== ADD PHOTO TAPPED ==========");
                  Navigator.pop(context, Option.AddPhoto);
                },
              ),
              // Time Reminder Option
              ListTile(
                leading:
                    Icon(Icons.add_alarm_outlined, color: Color(0xFF156FEE)),
                title: Text('Time Reminder'),
                onTap: () {
                  print("⏰ ========== TIME REMINDER TAPPED ==========");
                  Navigator.pop(context, Option.TimeReminder);
                },
              ),
              // Silent Mode Option
              ListTile(
                leading: Icon(
                  note.isSilent ? Icons.volume_off : Icons.volume_up,
                  color: Color(0xFF156FEE),
                ),
                title: Text('Silent'),
                subtitle: Text(note.isSilent
                    ? 'Notifications are muted'
                    : 'Notifications are enabled'),
                onTap: () {
                  Navigator.pop(context, Option.Silent);
                },
              ),
              Divider(height: 1),
              // Delete Note Option
              ListTile(
                leading: Icon(Icons.delete_outline, color: Colors.red),
                title: Text('Delete Note', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context, Option.Delete);
                },
              ),
            ],
          ),
        );
      },
    );

    // Handle the result AFTER the bottom sheet is closed and context is still valid
    if (result != null && context.mounted) {
      switch (result) {
        case Option.AddPhoto:
          await _handleAddPhoto(context, noteProvider, note);
          break;
        case Option.TimeReminder:
          await _handleTimeReminder(context, noteProvider, note);
          break;
        case Option.Silent:
          _handleSilentMode(context, noteProvider, note);
          break;
        case Option.Delete:
          noteProvider.deleteNoteAndNavigate(context, note.noteId);
          break;
        case Option.Edit:
          // Add functionality for edit option
          break;
      }
    }
  }

  static Future<void> _handleAddPhoto(
      BuildContext context, NoteProvider noteProvider, Note note) async {
    try {
      // Show options: Camera or Gallery
      print("📸 Showing camera/gallery options...");
      final source = await showModalBottomSheet<ImageSource>(
        context: context,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        backgroundColor: Theme.of(context).cardColor,
        builder: (context) => Container(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Choose Photo Source',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ListTile(
                leading: Icon(Icons.camera_alt, color: Color(0xFF156FEE)),
                title: Text('Take Photo'),
                subtitle: Text('Use camera to take a new photo'),
                onTap: () {
                  print("📸 Camera selected");
                  Navigator.pop(context, ImageSource.camera);
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library, color: Color(0xFF156FEE)),
                title: Text('Choose from Gallery'),
                subtitle: Text('Select from your photo library'),
                onTap: () {
                  print("📸 Gallery selected");
                  Navigator.pop(context, ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      );

      print("📸 Source selected: $source");

      if (source != null && context.mounted) {
        final imageService = ImageService();
        String? imagePath;

        try {
          if (source == ImageSource.camera) {
            print("📸 Opening camera...");
            imagePath = await imageService.pickImageFromCamera();
          } else {
            print("📸 Opening gallery...");
            imagePath = await imageService.pickImageFromGallery();
          }
          print("📸 Image path: $imagePath");
        } catch (e) {
          print("❌ Error picking image: $e");
        }

        if (context.mounted) {
          if (imagePath != null && imagePath.isNotEmpty) {
            print("✅ Image picked successfully: $imagePath");
            // Add image to note
            note.imagePaths = [...note.imagePaths, imagePath];
            print("📸 Updated image paths: ${note.imagePaths}");

            noteProvider.updateNote(
              noteProvider.notes.indexWhere((n) => n.noteId == note.noteId),
              note,
            );
            print("✅ Note updated in provider");

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.white),
                    SizedBox(width: 12),
                    Text('Photo added successfully!'),
                  ],
                ),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          } else {
            print("⚠️ No image selected or path is empty");
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.white),
                    SizedBox(width: 12),
                    Text('No photo selected'),
                  ],
                ),
                backgroundColor: Colors.orange,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          }
        }
      } else {
        print("⚠️ Source selection cancelled");
      }
    } catch (e, stackTrace) {
      print("❌ ERROR in Add Photo: $e");
      print("❌ Stack trace: $stackTrace");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.white),
                SizedBox(width: 12),
                Expanded(child: Text('Error: $e')),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  static Future<void> _handleTimeReminder(
      BuildContext context, NoteProvider noteProvider, Note note) async {
    try {
      final isDarkMode = Theme.of(context).brightness == Brightness.dark;

      print("⏰ Showing date picker...");
      DateTime? pickedDate = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime.now(),
        lastDate: DateTime(DateTime.now().year + 5),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: isDarkMode
                  ? ColorScheme.dark(
                      primary: const Color(0xFF64B5F6),
                      onPrimary: Colors.black,
                      surface: const Color(0xFF1B2838),
                      onSurface: Colors.white,
                    )
                  : ColorScheme.light(
                      primary: const Color(0xFF156FEE),
                      onPrimary: Colors.white,
                      onSurface: Colors.black,
                    ),
              dialogBackgroundColor:
                  isDarkMode ? const Color(0xFF1B2838) : Colors.white,
            ),
            child: child!,
          );
        },
      );

      print("⏰ Date picked: $pickedDate");

      if (pickedDate != null && context.mounted) {
        print("⏰ Showing time picker...");
        TimeOfDay? pickedTime = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.now(),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: isDarkMode
                    ? ColorScheme.dark(
                        primary: const Color(0xFF64B5F6),
                        onPrimary: Colors.black,
                        surface: const Color(0xFF1B2838),
                        onSurface: Colors.white,
                      )
                    : ColorScheme.light(
                        primary: const Color(0xFF156FEE),
                        onPrimary: Colors.white,
                        onSurface: Colors.black,
                      ),
                dialogBackgroundColor:
                    isDarkMode ? const Color(0xFF1B2838) : Colors.white,
                timePickerTheme: TimePickerThemeData(
                  backgroundColor:
                      isDarkMode ? const Color(0xFF1B2838) : Colors.white,
                  dialBackgroundColor:
                      isDarkMode ? const Color(0xFF0D1B2A) : Colors.grey[200],
                  hourMinuteColor: isDarkMode
                      ? const Color(0xFF0D1B2A)
                      : const Color(0xFFE3F2FD),
                  hourMinuteTextColor: isDarkMode ? Colors.white : Colors.black,
                  dayPeriodColor: isDarkMode
                      ? const Color(0xFF0D1B2A)
                      : const Color(0xFFE3F2FD),
                  dayPeriodTextColor: isDarkMode ? Colors.white : Colors.black,
                  entryModeIconColor:
                      isDarkMode ? Colors.white70 : Colors.black54,
                ),
              ),
              child: child!,
            );
          },
        );

        print("⏰ Time picked: $pickedTime");

        if (pickedTime != null && context.mounted) {
          DateTime finalDateTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );

          print("⏰ Final reminder time: $finalDateTime");

          note.reminderTime = finalDateTime;
          noteProvider.updateNote(
            noteProvider.notes.indexWhere((n) => n.noteId == note.noteId),
            note,
          );

          // Schedule the notification
          await NotificationService.scheduleReminder(note);

          print("✅ Reminder saved and notification scheduled");

          // Show confirmation
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.alarm, color: Colors.white),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Reminder set for ${finalDateTime.day}/${finalDateTime.month}/${finalDateTime.year} at ${pickedTime.format(context)}',
                    ),
                  ),
                ],
              ),
              backgroundColor: Color(0xFF156FEE),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              duration: Duration(seconds: 3),
            ),
          );
        } else {
          print("⚠️ Time selection cancelled");
        }
      } else {
        print("⚠️ Date selection cancelled");
      }
    } catch (e, stackTrace) {
      print("❌ ERROR in Time Reminder: $e");
      print("❌ Stack trace: $stackTrace");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.white),
                SizedBox(width: 12),
                Expanded(child: Text('Error: $e')),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  static void _handleSilentMode(
      BuildContext context, NoteProvider noteProvider, Note note) {
    note.isSilent = !note.isSilent;
    noteProvider.updateNote(
      noteProvider.notes.indexWhere((n) => n.noteId == note.noteId),
      note,
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                note.isSilent ? Icons.volume_off : Icons.volume_up,
                color: Colors.white,
              ),
              SizedBox(width: 12),
              Text(
                note.isSilent ? 'Silent mode enabled' : 'Silent mode disabled',
              ),
            ],
          ),
          backgroundColor: note.isSilent ? Colors.orange : Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}

enum Option { Edit, Delete, AddPhoto, TimeReminder, Silent }
