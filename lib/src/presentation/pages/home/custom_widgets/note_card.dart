import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:memomap/src/domain/entities/note.dart';
import 'package:provider/provider.dart';
import '../../../providers/note_provider.dart';
import '../../create_note/create_note_view.dart';

class NoteTile extends StatelessWidget {
  final Note? note;

  const NoteTile({super.key, this.note});

  String _formatReminderTime(DateTime time) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final reminderDate = DateTime(time.year, time.month, time.day);

    if (reminderDate == today) {
      return 'Today ${DateFormat('HH:mm').format(time)}';
    } else if (reminderDate == tomorrow) {
      return 'Tomorrow ${DateFormat('HH:mm').format(time)}';
    } else {
      return DateFormat('dd/MM HH:mm').format(time);
    }
  }

  String _getPriorityText(String? label) {
    switch (label) {
      case 'low':
        return 'Low Priority';
      case 'moderate':
        return 'Mid Priority';
      case 'high':
        return 'High Priority';
      default:
        return 'Mid Priority';
    }
  }

  Color _getPriorityColor(String? label) {
    switch (label) {
      case 'low':
        return const Color(0xFF4CAF50);
      case 'moderate':
        return const Color(0xFF12B669);
      case 'high':
        return const Color(0xFFEF5350);
      default:
        return const Color(0xFF12B669);
    }
  }

  @override
  Widget build(BuildContext context) {
    print(
        '🏠 NOTE CARD - Title: ${note?.title}, Address: ${note?.address}, Lat: ${note?.latitude}, Long: ${note?.longitude}');

    return Dismissible(
      key: Key(note?.noteId ?? ''),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.delete_outline,
          color: Colors.white,
          size: 28,
        ),
      ),
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text('Delete Note'),
              content: const Text('Are you sure you want to delete this note?'),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                  child: const Text('Delete'),
                ),
              ],
            );
          },
        );
      },
      onDismissed: (direction) {
        final noteProvider = Provider.of<NoteProvider>(context, listen: false);
        final noteIndex =
            noteProvider.notes.indexWhere((n) => n.noteId == note!.noteId);
        if (noteIndex != -1) {
          noteProvider.deleteNote(noteIndex);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Note deleted'),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: GestureDetector(
        onTap: () {
          print(
              '🔵 OPENING NOTE - ID: ${note?.noteId}, Address: ${note?.address}');
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CreateNoteScreen(note: note),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Builder(
            builder: (context) {
              final isDarkMode =
                  Theme.of(context).brightness == Brightness.dark;

              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDarkMode ? const Color(0xFF1B2838) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    width: 1,
                    color: isDarkMode
                        ? const Color(0xFF2D3F50)
                        : const Color(0xFFE4E7EC),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isDarkMode
                          ? Colors.black.withOpacity(0.3)
                          : const Color(0x0C000000),
                      blurRadius: 13.40,
                      offset: const Offset(0, 4),
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            note?.title ?? 'Untitled',
                            style: TextStyle(
                              color: isDarkMode
                                  ? const Color(0xFF64B5F6)
                                  : const Color(0xFF156FEE),
                              fontSize: 20,
                              fontFamily: 'Gilroy-SemiBold',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        // Reminder icon - show if reminder is set (future date)
                        if (note?.reminderTime != null &&
                            note!.reminderTime.isAfter(DateTime.now()))
                          Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isDarkMode
                                  ? const Color(0xFFFFB74D).withOpacity(0.15)
                                  : const Color(0xFFFF9800).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isDarkMode
                                    ? const Color(0xFFFFB74D).withOpacity(0.3)
                                    : const Color(0xFFFF9800).withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.alarm_rounded,
                                  color: isDarkMode
                                      ? const Color(0xFFFFB74D)
                                      : const Color(0xFFFF9800),
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _formatReminderTime(note!.reminderTime),
                                  style: TextStyle(
                                    color: isDarkMode
                                        ? const Color(0xFFFFB74D)
                                        : const Color(0xFFFF9800),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (note?.isPinned == true)
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: isDarkMode
                                  ? const Color(0xFF64B5F6).withOpacity(0.15)
                                  : const Color(0xFF156FEE).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Icon(
                              Icons.push_pin_rounded,
                              color: isDarkMode
                                  ? const Color(0xFF64B5F6)
                                  : const Color(0xFF156FEE),
                              size: 16,
                            ),
                          ),
                      ],
                    ),
                    if (note?.description != null &&
                        note!.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        note!.description,
                        style: TextStyle(
                          color: isDarkMode
                              ? Colors.grey[400]
                              : const Color(0xFF8F8F8F),
                          fontSize: 13,
                          fontFamily: 'Gilroy-SemiBold',
                          fontWeight: FontWeight.w400,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.location_on,
                          color: isDarkMode
                              ? Colors.grey[400]
                              : const Color(0xFF475467),
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            note?.address != null && note!.address.isNotEmpty
                                ? note!.address
                                : 'No Location Selected',
                            style: TextStyle(
                              color: isDarkMode
                                  ? Colors.grey[400]
                                  : const Color(0xFF475467),
                              fontSize: 12,
                              fontFamily: 'Gilroy-SemiBold',
                              fontWeight: FontWeight.w400,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getPriorityColor(note?.label),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _getPriorityText(note?.label),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontFamily: 'Roboto',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
