import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/note.dart';
import '../../domain/entities/task.dart';
import '../pages/home/home_view.dart';

class NoteProvider extends ChangeNotifier {
  List<Note> _notes = [];

  List<Note> _filteredNotes = [];

  String? _currentUserId;

  // Get user-specific notes key
  String get _notesKey {
    final userId =
        _currentUserId ?? FirebaseAuth.instance.currentUser?.uid ?? 'local';
    return 'notes_$userId';
  }

  NoteProvider() {
    _initializeWithUser();
  }

  // Initialize with current user
  void _initializeWithUser() {
    final user = FirebaseAuth.instance.currentUser;
    _currentUserId = user?.uid;
    _loadNotes();

    // Listen for auth state changes
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user?.uid != _currentUserId) {
        print('🔄 User changed: ${user?.email ?? 'logged out'}');
        _currentUserId = user?.uid;
        _loadNotes();
      }
    });
  }

  // Call this when user logs in/out to reload notes
  void refreshForUser() {
    final user = FirebaseAuth.instance.currentUser;
    _currentUserId = user?.uid;
    print('🔄 Refreshing notes for user: ${user?.email ?? 'local'}');
    _loadNotes();
  }

  List<Note> get notes => _notes;
  List<Note> get filteredNotes => _filteredNotes;

  void addNote(Note note) {
    _notes.add(note);
    _saveNotes();
    notifyListeners();
  }

  void updateNote(int index, Note updatedNote) {
    _notes[index] = updatedNote;
    _saveNotes();
    notifyListeners();
  }

  void deleteNote(int index) {
    _notes.removeAt(index);
    _saveNotes();
    notifyListeners();
  }

  void _saveNotes() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String notesJson = jsonEncode(_notes.map((note) => note.toJson()).toList());
    await prefs.setString(_notesKey, notesJson);
    print('💾 Saved ${_notes.length} notes to key: $_notesKey');
  }

  void _loadNotes() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? notesJson = prefs.getString(_notesKey);
    print('📂 Loading notes from key: $_notesKey');
    if (notesJson != null) {
      Iterable decoded = jsonDecode(notesJson);
      _notes = decoded.map((json) => Note.fromJson(json)).toList();
      print('📝 Loaded ${_notes.length} notes');
    } else {
      _notes = [];
      print('📝 No notes found for this user');
    }
    notifyListeners();
  }

  void saveTasks(Note note, List<Task> tasks) {
    int index = _notes.indexOf(note);

    if (index != -1) {
      _notes[index] = Note(
        noteId: note.noteId,
        title: note.title,
        description: note.description,
        taskList: tasks,
        latitude: note.latitude,
        longitude: note.longitude,
        address: note.address,
        label: note.label,
        isPinned: note.isPinned,
        reminderTime: note.reminderTime,
        isSilent: note.isSilent,
        imagePaths: note.imagePaths, // Preserve image paths
      );
      _saveNotes();
      notifyListeners();
    }
  }

  void searchNotes(String searchText) {
    if (searchText.isEmpty) {
      _filteredNotes = List.from(_notes);
    } else {
      _filteredNotes = _notes.where((note) {
        return note.title.toLowerCase().contains(searchText.toLowerCase()) ||
            note.description.toLowerCase().contains(searchText.toLowerCase()) ||
            note.taskList.any((task) =>
                task.text.toLowerCase().contains(searchText.toLowerCase()));
      }).toList();
    }
    notifyListeners();
  }

  void deleteNoteById(String noteId) {
    print('Deleting note with ID: $noteId');
    int index = _notes.indexWhere((note) => note.noteId == noteId);
    if (index != -1) {
      _notes.removeAt(index);
      _saveNotes();
      notifyListeners();
    }
  }

  void deleteNoteAndNavigate(BuildContext context, String noteId) {
    deleteNoteById(noteId);

    Navigator.of(context).pop();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HomeScreen(),
      ),
    );
  }
}
