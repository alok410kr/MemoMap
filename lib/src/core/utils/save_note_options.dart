import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:location/location.dart';
import 'package:memomap/src/domain/entities/note.dart';
import 'package:memomap/src/domain/entities/task.dart';
import 'package:memomap/src/presentation/providers/note_provider.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:logger/logger.dart';

class NoteUtils {
  static final Logger _logger = Logger();

  static void addNewTask(List<Task> tasks, StateSetter setState) {
    setState(() {
      tasks.add(Task(text: '', isCompleted: false));
    });
  }

  static String saveNote(
      BuildContext context,
      TextEditingController titleController,
      TextEditingController descriptionController,
      List<Task> tasks,
      Note? existingNote,
      String address,
      LocationData locationData) {
    try {
      final noteProvider = Provider.of<NoteProvider>(context, listen: false);

      if (titleController.text.isEmpty) {
        Fluttertoast.showToast(msg: 'Please enter a title');
        return '';
      }

      // Get fresh data from provider if note exists to preserve location updates
      double finalLatitude = locationData.latitude ?? 0.0;
      double finalLongitude = locationData.longitude ?? 0.0;
      String finalAddress = address;
      String? finalLabel = existingNote?.label;

      if (existingNote != null) {
        try {
          final freshNote = noteProvider.notes
              .firstWhere((n) => n.noteId == existingNote.noteId);
          // ALWAYS use the fresh location from provider - this is updated when user changes location
          finalLatitude = freshNote.latitude;
          finalLongitude = freshNote.longitude;
          finalAddress =
              freshNote.address.isNotEmpty ? freshNote.address : address;
          // Always preserve label from provider
          finalLabel = freshNote.label;
        } catch (e) {
          _logger.w('Could not find fresh note in provider: $e');
        }
      }

      // Generate unique ID for new notes
      final String noteId = existingNote?.noteId ??
          'note_${DateTime.now().millisecondsSinceEpoch}_${titleController.text.hashCode}';

      _logger.i('💾 SAVING NOTE');
      _logger.i('   🆔 Note ID: $noteId');
      _logger.i('   📝 Title: ${titleController.text}');
      _logger.i('   📮 Address: $finalAddress');
      _logger.i('   📍 Lat: $finalLatitude, Long: $finalLongitude');

      final note = Note(
        noteId: noteId,
        title: titleController.text,
        description: descriptionController.text,
        taskList: tasks,
        latitude: finalLatitude,
        longitude: finalLongitude,
        address: finalAddress,
        label: finalLabel ?? 'moderate',
        isPinned: existingNote?.isPinned ?? false,
        reminderTime: existingNote?.reminderTime ?? DateTime.now(),
        isSilent: existingNote?.isSilent ?? false,
        imagePaths: existingNote?.imagePaths ?? [], // Preserve image paths
      );

      String savedNoteId;
      if (existingNote == null) {
        savedNoteId = note.noteId;
        noteProvider.addNote(note);
        _logger.i('   ✅ New note added with ID: $savedNoteId');
      } else {
        int noteIndex = noteProvider.notes
            .indexWhere((n) => n.noteId == existingNote.noteId);
        if (noteIndex != -1) {
          noteProvider.updateNote(noteIndex, note);
          _logger.i('   ✅ Note updated at index: $noteIndex');
        }
        savedNoteId = note.noteId;
      }

      Fluttertoast.showToast(msg: 'Note saved successfully');
      return savedNoteId;
    } catch (e) {
      _logger.e('❌ Error saving note: $e');
      Fluttertoast.showToast(msg: 'Error saving note: $e');
      return '';
    }
  }

  static void _updateNoteField(
      BuildContext context, String noteId, Function(Note) updateFunction) {
    try {
      final noteProvider = Provider.of<NoteProvider>(context, listen: false);
      final noteIndex =
          noteProvider.notes.indexWhere((note) => note.noteId == noteId);
      if (noteIndex != -1) {
        final currentNote = noteProvider.notes[noteIndex];
        // Apply the update function to modify the note
        updateFunction(currentNote);
        // Create a new Note object to ensure proper state update
        final updatedNote = Note(
          noteId: currentNote.noteId,
          title: currentNote.title,
          description: currentNote.description,
          taskList: currentNote.taskList,
          latitude: currentNote.latitude,
          longitude: currentNote.longitude,
          address: currentNote.address,
          label: currentNote.label,
          isPinned: currentNote.isPinned,
          reminderTime: currentNote.reminderTime,
          isSilent: currentNote.isSilent,
          imagePaths: currentNote.imagePaths, // Preserve image paths
        );
        noteProvider.updateNote(noteIndex, updatedNote);
        _logger.i('Note updated successfully: ${updatedNote.noteId}');
      } else {
        _logger.e('Note not found: $noteId');
      }
    } catch (e) {
      _logger.e('Error updating note: $e');
    }
  }

  static void updateNoteLocation(BuildContext context, String noteId,
      String? address, LatLng? locationData) {
    if (noteId.isEmpty) {
      _logger.e('❌ Invalid noteId provided');
      return;
    }

    if (locationData == null) {
      _logger.e('❌ Location data is null');
      return;
    }

    _logger.i('📝 UPDATE NOTE LOCATION');
    _logger.i('   🆔 Note ID: $noteId');
    _logger.i(
        '   📍 Location: ${locationData.latitude}, ${locationData.longitude}');
    _logger.i('   📮 Address: $address');

    _updateNoteField(context, noteId, (note) {
      note.latitude = locationData.latitude;
      note.longitude = locationData.longitude;
      note.address = address ?? note.address;
      _logger.i(
          '   ✅ Note updated - Title: ${note.title}, Address: ${note.address}, Lat: ${note.latitude}, Long: ${note.longitude}');
    });
  }

  static void updateNotePriority(
      BuildContext context, String noteId, int priorityLevel) {
    _updateNoteField(context, noteId, (note) {
      switch (priorityLevel) {
        case 0:
          note.label = 'low';
          break;
        case 1:
          note.label = 'moderate';
          break;
        case 2:
          note.label = 'high';
          break;
      }
      _logger.i('Note priority updated: ${note.label}');
    });
  }
}
