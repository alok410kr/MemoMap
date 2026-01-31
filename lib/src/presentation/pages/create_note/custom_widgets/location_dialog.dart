import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:memomap/src/domain/entities/note.dart';
import 'package:memomap/src/presentation/pages/add_location/add_location_view.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/utils/save_note_options.dart';
import '../../../../domain/entities/priority.dart';
import '../../../providers/note_provider.dart';
import '../../../providers/settings_provider.dart';

class LocationBottomSheet extends StatefulWidget {
  final Note? note;
  final String address;

  const LocationBottomSheet(
      {super.key, this.note, this.address = 'No Location Selected'});

  @override
  _LocationBottomSheetState createState() => _LocationBottomSheetState();
}

class _LocationBottomSheetState extends State<LocationBottomSheet> {
  double _priorityValue = 1;
  late String _currentAddress;

  @override
  void initState() {
    super.initState();
    _currentAddress = widget.address;
  }

  @override
  Widget build(BuildContext context) {
    final noteProvider = Provider.of<NoteProvider>(context, listen: true);
    final settingsProvider =
        Provider.of<AppSettingsProvider>(context, listen: false);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    double radius = 500; // Default radius

    Note? localNote;
    if (widget.note != null) {
      try {
        localNote = noteProvider.notes
            .firstWhere((note) => note.noteId == widget.note?.noteId);
        _currentAddress = localNote.address;
      } catch (e) {
        // Note not found, use default
      }
    }

    // Safely get priority value
    final String? label = localNote?.label ?? widget.note?.label;
    switch (label) {
      case 'low':
        _priorityValue = 0;
        try {
          radius = settingsProvider.priorityDistances
              .firstWhere((pd) => pd.priority == Priority.low)
              .distance;
        } catch (e) {
          radius = 100;
        }
        break;
      case 'moderate':
        _priorityValue = 1;
        try {
          radius = settingsProvider.priorityDistances
              .firstWhere((pd) => pd.priority == Priority.moderate)
              .distance;
        } catch (e) {
          radius = 500;
        }
        break;
      case 'high':
        _priorityValue = 2;
        try {
          radius = settingsProvider.priorityDistances
              .firstWhere((pd) => pd.priority == Priority.high)
              .distance;
        } catch (e) {
          radius = 1000;
        }
        break;
      default:
        _priorityValue = 1;
        radius = 500;
    }

    final bool hasLocation =
        _currentAddress != 'No Location Selected' && _currentAddress.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1B2838) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF156FEE), Color(0xFF1E88E5)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.location_on_rounded,
                    color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.note != null ? 'Note Location' : 'Add Location',
                  style: TextStyle(
                    color: isDarkMode ? Colors.white : const Color(0xFF1A1A2E),
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Location Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: hasLocation
                  ? const LinearGradient(
                      colors: [Color(0xFF156FEE), Color(0xFF1E88E5)])
                  : (isDarkMode
                      ? LinearGradient(colors: [
                          const Color(0xFF2D3F50),
                          const Color(0xFF3D4F60)
                        ])
                      : LinearGradient(
                          colors: [Colors.grey[200]!, Colors.grey[300]!])),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    hasLocation ? Icons.place : Icons.add_location_alt_outlined,
                    color: hasLocation
                        ? Colors.white
                        : (isDarkMode ? Colors.grey[400] : Colors.grey[600]),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _currentAddress,
                    style: TextStyle(
                      color: hasLocation
                          ? Colors.white
                          : (isDarkMode ? Colors.grey[400] : Colors.grey[600]),
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Change Location Button
          InkWell(
            onTap: () async {
              print('🗺️ LOCATION DIALOG - Change Location Tapped');
              print('   🆔 Note ID: ${widget.note?.noteId}');

              if (widget.note != null) {
                print('   ✅ Note exists, opening map screen');

                // Navigate to map screen WITHOUT closing the bottom sheet yet
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MapScreen(
                      NoteId: widget.note?.noteId ?? '',
                      onLocationSelected: (LatLng location) {},
                    ),
                  ),
                );

                print('   🔙 Returned from map screen');

                // After returning from map, close the bottom sheet
                // This will trigger the parent CreateNoteScreen to rebuild with fresh data
                if (mounted) {
                  print('   ✅ Closing location dialog with result=true');
                  Navigator.pop(context,
                      true); // Pass true to indicate location was updated
                }
              } else {
                print('   ❌ No note exists, showing error');
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                        'Please save the note first by entering a title'),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    backgroundColor: const Color(0xFF1A1A2E),
                  ),
                );
              }
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF156FEE), width: 1.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.edit_location_alt_outlined,
                      color: Color(0xFF156FEE), size: 20),
                  const SizedBox(width: 8),
                  Text(
                    hasLocation ? 'Change Location' : 'Select Location on Map',
                    style: const TextStyle(
                      color: Color(0xFF156FEE),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Priority Section
          Text(
            'Priority Level',
            style: TextStyle(
              color: isDarkMode ? Colors.white : const Color(0xFF1A1A2E),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildPriorityChip('Low', 0, const Color(0xFF4CAF50), isDarkMode),
              const SizedBox(width: 8),
              _buildPriorityChip(
                  'Medium', 1, const Color(0xFFFFA726), isDarkMode),
              const SizedBox(width: 8),
              _buildPriorityChip(
                  'Urgent', 2, const Color(0xFFEF5350), isDarkMode),
            ],
          ),
          const SizedBox(height: 20),

          // Radius Info
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDarkMode ? const Color(0xFF2D3F50) : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.radar,
                    color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                    size: 20),
                const SizedBox(width: 10),
                Text(
                  'Remind within ${radius.round()} meters of location',
                  style: TextStyle(
                    color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildPriorityChip(
      String label, int value, Color color, bool isDarkMode) {
    final isSelected = _priorityValue == value;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _priorityValue = value.toDouble();
          });
          if (widget.note != null) {
            NoteUtils.updateNotePriority(context, widget.note!.noteId, value);
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? color
                : (isDarkMode ? const Color(0xFF2D3F50) : Colors.grey[100]),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected
                  ? color
                  : (isDarkMode ? const Color(0xFF3D4F60) : Colors.grey[300]!),
              width: 1.5,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? Colors.white
                    : (isDarkMode ? Colors.grey[300] : Colors.grey[700]),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<String> _getAddress(LatLng location) async {
    List<Placemark> placemarks =
        await placemarkFromCoordinates(location.latitude, location.longitude);
    return placemarks[0].street.toString();
  }
}
