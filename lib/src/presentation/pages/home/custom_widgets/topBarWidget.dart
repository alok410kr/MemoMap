import 'package:flutter/material.dart';
import '../../../../domain/entities/note.dart';
import '../../../providers/note_provider.dart';
import '../../create_note/create_note_view.dart';

class TopBar extends StatelessWidget implements PreferredSizeWidget {
  final GlobalKey<ScaffoldState> _scaffoldKey;
  final NoteProvider noteProvider = NoteProvider();

  TopBar({super.key, required GlobalKey<ScaffoldState> scaffoldKey})
      : _scaffoldKey = scaffoldKey;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(
              Icons.menu,
              color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
            ),
            onPressed: () {
              _scaffoldKey.currentState?.openDrawer();
            },
          ),
          Expanded(
            child: Container(
              height: 24,
              child: Center(
                child: Text(
                  'MemoMap',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.search,
              color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
            ),
            onPressed: () {
              showSearch(
                  context: context,
                  delegate: SearchDelegateExample(noteProvider: noteProvider));
            },
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(56.0);
}

class SearchDelegateExample extends SearchDelegate<String> {
  final NoteProvider noteProvider;

  SearchDelegateExample({required this.noteProvider});

  @override
  ThemeData appBarTheme(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return theme.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: isDarkMode ? const Color(0xFF0D1B2A) : Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(
          color: isDarkMode ? Colors.grey[300] : Colors.black87,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: TextStyle(
          color: isDarkMode ? Colors.grey[500] : Colors.grey,
        ),
        border: InputBorder.none,
      ),
      scaffoldBackgroundColor:
          isDarkMode ? const Color(0xFF0D1B2A) : Colors.white,
      textTheme: theme.textTheme.copyWith(
        titleLarge: TextStyle(
          color: isDarkMode ? Colors.white : Colors.black87,
          fontSize: 18,
        ),
      ),
    );
  }

  @override
  List<Widget> buildActions(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return [
      IconButton(
        icon: Icon(
          Icons.clear,
          color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
        ),
        onPressed: () => query = '',
      )
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      icon: Icon(
        Icons.arrow_back,
        color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
      ),
      onPressed: () => Navigator.pop(context),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults(context, query);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults(context, query);
  }

  Widget _buildSearchResults(BuildContext context, String query) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    List<Note> filteredNotes = noteProvider.notes
        .where((note) =>
            note.title.toLowerCase().contains(query.toLowerCase()) ||
            note.description.toLowerCase().contains(query.toLowerCase()))
        .toList();

    if (filteredNotes.isEmpty) {
      return Container(
        color: isDarkMode ? const Color(0xFF0D1B2A) : Colors.white,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.search_off,
                size: 64,
                color: isDarkMode ? Colors.grey[600] : Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                query.isEmpty ? 'Search for notes' : 'No notes found',
                style: TextStyle(
                  color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  fontSize: 16,
                ),
              ),
              if (query.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    'Type to search by title or description',
                    style: TextStyle(
                      color: isDarkMode ? Colors.grey[600] : Colors.grey[400],
                      fontSize: 14,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return Container(
      color: isDarkMode ? const Color(0xFF0D1B2A) : Colors.white,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: filteredNotes.length,
        itemBuilder: (context, index) {
          final note = filteredNotes[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            elevation: isDarkMode ? 4 : 2,
            color: isDarkMode ? const Color(0xFF1B2838) : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color:
                    isDarkMode ? const Color(0xFF2D3F50) : Colors.transparent,
                width: 1,
              ),
            ),
            child: InkWell(
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CreateNoteScreen(note: note),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (note.isPinned)
                          Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: Icon(
                              Icons.push_pin,
                              size: 16,
                              color: isDarkMode
                                  ? const Color(0xFF64B5F6)
                                  : const Color(0xFF156FEE),
                            ),
                          ),
                        Expanded(
                          child: Text(
                            note.title.isEmpty ? 'Untitled' : note.title,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: isDarkMode
                                  ? const Color(0xFF64B5F6)
                                  : const Color(0xFF156FEE),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (note.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        note.description,
                        style: TextStyle(
                          fontSize: 14,
                          color:
                              isDarkMode ? Colors.grey[400] : Colors.grey[600],
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (note.address.isNotEmpty &&
                        note.address != 'No Location Selected') ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 14,
                            color: isDarkMode
                                ? Colors.grey[500]
                                : Colors.grey[500],
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              note.address,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDarkMode
                                    ? Colors.grey[500]
                                    : Colors.grey[500],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
