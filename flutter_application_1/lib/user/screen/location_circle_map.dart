import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'fullscreen_map.dart';

class LocationCircleMap extends StatefulWidget {
  final bool canSkip;

  const LocationCircleMap({super.key, this.canSkip = true});

  @override
  State<LocationCircleMap> createState() => _LocationCircleMapState();
}

class _LocationCircleMapState extends State<LocationCircleMap> {
  LatLng? _currentLocation;
  String? _currentAddress;
  bool _loading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _errorMessage = 'Location services are disabled';
          _loading = false;
        });
        return;
      }

      // Check and request location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _errorMessage = 'Location permissions denied';
            _loading = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _errorMessage =
              'Location permissions permanently denied. Please enable them in app settings.';
          _loading = false;
        });
        return;
      }

      // Get current position with timeout
      Position position =
          await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high,
          ).timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw TimeoutException('Location request timed out');
            },
          );

      LatLng loc = LatLng(position.latitude, position.longitude);

      // Reverse geocoding to get address
      String address = await _getAddressFromCoordinates(loc);

      setState(() {
        _currentLocation = loc;
        _currentAddress = address;
        _loading = false;
        _errorMessage = '';
      });
    } catch (e) {
      print("Error getting location: $e");
      setState(() {
        _loading = false;
        _errorMessage = 'Failed to get location: ${e.toString()}';
      });
    }
  }

  Future<String> _getAddressFromCoordinates(LatLng coordinates) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        coordinates.latitude,
        coordinates.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;

        // Better address formatting for location name
        List<String> addressParts = [];

        // Try to get the most specific location name first
        if (place.name != null &&
            place.name!.isNotEmpty &&
            place.name != 'Unnamed Road') {
          addressParts.add(place.name!);
        }

        // Add locality/area name
        if (place.locality != null && place.locality!.isNotEmpty) {
          addressParts.add(place.locality!);
        } else if (place.subLocality != null && place.subLocality!.isNotEmpty) {
          addressParts.add(place.subLocality!);
        } else if (place.administrativeArea != null &&
            place.administrativeArea!.isNotEmpty) {
          addressParts.add(place.administrativeArea!);
        }

        // Add street information if available
        if (place.street != null &&
            place.street!.isNotEmpty &&
            !addressParts.contains(place.street)) {
          addressParts.add(place.street!);
        }

        // Fallback: if no specific name found, use more generic approach
        if (addressParts.isEmpty) {
          // Try to get location name from thoroughfare or sublocality
          if (place.thoroughfare != null && place.thoroughfare!.isNotEmpty) {
            addressParts.add(place.thoroughfare!);
          } else if (place.subLocality != null &&
              place.subLocality!.isNotEmpty) {
            addressParts.add(place.subLocality!);
          } else if (place.administrativeArea != null &&
              place.administrativeArea!.isNotEmpty) {
            addressParts.add(place.administrativeArea!);
          } else if (place.country != null && place.country!.isNotEmpty) {
            addressParts.add(place.country!);
          }
        }

        return addressParts.isNotEmpty
            ? addressParts.join(', ')
            : 'Location coordinates: ${coordinates.latitude.toStringAsFixed(4)}, ${coordinates.longitude.toStringAsFixed(4)}';
      }
      return 'No address found for coordinates: ${coordinates.latitude.toStringAsFixed(4)}, ${coordinates.longitude.toStringAsFixed(4)}';
    } catch (e) {
      print("Reverse geocoding failed: $e");
      return 'Location at coordinates: ${coordinates.latitude.toStringAsFixed(4)}, ${coordinates.longitude.toStringAsFixed(4)}';
    }
  }

  // Alternative method using location name directly
  // ignore: unused_element
  Future<String> _getLocationNameFromCoordinates(LatLng coordinates) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        coordinates.latitude,
        coordinates.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;

        // Priority order for location name
        if (place.name != null &&
            place.name!.isNotEmpty &&
            place.name != 'Unnamed Road') {
          return place.name!;
        }
        if (place.locality != null && place.locality!.isNotEmpty) {
          return place.locality!;
        }
        if (place.subLocality != null && place.subLocality!.isNotEmpty) {
          return place.subLocality!;
        }
        if (place.administrativeArea != null &&
            place.administrativeArea!.isNotEmpty) {
          return place.administrativeArea!;
        }
        if (place.thoroughfare != null && place.thoroughfare!.isNotEmpty) {
          return place.thoroughfare!;
        }
        if (place.country != null && place.country!.isNotEmpty) {
          return place.country!;
        }
      }

      return 'Unknown Location';
    } catch (e) {
      print("Location name lookup failed: $e");
      return 'Current Location';
    }
  }

  void _retryLocation() {
    setState(() {
      _loading = true;
      _errorMessage = '';
    });
    _getCurrentLocation();
  }

  Widget _buildErrorWidget() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.location_off, size: 64, color: Colors.grey[400]),
        const SizedBox(height: 16),
        Text(
          _errorMessage,
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: _retryLocation,
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.purple[700],
            foregroundColor: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: () {
            // Open location settings
            Geolocator.openLocationSettings();
          },
          child: Text(
            'Open Settings',
            style: TextStyle(
              color: Colors.purple[700],
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          title: const Text('Location Map'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Getting your location...',
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          title: const Text('Location Map'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: _buildErrorWidget(),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text('Location Map'),
      ),
      body: GestureDetector(
        onTap: () {
          if (_currentLocation != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FullscreenMap(
                  currentLocation: _currentLocation!,
                  onLocationSelected: (LatLng newLocation) {},
                ),
              ),
            );
          }
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              height: 250,
              decoration: const BoxDecoration(borderRadius: BorderRadius.zero),
              child: Stack(
                children: [
                  _currentLocation == null
                      ? Container(
                          color: Colors.grey[200],
                          child: Center(child: _buildErrorWidget()),
                        )
                      : IgnorePointer(
                          child: FlutterMap(
                            options: MapOptions(
                              initialCenter: _currentLocation!,
                              initialZoom: 15,
                            ),
                            children: [
                              TileLayer(
                                urlTemplate:
                                    "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                                userAgentPackageName: "com.sheride.app",
                              ),
                              MarkerLayer(
                                markers: [
                                  Marker(
                                    point: _currentLocation!,
                                    width: 40,
                                    height: 40,
                                    alignment: Alignment.center,
                                    child: const Icon(
                                      Icons.location_pin,
                                      color: Colors.purple,
                                      size: 40,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(height: 3, color: Colors.purple),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_currentLocation != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 5,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      "Current Location",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple[700],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _currentAddress ?? "Unknown location",
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    if (_errorMessage.isEmpty)
                      TextButton.icon(
                        onPressed: _retryLocation,
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const Text(
                          'Refresh Location',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
