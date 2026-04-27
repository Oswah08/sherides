import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'select_driver_page.dart';

class BookRideStep5 extends StatefulWidget {
  final String pickup;
  final String destination;
  final LatLng pickupLatLng;
  final LatLng destinationLatLng;
  final String rideType;
  final int numberOfPassengers;
  final double totalFare;
  final String rideSchedule;
  final DateTime? scheduledDate;
  final TimeOfDay? scheduledTime;
  final String comment;
  final bool wantsRecurringRide;
  final String recurrenceType;
  final int recurrenceCount;

  const BookRideStep5({
    super.key,
    required this.pickup,
    required this.destination,
    required this.pickupLatLng,
    required this.destinationLatLng,
    required this.rideType,
    required this.numberOfPassengers,
    required this.totalFare,
    required this.rideSchedule,
    this.scheduledDate,
    this.scheduledTime,
    required this.comment,
    required this.wantsRecurringRide,
    required this.recurrenceType,
    required this.recurrenceCount,
    required List<String> comments,
  });

  @override
  State<BookRideStep5> createState() => _BookRideStep5State();
}

class _BookRideStep5State extends State<BookRideStep5> {
  bool _isFindingDrivers = true;
  bool _driverFound = false;

  MapController? get _mapController => null;

  @override
  void initState() {
    super.initState();
    // Simulate finding drivers
    _simulateFindingDrivers();
  }

  void _simulateFindingDrivers() async {
    await Future.delayed(const Duration(seconds: 3));
    setState(() {
      _isFindingDrivers = false;
      _driverFound = true;
    });
  }

  String _getRecurrenceText() {
    if (!widget.wantsRecurringRide) return "One-time ride";

    switch (widget.recurrenceType) {
      case "daily":
        return "Daily for ${widget.recurrenceCount} ${widget.recurrenceCount == 1 ? 'day' : 'days'}";
      case "weekly":
        return "Weekly for ${widget.recurrenceCount} ${widget.recurrenceCount == 1 ? 'week' : 'weeks'}";
      case "monthly":
        return "Monthly for ${widget.recurrenceCount} ${widget.recurrenceCount == 1 ? 'month' : 'months'}";
      default:
        return "Recurring ride";
    }
  }

  String _getScheduleText() {
    if (widget.rideSchedule == "current") {
      return "Ride Now";
    } else {
      return "Scheduled: ${widget.scheduledDate?.day}/${widget.scheduledDate?.month}/${widget.scheduledDate?.year} ${widget.scheduledTime?.hour}:${widget.scheduledTime?.minute.toString().padLeft(2, '0')}";
    }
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
                  "Step 5 of 5",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6C0A5A),
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: LinearProgressIndicator(
                    value: 1.0, // 100% progress (Step 5 of 5)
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

          // Map Section
          Expanded(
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
                          width: 60,
                          height: 60,
                          point: widget.pickupLatLng,
                          child: const Icon(
                            Icons.local_taxi,
                            size: 40,
                            color: Color(0xFF6C0A5A),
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

                // Ride Summary Overlay
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              widget.rideType,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF6C0A5A),
                              ),
                            ),
                            Text(
                              "PKR ${widget.totalFare.toStringAsFixed(0)}",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text(
                          _getScheduleText(),
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        if (widget.wantsRecurringRide) ...[
                          SizedBox(height: 4),
                          Text(
                            _getRecurrenceText(),
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.blue.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Finding Drivers Section
          if (_isFindingDrivers)
            Container(
              padding: const EdgeInsets.all(40),
              color: Colors.white,
              child: Column(
                children: [
                  const CircularProgressIndicator(color: Color(0xFF6C0A5A)),
                  const SizedBox(height: 20),
                  const Text(
                    "Finding available drivers...",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Looking for ${widget.rideType} ride for ${widget.numberOfPassengers} passenger${widget.numberOfPassengers > 1 ? 's' : ''}",
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                    textAlign: TextAlign.center,
                  ),
                  if (widget.wantsRecurringRide) ...[
                    SizedBox(height: 8),
                    Text(
                      _getRecurrenceText(),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.blue.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),

          // Driver Found Section
          if (_driverFound && !_isFindingDrivers)
            Container(
              padding: const EdgeInsets.all(20),
              color: Colors.white,
              child: Column(
                children: [
                  const Icon(Icons.check_circle, size: 60, color: Colors.green),
                  const SizedBox(height: 16),
                  const Text(
                    "Driver Found!",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Your ${widget.rideType} ride is confirmed",
                    style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                  ),

                  // Recurring Ride Badge
                  if (widget.wantsRecurringRide) ...[
                    SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.repeat,
                            size: 16,
                            color: Colors.blue.shade600,
                          ),
                          SizedBox(width: 4),
                          Text(
                            _getRecurrenceText(),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Total Fare",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "PKR ${widget.totalFare.toStringAsFixed(0)}",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Ride Details Summary
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Ride Details:",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        SizedBox(height: 8),
                        _buildDetailRow("From", widget.pickup),
                        _buildDetailRow("To", widget.destination),
                        _buildDetailRow(
                          "Passengers",
                          "${widget.numberOfPassengers}",
                        ),
                        _buildDetailRow("Schedule", _getScheduleText()),
                        if (widget.comment.isNotEmpty)
                          _buildDetailRow("Comment", widget.comment),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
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
                            builder: (context) => SelectDriverPage(
                              pickup: widget.pickup,
                              destination: widget.destination,
                              pickupLatLng: widget.pickupLatLng,
                              destinationLatLng: widget.destinationLatLng,
                              rideType: widget.rideType,
                              numberOfPassengers: widget.numberOfPassengers,
                              totalFare: widget.totalFare,
                              rideSchedule: widget.rideSchedule,
                              scheduledDate: widget.scheduledDate,
                              scheduledTime: widget.scheduledTime,
                              comment: widget.comment,
                              wantsRecurringRide: widget.wantsRecurringRide,
                              recurrenceType: widget.recurrenceType,
                              recurrenceCount: widget.recurrenceCount,
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        "Select Driver",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              "$label:",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
