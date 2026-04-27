import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'book_ride_step2.dart';

class BookRidePage extends StatefulWidget {
  final String pickup;
  final String destination;
  final LatLng pickupLatLng;
  final LatLng destinationLatLng;

  const BookRidePage({
    super.key,
    required this.pickup,
    required this.destination,
    required this.pickupLatLng,
    required this.destinationLatLng,
  });

  @override
  State<BookRidePage> createState() => _BookRidePageState();
}

class _BookRidePageState extends State<BookRidePage> {
  final MapController _mapController = MapController();

  List<LatLng> routePoints = [];
  double? distanceKm;
  double? durationMin;

  // Track map state manually
  double currentZoom = 14;
  late LatLng currentCenter;

  @override
  void initState() {
    super.initState();
    currentCenter = widget.pickupLatLng;

    // Set initial map position after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mapController.move(currentCenter, currentZoom);
    });

    fetchRoute();
  }

  Future<void> fetchRoute() async {
    final apiKey =
        "eyJvcmciOiI1YjNjZTM1OTc4NTExMTAwMDFjZjYyNDgiLCJpZCI6ImJiM2UxNjJkMDA3ZTQxMzJhMTIwN2M2NGVkYzNkODJkIiwiaCI6Im11cm11cjY0In0=";

    final url =
        "https://api.openrouteservice.org/v2/directions/driving-car?api_key=$apiKey"
        "&start=${widget.pickupLatLng.longitude},${widget.pickupLatLng.latitude}"
        "&end=${widget.destinationLatLng.longitude},${widget.destinationLatLng.latitude}"
        "&preference=shortest";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      // Route coordinates
      final coordinates = data['features'][0]['geometry']['coordinates'];
      routePoints = coordinates
          .map<LatLng>((point) => LatLng(point[1], point[0]))
          .toList();

      // Distance & duration
      final summary = data['features'][0]['properties']['summary'];
      distanceKm = (summary['distance'] as num) / 1000;
      durationMin = (summary['duration'] as num) / 60;

      // Fit bounds to route
      if (routePoints.isNotEmpty) {
        final latitudes = routePoints.map((p) => p.latitude).toList();
        final longitudes = routePoints.map((p) => p.longitude).toList();
        final southWest = LatLng(
          latitudes.reduce((a, b) => a < b ? a : b),
          longitudes.reduce((a, b) => a < b ? a : b),
        );
        final northEast = LatLng(
          latitudes.reduce((a, b) => a > b ? a : b),
          longitudes.reduce((a, b) => a > b ? a : b),
        );

        // Replace the _mapController.fitBounds(...) call with:
        if (routePoints.isNotEmpty) {
          _mapController.move(routePoints[routePoints.length ~/ 2], 13);
        }
      }

      setState(() {});
    } else {
      print("Error fetching route: ${response.body}");
    }
  }

  void zoomIn() {
    setState(() {
      currentZoom = (currentZoom + 1).clamp(3, 18);
      _mapController.move(currentCenter, currentZoom);
    });
  }

  void zoomOut() {
    setState(() {
      currentZoom = (currentZoom - 1).clamp(3, 18);
      _mapController.move(currentCenter, currentZoom);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: const Color(0xFF6C0A5A),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text("Book a Ride"),
      ),
      body: Column(
        children: [
          // Step Indicator
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            color: Colors.white,
            child: Column(
              children: [
                const Text(
                  "Step 1 of 5",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6C0A5A),
                  ),
                ),
                const SizedBox(height: 6),

                // Progress bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: LinearProgressIndicator(
                    value: 0.25, // 25% progress (Step 1 of 4)
                    backgroundColor: Colors.purple.shade100,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFF6C0A5A),
                    ),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ],
            ),
          ),

          // Pickup & Destination Info
          Container(
            padding: const EdgeInsets.all(18),
            margin: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 8),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.my_location, color: Color(0xFF6C0A5A)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.pickup,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(),
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.red),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.destination,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Map with Zoom Buttons
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    minZoom: 3,
                    maxZoom: 18,
                    onPositionChanged: (position, hasGesture) {
                      // Update manual center/zoom when user drags or pinches
                      // ignore: duplicate_ignore
                      // ignore: unnecessary_null_comparison
                      if (position.center != null)
                        // ignore: curly_braces_in_flow_control_structures
                        currentCenter = position.center;
                      if (position.zoom != null) currentZoom = position.zoom;
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                      userAgentPackageName: "com.example.sheride",
                    ),
                    if (routePoints.isNotEmpty)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: routePoints,
                            strokeWidth: 4,
                            color: Colors.green,
                          ),
                        ],
                      ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          width: 60,
                          height: 60,
                          point: widget.pickupLatLng,
                          child: const Icon(
                            Icons.local_taxi,
                            size: 40,
                            color: Colors.purple,
                          ),
                        ),
                        Marker(
                          width: 60,
                          height: 60,
                          point: widget.destinationLatLng,
                          child: const Icon(
                            Icons.location_on,
                            size: 40,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // Zoom Buttons
                Positioned(
                  top: 10,
                  right: 10,
                  child: Column(
                    children: [
                      FloatingActionButton(
                        mini: true,
                        heroTag: "zoomIn",
                        onPressed: zoomIn,
                        backgroundColor: Colors.white,
                        child: const Icon(Icons.add, color: Colors.black),
                      ),
                      const SizedBox(height: 8),
                      FloatingActionButton(
                        mini: true,
                        heroTag: "zoomOut",
                        onPressed: zoomOut,
                        backgroundColor: Colors.white,
                        child: const Icon(Icons.remove, color: Colors.black),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Distance & Duration
          if (distanceKm != null && durationMin != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              color: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.map, color: Colors.green),
                      const SizedBox(width: 8),
                      Text(
                        "${distanceKm!.toStringAsFixed(1)} km",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Icon(Icons.access_time, color: Colors.orange),
                      const SizedBox(width: 8),
                      Text(
                        "${durationMin!.toStringAsFixed(0)} min",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          // Confirm Button
          Container(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C0A5A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookRideStep2(
                        pickup: widget.pickup,
                        destination: widget.destination,
                        pickupLatLng: widget.pickupLatLng,
                        destinationLatLng: widget.destinationLatLng,
                        distanceKm: distanceKm ?? 0.0,
                        durationMin: durationMin ?? 0.0,
                      ),
                    ),
                  );
                },
                child: const Text(
                  "Confirm Ride",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
