import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/entities/note.dart';
import '../../../shared/services/location_service.dart';
import '../../../shared/services/notification_service.dart';
import '../../providers/note_provider.dart';
import 'custom_widgets/navBar.dart';
import 'custom_widgets/note_card.dart';
import 'custom_widgets/fab.dart';
import 'custom_widgets/topBarWidget.dart';
import 'map_page.dart';

enum TabItem {
  notes,
  map,
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late LocationService locationService;
  late NotificationService notificationService;
  TabItem _currentTab = TabItem.notes;

  void _selectTab(TabItem tabItem) {
    setState(() {
      _currentTab = tabItem;
    });
  }

  @override
  void initState() {
    super.initState();
    locationService = LocationService(context: context);
    notificationService = NotificationService();
    locationService.checkLocationPermission();
    locationService.configureNotificationOptions();
    locationService.startLocationUpdates();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: true,
      bottom: true,
      child: Scaffold(
        key: locationService.scaffoldKey,
        backgroundColor:
            isDarkMode ? const Color(0xFF0D1B2A) : const Color(0xFFF5F7FA),
        appBar: TopBar(scaffoldKey: locationService.scaffoldKey),
        body: _currentTab == TabItem.notes ? _buildNotesList() : MapPage(),
        drawer: NavDrawer(),
        floatingActionButton: CustomFloatingActionButton(),
        bottomNavigationBar: buildBottomNavigationBar(),
      ),
    );
  }

  Widget _buildNotesList() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Consumer<NoteProvider>(
      builder: (context, noteProvider, child) {
        final notes = noteProvider.notes;
        if (notes.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.note_add,
                  size: 64,
                  color: isDarkMode ? Colors.grey[600] : Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No notes yet',
                  style: TextStyle(
                    fontSize: 18,
                    color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap + to create your first note',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDarkMode ? Colors.grey[500] : Colors.grey[500],
                  ),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.only(top: 8),
          itemCount: notes.length,
          itemBuilder: (context, index) {
            final Note note = notes[index];
            return NoteTile(note: note);
          },
        );
      },
    );
  }

  ListView buildNotesList(List<Note> dummyNoteList) {
    return ListView.builder(
      itemCount: dummyNoteList.length,
      itemBuilder: (context, index) {
        final Note note = dummyNoteList[index];
        return NoteTile(note: note);
      },
    );
  }

  Widget buildBottomNavigationBar() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF0D1B2A) : Colors.white,
        border: Border(
          top: BorderSide(
            color:
                isDarkMode ? const Color(0xFF1B2838) : const Color(0xFFE4E7EC),
            width: 1,
          ),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: _currentTab.index,
        onTap: (index) => _selectTab(TabItem.values[index]),
        backgroundColor: isDarkMode ? const Color(0xFF0D1B2A) : Colors.white,
        selectedItemColor: const Color(0xFF156FEE),
        unselectedItemColor: isDarkMode ? Colors.grey[500] : Colors.grey[600],
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.note_outlined),
            activeIcon: Icon(Icons.note),
            label: 'Notes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            activeIcon: Icon(Icons.map),
            label: 'Map',
          ),
        ],
      ),
    );
  }
}
