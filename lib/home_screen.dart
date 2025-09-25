import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:trackerapp/location_services.dart';
import 'dart:async';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isTracking = false;
  bool isLoading = false;
  Position? currentPosition;
  String? currentAddress;
  String? errorMessage;
  final int userId = 2035;

  // Stream subscription for live location updates
  StreamSubscription<Position>? _positionStreamSubscription;
  bool _isListeningToLocation = false;

  @override
  void initState() {
    super.initState();
    _checkTrackingStatus();
    _checkLocationPermissions();
  }

  @override
  void dispose() {
    _positionStreamSubscription?.cancel();
    super.dispose();
  }

  void _checkTrackingStatus() {
    setState(() {
      isTracking = LocationService.isTracking();
    });
  }

  Future<void> _checkLocationPermissions() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    LocationPermission permission = await Geolocator.checkPermission();

    String status = '';
    if (!serviceEnabled) {
      status = 'GPS is disabled. Please enable location services.';
    } else if (permission == LocationPermission.denied) {
      status = 'Location permission denied. Please grant permission.';
    } else if (permission == LocationPermission.deniedForever) {
      status =
          'Location permission permanently denied. Please enable in settings.';
    } else if (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always) {
      status = 'Location permissions granted ✓';
    }

    setState(() {
      errorMessage = status;
    });
  }

  // Start listening to location changes for live UI updates
  Future<void> _startLocationStream() async {
    if (_isListeningToLocation) return;

    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 5, // Update every 5 meters
    );

    _positionStreamSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen(
      (Position position) async {
        print(
            '🔄 Live location update: ${position.latitude}, ${position.longitude}');

        // Update UI with new position
        setState(() {
          currentPosition = position;
        });

        // Get address and update UI
        try {
          String address = await LocationService.getAddressFromCoordinates(
            position.latitude,
            position.longitude,
          );

          setState(() {
            currentAddress = address;
          });

          print('📍 UI updated with new location: $address');
        } catch (e) {
          print('Error getting address for live update: $e');
        }
      },
      onError: (e) {
        print('Location stream error: $e');
      },
    );

    _isListeningToLocation = true;
    print('🎯 Started listening to live location updates');
  }

  // Stop listening to location changes
  void _stopLocationStream() {
    _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;
    _isListeningToLocation = false;
    print('🛑 Stopped listening to live location updates');
  }

  // MAIN TOGGLE FUNCTION - Handles both start and stop
  Future<void> _toggleLocationTracking() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    if (isTracking) {
      // STOP ALL TRACKING FUNCTIONS
      print('🛑 Stopping all location tracking functions...');

      // Stop periodic tracking
      await LocationService.stopPeriodicLocationTracking();

      // Stop live location updates
      _stopLocationStream();

      // Clear current location data
      setState(() {
        currentPosition = null;
        currentAddress = null;
        isTracking = false;
        isLoading = false;
      });

      _showSnackBar('🔴 All location tracking stopped', Colors.red);
    } else {
      // START ALL TRACKING FUNCTIONS
      print('🟢 Starting all location tracking functions...');

      // Start periodic tracking (every 10 seconds)
      bool success =
          await LocationService.startPeriodicLocationTracking(userId: userId);

      if (success) {
        // Start live location updates for UI
        await _startLocationStream();

        // Get initial location immediately
        try {
          Position position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.bestForNavigation,
            timeLimit: const Duration(seconds: 10),
          );

          String address = await LocationService.getAddressFromCoordinates(
            position.latitude,
            position.longitude,
          );

          setState(() {
            currentPosition = position;
            currentAddress = address;
            isTracking = true;
            isLoading = false;
            errorMessage = null;
          });

          _showSnackBar(
              '🟢 All location tracking started - live updates enabled',
              Colors.green);
        } catch (e) {
          setState(() {
            isTracking = success;
            isLoading = false;
          });
          _showSnackBar(
              '🟢 Tracking started but failed to get initial location',
              Colors.orange);
        }
      } else {
        setState(() {
          isLoading = false;
          errorMessage = 'Failed to start tracking. Check permissions and GPS.';
        });
        _showSnackBar('❌ Failed to start location tracking', Colors.red);
      }
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> _openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // Error Message Card
            if (errorMessage != null)
              Card(
                color: errorMessage!.contains('✓')
                    ? Colors.green[50]
                    : Colors.red[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Icon(
                        errorMessage!.contains('✓')
                            ? Icons.check_circle
                            : Icons.error,
                        color: errorMessage!.contains('✓')
                            ? Colors.green
                            : Colors.red,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          errorMessage!,
                          style: TextStyle(
                            color: errorMessage!.contains('✓')
                                ? Colors.green[800]
                                : Colors.red[800],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            SizedBox(height: errorMessage != null ? 16 : 0),

            // Tracking Status Card
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    const Text('Location Tracking Status',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),

                    // Combined Status Indicator
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: isTracking ? Colors.green : Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          children: [
                            Text(
                              isTracking ? 'ACTIVE' : 'INACTIVE',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isTracking ? Colors.green : Colors.red,
                              ),
                            ),
                            if (isTracking)
                              Text(
                                'Timer + Live Updates',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),

                    if (isTracking) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                Column(
                                  children: [
                                    Icon(Icons.timer,
                                        color: Colors.green, size: 16),
                                    const SizedBox(height: 4),
                                    Text('API Calls',
                                        style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.green[700])),
                                    Text('Every 10s',
                                        style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.green[700])),
                                  ],
                                ),
                                Column(
                                  children: [
                                    Icon(Icons.live_tv,
                                        color: Colors.blue, size: 16),
                                    const SizedBox(height: 4),
                                    Text('Live UI',
                                        style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.blue[700])),
                                    Text('Real-time',
                                        style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.blue[700])),
                                  ],
                                ),
                                Column(
                                  children: [
                                    Icon(Icons.notifications,
                                        color: Colors.purple, size: 16),
                                    const SizedBox(height: 4),
                                    Text('Notifications',
                                        style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.purple[700])),
                                    Text('Auto',
                                        style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.purple[700])),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Current Location Card
            if (currentPosition != null)
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.location_on,
                              color: isTracking ? Colors.green : Colors.blue,
                              size: 24),
                          const SizedBox(width: 8),
                          const Text('Current Location',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          const Spacer(),
                          if (_isListeningToLocation)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.green[100],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: Colors.green,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Text('LIVE',
                                      style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green)),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Address Display
                      if (currentAddress != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color:
                                isTracking ? Colors.green[50] : Colors.blue[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: isTracking
                                    ? Colors.green[200]!
                                    : Colors.blue[200]!),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Address:',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isTracking
                                          ? Colors.green[800]
                                          : Colors.blue[800])),
                              const SizedBox(height: 4),
                              Text(currentAddress!,
                                  style: TextStyle(
                                      fontSize: 14,
                                      color: isTracking
                                          ? Colors.green[700]
                                          : Colors.blue[700])),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Coordinates
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Coordinates:',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[700])),
                            const SizedBox(height: 4),
                            Text(
                                'Lat: ${currentPosition!.latitude.toStringAsFixed(7)}'),
                            Text(
                                'Lng: ${currentPosition!.longitude.toStringAsFixed(7)}'),
                            Text(
                                'Accuracy: ${currentPosition!.accuracy.toStringAsFixed(1)}m'),
                            Text(
                                'Updated: ${DateTime.now().toString().substring(11, 19)}'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 30),

            // SINGLE TOGGLE BUTTON - Handles everything
            Container(
              width: double.infinity,
              height: 60,
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : _toggleLocationTracking,
                icon: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : Icon(
                        isTracking ? Icons.stop_circle : Icons.play_circle,
                        size: 28,
                      ),
                label: Text(
                  isTracking
                      ? 'STOP LOCATION TRACKER'
                      : 'START LOCATION TRACKER',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isTracking ? Colors.red[600] : Colors.green[600],
                  foregroundColor: Colors.white,
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Info Card
            Card(
              color: Colors.blue[50],
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.info_outline, color: Colors.blue),
                        const SizedBox(width: 8),
                        Text('Single Button Features:',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.blue[800])),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text('✓ One button controls all tracking functions'),
                    const Text('✓ Timer-based API calls every 10 seconds'),
                    const Text('✓ Live UI updates on location change'),
                    const Text('✓ Real-time address resolution'),
                    const Text('✓ Local notifications with location data'),
                    const Text('✓ Auto start/stop all functions together'),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text('User ID: $userId',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace')),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
