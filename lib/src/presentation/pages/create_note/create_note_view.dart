import 'dart:io';
import 'package:flutter/material.dart';

import 'package:location/location.dart';

import 'package:memomap/src/domain/entities/note.dart';

import 'package:provider/provider.dart';

import 'package:share_plus/share_plus.dart';

import '../../../core/utils/save_note_options.dart';
import '../../../domain/entities/task.dart';
import '../../../shared/services/image_service.dart';
import '../../providers/note_provider.dart';
import 'custom_widgets/location_dialog.dart';

import 'custom_widgets/task_container.dart';

import 'custom_widgets/topBar.dart';

import 'custom_widgets/add_location_button.dart';

class CreateNoteScreen extends StatefulWidget {
  Note? note;

  String address = 'No Location Selected';

  CreateNoteScreen({super.key, this.note});

  @override
  _CreateNoteScreenState createState() => _CreateNoteScreenState();
}

class _CreateNoteScreenState extends State<CreateNoteScreen> {
  late TextEditingController titleController;

  late TextEditingController descriptionController;

  late List<Task> tasks;

  String newNoteId = '';

  bool isLoading = true; // Add isLoading state

  LocationData locationData =
      LocationData.fromMap({"latitude": 0.0, "longitude": 0.0});

  late LocationData noLocationData;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.note?.title);

    descriptionController =
        TextEditingController(text: widget.note?.description);

    tasks = widget.note?.taskList
            .map((task) => Task(text: task.text, isCompleted: task.isCompleted))
            .toList() ??
        [Task(text: '', isCompleted: false)];

    // Always ensure there's at least one empty task at the end for adding new tasks
    if (tasks.isEmpty || tasks.last.text.isNotEmpty) {
      tasks.add(Task(text: '', isCompleted: false));
    }

    // Initialize noLocationData early to prevent null reference
    noLocationData = LocationData.fromMap({"latitude": 0.0, "longitude": 0.0});

    if (widget.note?.address == null) {
      // _getCurrentLocation();
    }
  }

  // Future<void> _getCurrentLocation() async {

  //   LocationData? locationData;

  //   final location = Location();

  //   try {

  //     locationData = await location.getLocation();

  //     currentLocationData = locationData;

  //     final placemarks = await geocoding.placemarkFromCoordinates(

  //         locationData.latitude!, locationData.longitude!);

  //     String output = 'No results found.';

  //     if (placemarks.isNotEmpty) {

  //       output = placemarks[0].toString();

  //       setState(() {

  //         currentAddress = ' ${placemarks[0].street},  ${placemarks[0].subLocality} ' ?? '';

  //         isLoading = false; // Set isLoading to false when location data is fetched

  //       });

  //     }

  //   } catch (error) {

  //     print("Error getting location: $error");

  //     setState(() {

  //       isLoading = false; // Set isLoading to false even if there's an error

  //     });

  //   }

  // }

  @override
  Widget build(BuildContext context) {
    print('🔄 BUILD CREATE NOTE SCREEN');

    // Listen to provider changes to update UI when location is saved
    final noteProvider = Provider.of<NoteProvider>(context, listen: true);

    // Update widget state from provider - ALWAYS get fresh data
    if (widget.note != null) {
      try {
        final LocalNote = noteProvider.notes
            .firstWhere((note) => note.noteId == widget.note?.noteId);
        // Always update from provider to get latest location
        widget.address = LocalNote.address.isNotEmpty
            ? LocalNote.address
            : 'No Location Selected';
        locationData = LocationData.fromMap(
            {"latitude": LocalNote.latitude, "longitude": LocalNote.longitude});

        print('   📝 Existing Note Found');
        print('      🆔 ID: ${LocalNote.noteId}');
        print('      📮 Address: ${widget.address}');
        print(
            '      📍 Lat: ${LocalNote.latitude}, Long: ${LocalNote.longitude}');
      } catch (e) {
        print('   ❌ Note not found in provider: ${widget.note?.noteId}');
      }
    } else {
      if (newNoteId != '') {
        try {
          final foundNote =
              noteProvider.notes.firstWhere((note) => note.noteId == newNoteId);
          widget.note = foundNote;
          widget.address = foundNote.address.isNotEmpty
              ? foundNote.address
              : 'No Location Selected';
          locationData = LocationData.fromMap({
            "latitude": foundNote.latitude,
            "longitude": foundNote.longitude
          });

          print('   📝 New Note Found');
          print('      🆔 ID: $newNoteId');
          print('      📮 Address: ${widget.address}');
          print(
              '      📍 Lat: ${foundNote.latitude}, Long: ${foundNote.longitude}');
        } catch (e) {
          print('   ❌ New note not found: $newNoteId');
        }
      } else {
        noLocationData =
            LocationData.fromMap({"latitude": 0.0, "longitude": 0.0});
        print('   ℹ️ No note yet (creating new)');
      }
    }

    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return WillPopScope(
      onWillPop: () async {
        print('onWillPop');

        _saveNote();

        return true;
      },
      child: SafeArea(
        top: true,
        bottom: false,
        child: Scaffold(
          backgroundColor:
              isDarkMode ? const Color(0xFF0D1B2A) : const Color(0xFFF5F7FA),
          appBar: TopBar(
              titleController,
              descriptionController,
              tasks,
              widget.note,
              widget.address, // Always use the updated address from provider
              locationData), // Always use the updated locationData from provider
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      child: Column(
                        children: [
                          TextField(
                            controller: titleController,
                            onChanged: (text) {},
                            onEditingComplete: () {
                              setState(() {
                                if (widget.note == null) {
                                  newNoteId == ''
                                      ? newNoteId = _saveNote()
                                      : null;
                                } else {
                                  _saveNote();
                                }
                              });
                            },
                            decoration: InputDecoration(
                              hintText: 'Note title',
                              hintStyle: TextStyle(
                                color: isDarkMode
                                    ? Colors.grey[500]
                                    : Colors.grey[400],
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                              ),
                              focusedBorder: const UnderlineInputBorder(
                                borderSide: BorderSide(
                                    color: Color(0xFF156FEE), width: 2),
                              ),
                              enabledBorder: UnderlineInputBorder(
                                borderSide: BorderSide(
                                    color: isDarkMode
                                        ? const Color(0xFF2D3F50)
                                        : Colors.grey[300]!),
                              ),
                            ),
                            style: TextStyle(
                              color: isDarkMode
                                  ? Colors.white
                                  : const Color(0xFF1A1A2E),
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.left,
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: descriptionController,
                            onChanged: (text) {},
                            onEditingComplete: () {
                              setState(() {
                                if (widget.note == null) {
                                  newNoteId == ''
                                      ? newNoteId = _saveNote()
                                      : null;
                                } else {
                                  _saveNote();
                                }
                              });
                            },
                            decoration: InputDecoration(
                              hintText: 'Add a description...',
                              hintStyle: TextStyle(
                                color: isDarkMode
                                    ? Colors.grey[500]
                                    : Colors.grey[400],
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                              ),
                              border: InputBorder.none,
                            ),
                            style: TextStyle(
                              color: isDarkMode
                                  ? Colors.grey[300]
                                  : Colors.grey[700],
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              height: 1.5,
                            ),
                            maxLines: 3,
                          ),
                        ],
                      ),
                    ),
                    // Photos Section
                    if (widget.note != null &&
                        widget.note!.imagePaths.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 4,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF156FEE),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Photos',
                                  style: TextStyle(
                                    color: isDarkMode
                                        ? Colors.white
                                        : Colors.grey[800],
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Spacer(),
                                Text(
                                  '${widget.note!.imagePaths.length}',
                                  style: TextStyle(
                                    color: isDarkMode
                                        ? Colors.grey[400]
                                        : Colors.grey[500],
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12),
                            SizedBox(
                              height: 140,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: widget.note!.imagePaths.length,
                                itemBuilder: (context, index) {
                                  return Padding(
                                    padding: EdgeInsets.only(right: 12),
                                    child: GestureDetector(
                                      onTap: () {
                                        // Show full screen image
                                        _showFullScreenImage(context,
                                            widget.note!.imagePaths[index]);
                                      },
                                      child: Stack(
                                        children: [
                                          Hero(
                                            tag:
                                                'image_${widget.note!.imagePaths[index]}',
                                            child: Container(
                                              width: 140,
                                              height: 140,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black
                                                        .withOpacity(0.1),
                                                    blurRadius: 8,
                                                    offset: Offset(0, 2),
                                                  ),
                                                ],
                                              ),
                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                child: Image.file(
                                                  File(widget
                                                      .note!.imagePaths[index]),
                                                  width: 140,
                                                  height: 140,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error,
                                                      stackTrace) {
                                                    return Container(
                                                      color: Colors.grey[300],
                                                      child: Icon(
                                                        Icons.broken_image,
                                                        color: Colors.grey[600],
                                                        size: 40,
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            top: 6,
                                            right: 6,
                                            child: GestureDetector(
                                              onTap: () async {
                                                // Show confirmation dialog
                                                final confirm =
                                                    await showDialog<bool>(
                                                  context: context,
                                                  builder: (context) =>
                                                      AlertDialog(
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              16),
                                                    ),
                                                    title:
                                                        Text('Delete Photo?'),
                                                    content: Text(
                                                        'This action cannot be undone.'),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                                context, false),
                                                        child: Text('Cancel'),
                                                      ),
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                                context, true),
                                                        style: TextButton
                                                            .styleFrom(
                                                          foregroundColor:
                                                              Colors.red,
                                                        ),
                                                        child: Text('Delete'),
                                                      ),
                                                    ],
                                                  ),
                                                );

                                                if (confirm == true) {
                                                  // Delete image
                                                  final imageService =
                                                      ImageService();
                                                  await imageService
                                                      .deleteImage(widget.note!
                                                          .imagePaths[index]);

                                                  setState(() {
                                                    widget.note!.imagePaths
                                                        .removeAt(index);
                                                    _saveNote();
                                                  });

                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    SnackBar(
                                                      content: Row(
                                                        children: [
                                                          Icon(
                                                              Icons
                                                                  .check_circle,
                                                              color:
                                                                  Colors.white),
                                                          SizedBox(width: 12),
                                                          Text('Photo deleted'),
                                                        ],
                                                      ),
                                                      backgroundColor:
                                                          Colors.red,
                                                      behavior: SnackBarBehavior
                                                          .floating,
                                                      shape:
                                                          RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                      ),
                                                    ),
                                                  );
                                                }
                                              },
                                              child: Container(
                                                padding: EdgeInsets.all(6),
                                                decoration: BoxDecoration(
                                                  color: Colors.black
                                                      .withOpacity(0.6),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Icon(
                                                  Icons.close,
                                                  color: Colors.white,
                                                  size: 18,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    // Tasks Section
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      child: Row(
                        children: [
                          Container(
                            width: 4,
                            height: 20,
                            decoration: BoxDecoration(
                              color: const Color(0xFF156FEE),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Tasks',
                            style: TextStyle(
                              color:
                                  isDarkMode ? Colors.white : Colors.grey[800],
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          return TaskContainer(
                            task: tasks[index],
                            onTextChanged: (text) {
                              setState(() {
                                tasks[index] =
                                    Task(text: text, isCompleted: false);

                                // Auto-add an empty task when the user enters something in the last task
                                if (text.isNotEmpty &&
                                    index == tasks.length - 1) {
                                  // Add new task immediately
                                  tasks.add(Task(text: '', isCompleted: false));
                                }
                              });
                            },
                            titleController: titleController,
                            descriptionController: descriptionController,
                            tasks: tasks,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              // Location button at the bottom (not overlaying)
              InkWell(
                onTap: () async {
                  print('🔵 LOCATION BUTTON TAPPED');

                  setState(() {
                    if (widget.note == null) {
                      print('   📝 Creating new note first');
                      newNoteId = _saveNote();

                      try {
                        widget.note = noteProvider.notes
                            .firstWhere((note) => note.noteId == newNoteId);
                        print('   ✅ New note created with ID: $newNoteId');
                      } catch (e) {
                        print('   ❌ Error finding new note: $e');
                      }
                    } else {
                      print(
                          '   💾 Saving existing note: ${widget.note?.noteId}');
                      _saveNote();
                    }
                  });

                  print('   🗺️ Opening location bottom sheet');
                  final result = await showModalBottomSheet(
                    context: context,
                    builder: (context) => LocationBottomSheet(
                      note: widget.note,
                      address: widget.address,
                    ),
                  );

                  print(
                      '   🔙 Location bottom sheet closed with result: $result');

                  // After bottom sheet closes, refresh the UI to show updated location
                  if (result == true && mounted) {
                    print('   🔄 Refreshing UI to show updated location');
                    setState(() {
                      // This will trigger a rebuild and fetch fresh data from provider
                    });
                  }
                },
                child: LocationButton(
                  address: widget.address,
                  note: widget.note,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addNewTask() {
    NoteUtils.addNewTask(tasks, setState);
  }

  String _saveNote() {
    print('calling save note process');

    // Get the latest note data from provider if available
    final noteProvider = Provider.of<NoteProvider>(context, listen: false);
    String currentAddress = widget.address;
    LocationData currentLocationData = locationData;

    if (widget.note != null) {
      try {
        final freshNote = noteProvider.notes
            .firstWhere((note) => note.noteId == widget.note?.noteId);
        currentAddress = freshNote.address.isNotEmpty
            ? freshNote.address
            : 'No Location Selected';
        currentLocationData = LocationData.fromMap(
            {"latitude": freshNote.latitude, "longitude": freshNote.longitude});

        print(
            'Fresh note data - Address: $currentAddress, Lat: ${freshNote.latitude}, Long: ${freshNote.longitude}');
      } catch (e) {
        print('Could not find fresh note data: $e');
      }
    } else if (newNoteId.isNotEmpty) {
      try {
        final freshNote =
            noteProvider.notes.firstWhere((note) => note.noteId == newNoteId);
        currentAddress = freshNote.address.isNotEmpty
            ? freshNote.address
            : 'No Location Selected';
        currentLocationData = LocationData.fromMap(
            {"latitude": freshNote.latitude, "longitude": freshNote.longitude});

        print(
            'Fresh new note data - Address: $currentAddress, Lat: ${freshNote.latitude}, Long: ${freshNote.longitude}');
      } catch (e) {
        print('Could not find new note data: $e');
      }
    }

    print(
        'Saving with location: ${currentLocationData.latitude}, ${currentLocationData.longitude}');
    print('Saving with address: $currentAddress');

    // Filter out empty tasks before saving
    final nonEmptyTasks =
        tasks.where((task) => task.text.trim().isNotEmpty).toList();

    return NoteUtils.saveNote(
        context,
        titleController,
        descriptionController,
        nonEmptyTasks, // Save only non-empty tasks
        widget.note,
        currentAddress.isEmpty ? 'No Location Selected' : currentAddress,
        currentLocationData);
  }

  void _shareNote() {
    final noteContent = _buildNoteContent(
        titleController.text, descriptionController.text, tasks);

    Share.share(noteContent);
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

  void _showFullScreenImage(BuildContext context, String imagePath) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Center(
            child: Hero(
              tag: 'image_$imagePath',
              child: InteractiveViewer(
                child: Image.file(
                  File(imagePath),
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
