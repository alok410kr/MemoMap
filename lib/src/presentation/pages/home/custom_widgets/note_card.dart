import 'package:flutter/material.dart';
import 'package:mapit/src/domain/entities/note.dart';
import 'package:provider/provider.dart';
import '../../../providers/note_provider.dart';
import '../../create_note/create_note_view.dart';

class NoteTile extends StatelessWidget {
  final Note? note;

  const NoteTile({super.key, this.note});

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
    print('🏠 NOTE CARD - Title: ${note?.title}, Address: ${note?.address}, Lat: ${note?.latitude}, Long: ${note?.longitude}');
    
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
        final noteIndex = noteProvider.notes.indexWhere((n) => n.noteId == note!.noteId);
        if (noteIndex != -1) {
          noteProvider.deleteNote(noteIndex);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Note deleted'),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: GestureDetector(
        onTap: () {
          print('🔵 OPENING NOTE - ID: ${note?.noteId}, Address: ${note?.address}');
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CreateNoteScreen(note: note),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(width: 1, color: const Color(0xFFE4E7EC)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0C000000),
                  blurRadius: 13.40,
                  offset: Offset(0, 4),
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
                        style: const TextStyle(
                          color: Color(0xFF156FEE),
                          fontSize: 20,
                          fontFamily: 'Gilroy-SemiBold',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (note?.isPinned == true)
                      const Icon(
                        Icons.push_pin,
                        color: Color(0xFF156FEE),
                        size: 20,
                      ),
                  ],
                ),
                if (note?.description != null &&
                    note!.description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    note!.description,
                    style: const TextStyle(
                      color: Color(0xFF8F8F8F),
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
                    const Icon(
                      Icons.location_on,
                      color: Color(0xFF475467),
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        note?.address != null && note!.address.isNotEmpty
                            ? note!.address
                            : 'No Location Selected',
                        style: const TextStyle(
                          color: Color(0xFF475467),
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
                      padding:
                          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getPriorityColor(note?.label),
                        borderRadius: BorderRadius.circular(4),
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
          ),
        ),
      ),
    );
  }
}
