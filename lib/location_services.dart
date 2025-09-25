import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geocoding/geocoding.dart';
import 'package:trackerapp/controller/login_controller.dart';
import 'package:trackerapp/local_notification.dart';

class LocationService {
  static Timer? _locationTimer;
  static const String userIdKey = 'user_id';
  static bool _isTracking = false;

  /// Initialize the LocationService and notifications
  static Future<void> initialize() async {
    print('Initializing LocationService...');
    await LocalNotificationService.initialize();
    print('✅ LocationService initialized successfully');
  }

  /// Convert latitude and longitude to a readable address
  static Future<String> getAddressFromCoordinates(
      double lat, double lng) async {
    try {
      print('Getting address for coordinates: $lat, $lng');

      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        List<String> addressParts = [];

        if (place.name != null &&
            place.name!.isNotEmpty &&
            place.name != "Unnamed Road") {
          addressParts.add(place.name!);
        }
        if (place.street != null &&
            place.street!.isNotEmpty &&
            place.street != place.name) {
          addressParts.add(place.street!);
        }
        if (place.subLocality != null && place.subLocality!.isNotEmpty) {
          addressParts.add(place.subLocality!);
        }
        if (place.locality != null && place.locality!.isNotEmpty) {
          addressParts.add(place.locality!);
        }
        if (place.administrativeArea != null &&
            place.administrativeArea!.isNotEmpty) {
          addressParts.add(place.administrativeArea!);
        }
        if (place.country != null && place.country!.isNotEmpty) {
          addressParts.add(place.country!);
        }

        String address = addressParts.isNotEmpty
            ? addressParts.join(', ')
            : 'Lat: ${lat.toStringAsFixed(6)}, Lng: ${lng.toStringAsFixed(6)}';

        print('Address found: $address');
        return address;
      }

      return 'Lat: ${lat.toStringAsFixed(6)}, Lng: ${lng.toStringAsFixed(6)}';
    } catch (e) {
      print('Error getting address: $e');
      return 'Lat: ${lat.toStringAsFixed(6)}, Lng: ${lng.toStringAsFixed(6)}';
    }
  }

  /// Request all necessary location permissions
  static Future<bool> requestLocationPermissions() async {
    print('Checking location permissions...');

    // Check if location services are enabled
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      print('Location services are disabled');
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    print('Current location permission: $permission');

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      print('Requested location permission result: $permission');

      if (permission == LocationPermission.denied) {
        print('Location permissions are denied');
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      print('Location permissions are permanently denied');
      return false;
    }

    // Request background location permission
    var backgroundStatus = await Permission.locationAlways.status;
    print('Background location permission status: $backgroundStatus');

    if (backgroundStatus.isDenied) {
      backgroundStatus = await Permission.locationAlways.request();
      print('Background location permission request result: $backgroundStatus');
    }

    return true;
  }

  /// Store user ID in shared preferences
  static Future<void> setUserId(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(userIdKey, userId);
    print('User ID set to: $userId');
  }

  /// Get current location and send notification (called by timer)
  static Future<void> _getCurrentLocationAndNotify(int userId) async {
    print('📍 Timer triggered - getting location for user: $userId');

    try {
      // Get location with highest accuracy
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.bestForNavigation,
        timeLimit: Duration(seconds: 10),
        forceAndroidLocationManager: false,
      );

      print('Position obtained: ${position.latitude}, ${position.longitude}');
      print('Location accuracy: ${position.accuracy} meters');

      // Send location data to API
      final loginController = Get.isRegistered<LoginController>()
          ? Get.find<LoginController>()
          : LoginController();

      bool success = await loginController.sendLocationData(
        userId,
        position.latitude,
        position.longitude,
      );

      print('API send result: $success');

      // Get readable address
      String address = await getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );

      // Show notification with location data
      await LocalNotificationService.showLocationUpdateNotification(
        lat: position.latitude,
        lng: position.longitude,
        userId: userId,
        address: address,
      );

      print('✅ Timer notification sent every 10 seconds - Address: $address');
    } catch (e) {
      print('❌ Error getting location: $e');

      // Show error notification
      await LocalNotificationService.showLocationUpdateNotification(
        lat: 0.0,
        lng: 0.0,
        userId: userId,
        address: 'Location Error: ${e.toString()}',
      );
    }
  }

  /// Start periodic location tracking every 10 seconds
  static Future<bool> startPeriodicLocationTracking(
      {required int userId}) async {
    print(
        '🟢 Starting periodic location tracking - notifications every 10 seconds');

    await setUserId(userId);

    bool hasPermission = await requestLocationPermissions();
    if (!hasPermission) {
      print('Cannot start tracking: insufficient permissions');
      return false;
    }

    // Cancel any existing timer
    _locationTimer?.cancel();

    // Show tracking started notification
    await LocalNotificationService.showTrackingStartedNotification();

    _isTracking = true;

    // Send first location immediately
    await _getCurrentLocationAndNotify(userId);

    // Start timer for every 10 seconds
    _locationTimer = Timer.periodic(Duration(seconds: 10), (timer) async {
      if (_isTracking) {
        await _getCurrentLocationAndNotify(userId);
      } else {
        timer.cancel();
      }
    });

    print(
        '✅ Periodic location tracking started - you will receive notifications every 10 seconds');
    return true;
  }

  /// Stop periodic location tracking
  static Future<void> stopPeriodicLocationTracking() async {
    print('🔴 Stopping periodic location tracking...');

    _locationTimer?.cancel();
    _locationTimer = null;
    _isTracking = false;

    await LocalNotificationService.showTrackingStoppedNotification();
    print('✅ Periodic location tracking stopped');
  }

  /// Get current location once and send to API
  static Future<bool> getCurrentLocationAndSend({required int userId}) async {
    bool hasPermission = await requestLocationPermissions();
    if (!hasPermission) return false;

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.bestForNavigation,
        timeLimit: Duration(seconds: 15),
        forceAndroidLocationManager: false,
      );

      final loginController = Get.isRegistered<LoginController>()
          ? Get.find<LoginController>()
          : LoginController();

      bool success = await loginController.sendLocationData(
        userId,
        position.latitude,
        position.longitude,
      );

      if (success) {
        String address = await getAddressFromCoordinates(
          position.latitude,
          position.longitude,
        );

        await LocalNotificationService.showCurrentLocationNotification(
          lat: position.latitude,
          lng: position.longitude,
          userId: userId,
          address: address,
        );
      }

      return success;
    } catch (e) {
      print('Error getting current location: $e');
      return false;
    }
  }

  /// Send current location immediately
  static Future<bool> sendCurrentLocationNow({required int userId}) async {
    bool hasPermission = await requestLocationPermissions();
    if (!hasPermission) return false;

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.bestForNavigation,
        timeLimit: Duration(seconds: 15),
        forceAndroidLocationManager: false,
      );

      final loginController = Get.isRegistered<LoginController>()
          ? Get.find<LoginController>()
          : LoginController();

      bool success = await loginController.sendLocationData(
        userId,
        position.latitude,
        position.longitude,
      );

      if (success) {
        String address = await getAddressFromCoordinates(
          position.latitude,
          position.longitude,
        );

        await LocalNotificationService.showCurrentLocationNotification(
          lat: position.latitude,
          lng: position.longitude,
          userId: userId,
          address: address,
        );
      }

      return success;
    } catch (e) {
      print('Error sending current location: $e');
      return false;
    }
  }

  /// Check if location tracking is currently active
  static bool isTracking() {
    return _isTracking && _locationTimer != null && _locationTimer!.isActive;
  }

  /// Test notification functionality
  static Future<void> testPeriodicNotification() async {
    await LocalNotificationService.showLocationUpdateNotification(
      lat: 12.345678,
      lng: 98.765432,
      userId: 2035,
      address: 'Test Location - Timer working every 10 seconds!',
    );
    print('Test notification sent');
  }
}
