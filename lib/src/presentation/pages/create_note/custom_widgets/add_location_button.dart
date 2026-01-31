import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../domain/entities/note.dart';
import '../../../providers/note_provider.dart';

class LocationButton extends StatelessWidget {
  final String? address;
  final Note? note;

  const LocationButton({super.key, this.address, this.note});

  @override
  Widget build(BuildContext context) {
    return Consumer<NoteProvider>(
      builder: (context, noteProvider, child) {
        // Get fresh address from provider if note exists
        String displayAddress = address ?? 'No Location Selected';
        String? displayLabel = note?.label;

        if (note != null) {
          try {
            final freshNote =
                noteProvider.notes.firstWhere((n) => n.noteId == note!.noteId);
            displayAddress = freshNote.address.isNotEmpty
                ? freshNote.address
                : 'No Location Selected';
            displayLabel = freshNote.label;
          } catch (e) {
            // Note not found in provider, use passed values
          }
        }

        final bool hasAddress = displayAddress.isNotEmpty &&
            displayAddress != 'No Location Selected';

        final isDarkMode = Theme.of(context).brightness == Brightness.dark;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: isDarkMode ? const Color(0xFF1B2838) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            border: Border(
              top: BorderSide(
                color: isDarkMode
                    ? const Color(0xFF2D3F50)
                    : const Color(0xFFE4E7EC),
                width: 1,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: isDarkMode
                    ? Colors.black.withOpacity(0.3)
                    : Colors.black.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF156FEE), Color(0xFF1E88E5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              if (!hasAddress)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add Location',
                        style: TextStyle(
                          color: isDarkMode ? Colors.white : Colors.grey[800],
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tap to set reminder location',
                        style: TextStyle(
                          color:
                              isDarkMode ? Colors.grey[400] : Colors.grey[500],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayAddress,
                        style: TextStyle(
                          color: isDarkMode ? Colors.white : Colors.grey[800],
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tap to change location',
                        style: TextStyle(
                          color:
                              isDarkMode ? Colors.grey[400] : Colors.grey[500],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(width: 8),
              if (displayLabel != null && displayLabel.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getLabelColor(displayLabel),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _formatLabel(displayLabel),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: isDarkMode ? Colors.grey[500] : Colors.grey[400],
                size: 24,
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getLabelColor(String label) {
    switch (label.toLowerCase()) {
      case 'low':
        return const Color(0xFF4CAF50);
      case 'moderate':
        return const Color(0xFFFFA726);
      case 'high':
        return const Color(0xFFEF5350);
      default:
        return const Color(0xFF156FEE);
    }
  }

  String _formatLabel(String label) {
    return label[0].toUpperCase() + label.substring(1).toLowerCase();
  }
}
