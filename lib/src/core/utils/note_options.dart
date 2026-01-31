import 'package:flutter/material.dart';
import 'package:location/location.dart';
import 'package:mapit/src/core/utils/save_note_options.dart';
import 'package:mapit/src/domain/entities/note.dart';
import 'package:mapit/src/domain/entities/task.dart';
import 'package:mapit/src/presentation/providers/note_provider.dart';
import 'package:share_plus/share_plus.dart';

class ActionButtonUtils {
  static void backButtonAction(BuildContext context, TextEditingController titleController, TextEditingController descriptionController, List<Task> tasks, Note? note, String address, LocationData locationData) {
    Navigator.pop(context);
    NoteUtils.saveNote(context, titleController, descriptionController, tasks, note, address, locationData);
  }

  static void shareButtonAction(String content) {
    Share.share(content);
  }

  static void pinButtonAction(Note note, NoteProvider noteProvider) async {
    note.isPinned = !note.isPinned;
    noteProvider.updateNote(noteProvider.notes.indexWhere((n) => n.noteId == note.noteId), note);

    // NoteUtils.saveNote(note);
  }

  static Future<void> showOptions(BuildContext context, NoteProvider noteProvider, Note note) async {
    print("show_options clicked");
    Option? result = await showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: Icon(Icons.add_alarm_outlined, color: Color(0xFF156FEE)),
                title: Text('Time Reminder'),
                onTap: () async {
                  Navigator.pop(context); // Close bottom sheet first
                  
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(DateTime.now().year + 5),
                  );

                  if (pickedDate != null) {
                    TimeOfDay? pickedTime = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );

                    if (pickedTime != null) {
                      DateTime finalDateTime = DateTime(
                        pickedDate.year,
                        pickedDate.month,
                        pickedDate.day,
                        pickedTime.hour,
                        pickedTime.minute,
                      );

                      note.reminderTime = finalDateTime;
                      noteProvider.updateNote(noteProvider.notes.indexWhere((n) => n.noteId == note.noteId), note);
                    }
                  }
                },
              ),
              ListTile(
                leading: Icon(
                  note.isSilent ? Icons.volume_off : Icons.volume_up,
                  color: Color(0xFF156FEE),
                ),
                title: Text('Silent'),
                onTap: () {
                  note.isSilent = !note.isSilent;
                  noteProvider.updateNote(noteProvider.notes.indexWhere((n) => n.noteId == note.noteId), note);
                  Navigator.pop(context);
                },
              ),
              Divider(),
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

    if (result != null) {
      switch (result) {
        case Option.Edit:
        // Add functionality for edit option
          break;
        case Option.Delete:
          noteProvider.deleteNoteAndNavigate(context, note.noteId);
          break;
      }
    }
  }
}

enum Option { Edit, Delete }
