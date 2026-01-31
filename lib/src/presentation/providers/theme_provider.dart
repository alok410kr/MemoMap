import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  
  bool get isDarkMode => _isDarkMode;
  
  ThemeProvider() {
    _loadThemePreference();
  }
  
  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('isDarkMode') ?? false;
    print('🎨 Theme loaded: ${_isDarkMode ? "Dark" : "Light"}');
    notifyListeners();
  }
  
  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', _isDarkMode);
    print('🎨 Theme toggled to: ${_isDarkMode ? "Dark" : "Light"}');
    notifyListeners();
  }
  
  ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: const Color(0xFF156FEE),
    scaffoldBackgroundColor: const Color(0xFFF5F7FA),
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF156FEE),
      secondary: Color(0xFF4A90E2),
      surface: Colors.white,
      background: Color(0xFFF5F7FA),
      error: Color(0xFFE74C3C),
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Color(0xFF1A1A2E),
      onBackground: Color(0xFF1A1A2E),
      onError: Colors.white,
    ),
    cardTheme: CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      backgroundColor: Colors.white,
      foregroundColor: Color(0xFF1A1A2E),
      centerTitle: true,
      iconTheme: IconThemeData(color: Color(0xFF1A1A2E)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Color(0xFF156FEE),
      foregroundColor: Colors.white,
      elevation: 4,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.grey[50],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[200]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF156FEE), width: 2),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: Color(0xFF156FEE),
      unselectedItemColor: Colors.grey,
      elevation: 8,
      type: BottomNavigationBarType.fixed,
    ),
    drawerTheme: const DrawerThemeData(
      backgroundColor: Colors.white,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(color: Color(0xFF1A1A2E)),
      displayMedium: TextStyle(color: Color(0xFF1A1A2E)),
      displaySmall: TextStyle(color: Color(0xFF1A1A2E)),
      headlineLarge: TextStyle(color: Color(0xFF1A1A2E)),
      headlineMedium: TextStyle(color: Color(0xFF1A1A2E)),
      headlineSmall: TextStyle(color: Color(0xFF1A1A2E)),
      titleLarge: TextStyle(color: Color(0xFF1A1A2E)),
      titleMedium: TextStyle(color: Color(0xFF1A1A2E)),
      titleSmall: TextStyle(color: Color(0xFF1A1A2E)),
      bodyLarge: TextStyle(color: Color(0xFF1A1A2E)),
      bodyMedium: TextStyle(color: Color(0xFF1A1A2E)),
      bodySmall: TextStyle(color: Color(0xFF666666)),
      labelLarge: TextStyle(color: Color(0xFF1A1A2E)),
      labelMedium: TextStyle(color: Color(0xFF1A1A2E)),
      labelSmall: TextStyle(color: Color(0xFF666666)),
    ),
  );
  
  ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: const Color(0xFF4A90E2),
    scaffoldBackgroundColor: const Color(0xFF0D1117),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF4A90E2),
      secondary: Color(0xFF64B5F6),
      surface: Color(0xFF161B22),
      background: Color(0xFF0D1117),
      error: Color(0xFFFF6B6B),
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Color(0xFFC9D1D9),
      onBackground: Color(0xFFC9D1D9),
      onError: Colors.white,
    ),
    cardTheme: CardThemeData(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: const Color(0xFF161B22),
    ),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      backgroundColor: Color(0xFF161B22),
      foregroundColor: Color(0xFFC9D1D9),
      centerTitle: true,
      iconTheme: IconThemeData(color: Color(0xFFC9D1D9)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Color(0xFF4A90E2),
      foregroundColor: Colors.white,
      elevation: 4,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF0D1117),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF30363D)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF30363D)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF4A90E2), width: 2),
      ),
      hintStyle: const TextStyle(color: Color(0xFF8B949E)),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xFF161B22),
      selectedItemColor: Color(0xFF4A90E2),
      unselectedItemColor: Color(0xFF8B949E),
      elevation: 8,
      type: BottomNavigationBarType.fixed,
    ),
    drawerTheme: const DrawerThemeData(
      backgroundColor: Color(0xFF161B22),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: const Color(0xFF161B22),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    dividerColor: const Color(0xFF30363D),
    textTheme: const TextTheme(
      displayLarge: TextStyle(color: Color(0xFFC9D1D9)),
      displayMedium: TextStyle(color: Color(0xFFC9D1D9)),
      displaySmall: TextStyle(color: Color(0xFFC9D1D9)),
      headlineLarge: TextStyle(color: Color(0xFFC9D1D9)),
      headlineMedium: TextStyle(color: Color(0xFFC9D1D9)),
      headlineSmall: TextStyle(color: Color(0xFFC9D1D9)),
      titleLarge: TextStyle(color: Color(0xFFC9D1D9)),
      titleMedium: TextStyle(color: Color(0xFFC9D1D9)),
      titleSmall: TextStyle(color: Color(0xFFC9D1D9)),
      bodyLarge: TextStyle(color: Color(0xFFC9D1D9)),
      bodyMedium: TextStyle(color: Color(0xFFC9D1D9)),
      bodySmall: TextStyle(color: Color(0xFF8B949E)),
      labelLarge: TextStyle(color: Color(0xFFC9D1D9)),
      labelMedium: TextStyle(color: Color(0xFFC9D1D9)),
      labelSmall: TextStyle(color: Color(0xFF8B949E)),
    ),
    iconTheme: const IconThemeData(color: Color(0xFFC9D1D9)),
  );
}
