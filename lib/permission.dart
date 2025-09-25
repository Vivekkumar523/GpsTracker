import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:trackerapp/user_login.dart';

class PermissionScreen extends StatefulWidget {
  @override
  _PermissionScreenState createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    bool hasLocationPermission = await Permission.location.isGranted;

    if (hasLocationPermission) {
      // Navigate to login screen
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => UserLogin()),
      );
    } else {
      // Request permission
      await _requestLocationPermission();
    }
  }

  Future<void> _requestLocationPermission() async {
    setState(() {
      _isLoading = true;
    });

    // First request basic location permission
    PermissionStatus locationStatus = await Permission.location.request();

    if (locationStatus.isGranted) {
      // Then request background location permission
      await Permission.locationAlways.request();

      // Navigate to login
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => UserLogin()),
      );
    } else if (locationStatus.isDenied) {
      _showPermissionDialog();
    } else if (locationStatus.isPermanentlyDenied) {
      _showSettingsDialog();
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Location Permission Required'),
        content: Text(
            'This app needs location access to track your location and send notifications.'),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _requestLocationPermission();
            },
            child: Text('Grant Permission'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Navigate to login anyway or show limited functionality message
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => UserLogin()),
              );
            },
            child: Text('Skip'),
          ),
        ],
      ),
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Permission Required'),
        content: Text(
            'Please enable location permission from app settings to use location tracking.'),
        actions: [
          TextButton(
            onPressed: () {
              openAppSettings();
              Navigator.of(context).pop();
            },
            child: Text('Open Settings'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => UserLogin()),
              );
            },
            child: Text('Skip'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_on, size: 100, color: Colors.blue),
            SizedBox(height: 24),
            Text(
              'Location Access Required',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Text(
              'This app needs location access to provide location tracking features.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 32),
            if (_isLoading)
              CircularProgressIndicator()
            else
              ElevatedButton(
                onPressed: _requestLocationPermission,
                child: Text('Grant Location Permission'),
              ),
          ],
        ),
      ),
    );
  }
}
