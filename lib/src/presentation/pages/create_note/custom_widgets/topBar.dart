import 'package:flutter/material.dart';
import 'package:location/location.dart';
import 'package:provider/provider.dart';

import '../../../../core/utils/note_options.dart';
import '../../../../core/utils/save_note_options.dart';
import '../../../../domain/entities/note.dart';
import '../../../../domain/entities/task.dart';
import '../../../providers/note_provider.dart';

class TopBar extends StatefulWidget implements PreferredSizeWidget {
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final List<Task> tasks;
  final Note? note;
  final String address;
  final LocationData locationData;

  const TopBar(this.titleController, this.descriptionController, this.tasks,
      this.note, this.address, this.locationData,
      {super.key});

  @override
  _TopBarState createState() => _TopBarState();

  @override
  Size get preferredSize => Size.fromHeight(70.0);
}

class _TopBarState extends State<TopBar> {
  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      height: 78,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF0D1B2A) : Colors.white,
        border: Border(
          bottom: BorderSide(
            color:
                isDarkMode ? const Color(0xFF1B2838) : const Color(0xFFE4E7EC),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
            ),
            onPressed: () {
              ActionButtonUtils.backButtonAction(
                  context,
                  widget.titleController,
                  widget.descriptionController,
                  widget.tasks,
                  widget.note,
                  widget.address,
                  widget.locationData);
            },
          ),
          Expanded(
            child: Container(
              height: 25,
              color: Colors.transparent,
            ),
          ),
          Row(
            children: [
              // Save button
              TextButton.icon(
                onPressed: () {
                  // Save the note
                  final savedId = NoteUtils.saveNote(
                    context,
                    widget.titleController,
                    widget.descriptionController,
                    widget.tasks,
                    widget.note,
                    widget.address,
                    widget.locationData,
                  );

                  if (savedId.isNotEmpty) {
                    // Navigate to home screen
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  }
                },
                icon: Icon(Icons.check, color: Color(0xFF156FEE)),
                label: Text(
                  'Save',
                  style: TextStyle(
                    color: Color(0xFF156FEE),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(width: 8),
              IconButton(
                icon: Icon(
                  Icons.share,
                  color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
                ),
                onPressed: () {
                  final noteContent = _buildNoteContent(
                      widget.titleController.text,
                      widget.descriptionController.text,
                      widget.tasks);
                  ActionButtonUtils.shareButtonAction(noteContent);
                },
              ),
              SizedBox(width: 8),
              IconButton(
                icon: (widget.note != null && widget.note!.isPinned)
                    ? Icon(
                        Icons.push_pin,
                        color: const Color(0xFF156FEE),
                      )
                    : Icon(
                        Icons.push_pin_outlined,
                        color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
                      ),
                onPressed: () {
                  if (widget.note != null) {
                    ActionButtonUtils.pinButtonAction(
                        widget.note!, context.read<NoteProvider>());
                    setState(() {});
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Save the note first to pin it')),
                    );
                  }
                },
              ),
              SizedBox(width: 8),
              IconButton(
                icon: Icon(
                  Icons.more_vert,
                  color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
                ),
                onPressed: () {
                  if (widget.note != null) {
                    ActionButtonUtils.showOptions(
                        context, context.read<NoteProvider>(), widget.note!);
                    setState(() {});
                  } else {
                    _showNewNoteOptions(context);
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showNewNoteOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Note Options',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ListTile(
                leading:
                    Icon(Icons.camera_alt_outlined, color: Color(0xFF156FEE)),
                title: Text('Add Photo'),
                subtitle: Text('Save the note first to add photos'),
                enabled: false,
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.white),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                                'Please save the note first before adding photos'),
                          ),
                        ],
                      ),
                      backgroundColor: Colors.orange,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading:
                    Icon(Icons.add_alarm_outlined, color: Color(0xFF156FEE)),
                title: Text('Time Reminder'),
                subtitle: Text('Save the note first to set reminders'),
                enabled: false,
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.white),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                                'Please save the note first before setting a reminder'),
                          ),
                        ],
                      ),
                      backgroundColor: Colors.orange,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  String _buildNoteContent(String title, String description, List<Task> tasks) {
    final StringBuffer contentBuffer = StringBuffer();

    // Add title
    contentBuffer.writeln('Title: $title');

    // Add description
    contentBuffer.writeln('Description: $description');

    // Add tasks
    if (tasks.isNotEmpty) {
      contentBuffer.writeln('Tasks:');
      for (final task in tasks) {
        contentBuffer.writeln('- ${task.text}');
      }
    }

    return contentBuffer.toString();
  }
}
