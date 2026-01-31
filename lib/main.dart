import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';

import 'package:provider/provider.dart';
import 'package:quick_actions/quick_actions.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

import 'src/presentation/pages/authentication/google_sign_in_view.dart';
import 'src/presentation/pages/create_note/create_note_view.dart';
import 'src/presentation/providers/note_provider.dart';
import 'src/presentation/providers/settings_provider.dart';
import 'src/presentation/providers/user_provider.dart';
import 'src/presentation/providers/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settingsProvider = AppSettingsProvider();
  await settingsProvider.loadSettings();
  initPlatformState();
  createShortcut();
  handleShortcut();

  // Stop any existing background service to remove persistent notification
  final service = FlutterBackgroundService();
  if (await service.isRunning()) {
    service.invoke('stopService');
  }

  await AwesomeNotifications().initialize(
    null,
    [
      NotificationChannel(
        channelKey: 'geofence_channel',
        channelName: 'Location Reminders',
        channelDescription: 'Notifications for location-based reminders',
        defaultColor: Colors.green,
        ledColor: Colors.green,
        playSound: true,
        enableVibration: true,
        importance: NotificationImportance.High,
      ),
      NotificationChannel(
        channelKey: 'reminder_channel',
        channelName: 'Time Reminders',
        channelDescription: 'Notifications for time-based reminders',
        defaultColor: const Color(0xFFFF9800),
        ledColor: const Color(0xFFFF9800),
        playSound: true,
        enableVibration: true,
        importance: NotificationImportance.High,
      ),
    ],
    channelGroups: [
      NotificationChannelGroup(
        channelGroupKey: 'geofence_channel_group',
        channelGroupName: 'Geofence Channel Group',
      ),
    ],
    debug: false,
  );
  bool isAllowedNotification =
      await AwesomeNotifications().isNotificationAllowed();
  if (!isAllowedNotification) {
    await AwesomeNotifications().requestPermissionToSendNotifications();
  }

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize background service with foreground mode disabled
  await initializeService();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NoteProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => AppSettingsProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            navigatorKey: navigatorKey,
            theme: themeProvider.lightTheme,
            darkTheme: themeProvider.darkTheme,
            themeMode:
                themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: LoginScreen(),
            ),
          );
        },
      ),
    ),
  );
}

void createShortcut() {
  final QuickActions quickActions = QuickActions();
  quickActions.setShortcutItems(<ShortcutItem>[
    ShortcutItem(
      type: 'action_create_note', // Unique ID for the shortcut
      localizedTitle: 'Create Note',
      icon: 'create_note', // The name of the icon file
    ),
  ]);
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void handleShortcut() {
  final QuickActions quickActions = QuickActions();
  quickActions.initialize((String shortcutType) {
    if (shortcutType == 'action_create_note') {
      Navigator.push(
        navigatorKey.currentState!.context,
        MaterialPageRoute(builder: (context) => CreateNoteScreen()),
      );
    }
  });
}

Future<void> initializeService() async {
  final service = FlutterBackgroundService();

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      autoStart: false, // Don't auto-start - prevents persistent notification
      isForegroundMode: false, // Run as background service, not foreground
      autoStartOnBoot: false, // Don't start on device boot
    ),
    iosConfiguration: IosConfiguration(
      autoStart: false,
      onForeground: onStart,
      onBackground: onIosBackground,
    ),
  );
}

@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  return true;
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();

  if (service is AndroidServiceInstance) {
    service.on('setAsForeground').listen((event) {
      service.setAsForegroundService();
    });

    service.on('setAsBackground').listen((event) {
      service.setAsBackgroundService();
    });
  }

  service.on('stopService').listen((event) {
    service.stopSelf();
  });

  Timer.periodic(const Duration(seconds: 1), (timer) async {
    if (service is AndroidServiceInstance) {
      if (await service.isForegroundService()) {
        final deviceInfo = DeviceInfoPlugin();
        String? device;
        if (Platform.isAndroid) {
          final androidInfo = await deviceInfo.androidInfo;
          device = androidInfo.model;
        }
        if (Platform.isIOS) {
          final iosInfo = await deviceInfo.iosInfo;
          device = iosInfo.model;
        }

        service.setForegroundNotificationInfo(
          title: "MemoMap is Running",
          content: "Ready to provide location-based notes",
        );
      }
    }
  });
}

void initPlatformState() async {
  print('Initializing...');
  print('Initialization done');
}
