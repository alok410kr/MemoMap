import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';

class BackgroundServiceManager {
  static Future<void> initialize() async {
    final service = FlutterBackgroundService();

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: _onStart,
        autoStart: false, // Don't auto-start - only start when needed
        isForegroundMode:
            false, // Run as background service - no persistent notification
        autoStartOnBoot: false, // Don't start on device boot
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: _onStart,
        onBackground: _onIosBackground,
      ),
    );
  }

  @pragma('vm:entry-point')
  static Future<bool> _onIosBackground(ServiceInstance service) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();
    return true;
  }

  @pragma('vm:entry-point')
  static void _onStart(ServiceInstance service) async {
    DartPluginRegistrant.ensureInitialized();

    if (service is AndroidServiceInstance) {
      _setupAndroidServiceListeners(service);
    }

    _startPeriodicTask(service);
  }

  static void _setupAndroidServiceListeners(AndroidServiceInstance service) {
    service.on('setAsForeground').listen((event) {
      service.setAsForegroundService();
    });

    service.on('setAsBackground').listen((event) {
      service.setAsBackgroundService();
    });

    service.on('stopService').listen((event) {
      service.stopSelf();
    });
  }

  static void _startPeriodicTask(ServiceInstance service) {
    Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (service is AndroidServiceInstance &&
          await service.isForegroundService()) {
        _updateForegroundNotification(service);
      }
    });
  }

  static void _updateForegroundNotification(
      AndroidServiceInstance service) async {
    final deviceInfo = DeviceInfoPlugin();
    String? device;

    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      device = androidInfo.model;
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      device = iosInfo.model;
    }

    service.setForegroundNotificationInfo(
      title: "MemoMap is Running",
      content: "Ready to provide location-based notes",
    );
  }
}
