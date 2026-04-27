import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'book_ride_step3.dart';

class BookRideStep2 extends StatefulWidget {
  final String pickup;
  final String destination;
  final LatLng pickupLatLng;
  final LatLng destinationLatLng;
  final double distanceKm;
  final double durationMin;

  const BookRideStep2({
    super.key,
    required this.pickup,
    required this.destination,
    required this.pickupLatLng,
    required this.destinationLatLng,
    required this.distanceKm,
    required this.durationMin,
  });

  @override
  State<BookRideStep2> createState() => _BookRideStep2State();
}

class _BookRideStep2State extends State<BookRideStep2> {
  String? selectedRideType;

  MapController? get _mapController => null;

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
          // Step Indicator (Reduced size)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            color: Colors.white,
            child: Column(
              children: [
                const Text(
                  "Step 2 of 5",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6C0A5A),
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: LinearProgressIndicator(
                    value: 0.5,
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

          // Map Section (Reduced Height)
          Container(
            height: MediaQuery.of(context).size.height * 0.28,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: widget.pickupLatLng,
                    initialZoom: 14.0,
                    minZoom: 3.0,
                    maxZoom: 18.0,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                      userAgentPackageName: "com.example.sheride",
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          width: 50,
                          height: 50,
                          point: widget.pickupLatLng,
                          child: const Icon(
                            Icons.local_taxi,
                            size: 30,
                            color: Color(0xFF6C0A5A),
                          ),
                        ),
                        Marker(
                          width: 50,
                          height: 50,
                          point: widget.destinationLatLng,
                          child: const Icon(
                            Icons.location_on,
                            size: 30,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // Pickup & Destination Card (Reduced size)
                Positioned(
                  top: 8,
                  left: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 6),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.my_location,
                              color: Color(0xFF6C0A5A),
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                widget.pickup,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 12),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              color: Colors.red,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                widget.destination,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Ride Type Selection (Reduced padding and sizes)
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "What ride do you need?",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  // Private Ride Option (Reduced size)
                  _buildRideOption(
                    title: "Private",
                    description: "Only you and the driver",
                    price: "~PKR 1850",
                    value: "private",
                    isSelected: selectedRideType == "private",
                    imagePath: "assets/images/singlecar.jpg",
                  ),
                  const SizedBox(height: 8),

                  // Shared Ride Option (Reduced size)
                  _buildRideOption(
                    title: "Shared",
                    description: "With other people, you pay your seat",
                    price: "~PKR 1650",
                    value: "shared",
                    isSelected: selectedRideType == "shared",
                    imagePath: "assets/images/shared.jpg",
                  ),
                ],
              ),
            ),
          ),

          // Next Button (Reduced size)
          Container(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C0A5A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: selectedRideType != null
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookRideStep3(
                              pickup: widget.pickup,
                              destination: widget.destination,
                              pickupLatLng: widget.pickupLatLng,
                              destinationLatLng: widget.destinationLatLng,
                              distanceKm: widget.distanceKm,
                              durationMin: widget.durationMin,
                              rideType: selectedRideType!,
                              baseFare: selectedRideType == "private"
                                  ? 1450.0
                                  : 1650.0,
                            ),
                          ),
                        );
                      }
                    : null,
                child: const Text(
                  "Next",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRideOption({
    required String title,
    required String description,
    required String price,
    required String value,
    required bool isSelected,
    required String imagePath,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedRideType = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.purple.shade50 : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? Color(0xFF6C0A5A) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Color(0xFF6C0A5A) : Colors.grey,
                  width: 1.5,
                ),
                color: isSelected ? Color(0xFF6C0A5A) : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),

            // Image for ride type (Reduced size)
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                image: DecorationImage(
                  image: AssetImage(imagePath),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    description,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Text(
              price,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
