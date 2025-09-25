import 'dart:math';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    await requestNotificationPermissions();
  }

  static void _onNotificationTap(NotificationResponse response) {
    print('Notification tapped: ${response.payload}');
  }

  static Future<bool> requestNotificationPermissions() async {
    if (await Permission.notification.isDenied) {
      final status = await Permission.notification.request();
      return status == PermissionStatus.granted;
    }
    return true;
  }

  static Future<void> showLocationUpdateNotification({
    required double lat,
    required double lng,
    required int userId,
    String? address,
  }) async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      'location_updates',
      'Location Updates',
      channelDescription:
          'Timer-based location tracking updates every 10 seconds',
      importance: Importance.high,
      priority: Priority.high,
      ongoing: false,
      autoCancel: true,
      showWhen: true,
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iOSNotificationDetails =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: iOSNotificationDetails,
    );

    final int notificationId =
        DateTime.now().millisecondsSinceEpoch.remainder(100000);

    String notificationBody;
    if (address != null && address.isNotEmpty) {
      notificationBody =
          '$address\nCoords: ${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}';
    } else {
      notificationBody =
          'User $userId: ${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}';
    }

    await _notificationsPlugin.show(
      notificationId,
      'Location Updated 📍 (Every 10s)',
      notificationBody,
      notificationDetails,
      payload: 'periodic_location_$userId',
    );
  }

  static Future<void> showCurrentLocationNotification({
    required double lat,
    required double lng,
    required int userId,
    String? address,
  }) async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      'current_location',
      'Current Location',
      channelDescription: 'Manual location updates',
      importance: Importance.high,
      priority: Priority.high,
      ongoing: false,
      autoCancel: true,
      showWhen: true,
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iOSNotificationDetails =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: iOSNotificationDetails,
    );

    String notificationBody;
    if (address != null && address.isNotEmpty) {
      notificationBody =
          '$address\nCoords: ${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}';
    } else {
      notificationBody =
          'Lat: ${lat.toStringAsFixed(6)}, Lng: ${lng.toStringAsFixed(6)}';
    }

    await _notificationsPlugin.show(
      997,
      'Current Location 📍',
      notificationBody,
      notificationDetails,
      payload: 'current_location_$userId',
    );
  }

  static Future<void> showTrackingStartedNotification() async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      'tracking_status',
      'Tracking Status',
      channelDescription: 'Timer-based tracking status changes',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iOSNotificationDetails =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: iOSNotificationDetails,
    );

    await _notificationsPlugin.show(
      999,
      'Timer Tracking Started 🟢',
      'Location will be tracked and sent every 10 seconds',
      notificationDetails,
      payload: 'timer_tracking_started',
    );
  }

  static Future<void> showTrackingStoppedNotification() async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      'tracking_status',
      'Tracking Status',
      channelDescription: 'Timer-based tracking status changes',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iOSNotificationDetails =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: iOSNotificationDetails,
    );

    await _notificationsPlugin.show(
      998,
      'Timer Tracking Stopped 🔴',
      'Location tracking has been disabled',
      notificationDetails,
      payload: 'timer_tracking_stopped',
    );
  }
}
