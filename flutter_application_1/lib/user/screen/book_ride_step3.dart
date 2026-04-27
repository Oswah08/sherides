import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'book_ride_step4.dart';

class BookRideStep3 extends StatefulWidget {
  final String pickup;
  final String destination;
  final LatLng pickupLatLng;
  final LatLng destinationLatLng;
  final double distanceKm;
  final double durationMin;
  final String rideType;
  final double baseFare;

  const BookRideStep3({
    super.key,
    required this.pickup,
    required this.destination,
    required this.pickupLatLng,
    required this.destinationLatLng,
    required this.distanceKm,
    required this.durationMin,
    required this.rideType,
    required this.baseFare,
  });

  @override
  State<BookRideStep3> createState() => _BookRideStep3State();
}

class _BookRideStep3State extends State<BookRideStep3> {
  int numberOfPassengers = 1;
  String rideSchedule = "current"; // "current" or "scheduled"
  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = TimeOfDay.now();
  List<String> comments = [];
  bool showCommentPopup = false;
  TextEditingController commentController = TextEditingController();
  double totalFare = 0.0;

  MapController? get _mapController => null;

  @override
  void initState() {
    super.initState();
    _calculateFare();
  }

  void _calculateFare() {
    setState(() {
      totalFare = widget.baseFare * numberOfPassengers;
    });
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );
    if (picked != null && picked != selectedTime) {
      setState(() {
        selectedTime = picked;
      });
    }
  }

  void _addComment() {
    if (commentController.text.trim().isNotEmpty) {
      setState(() {
        comments.add(commentController.text.trim());
        commentController.clear();
        showCommentPopup = false;
      });
    }
  }

  void _removeComment(int index) {
    setState(() {
      comments.removeAt(index);
    });
  }

  void _showCommentDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Add Comment",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  commentController.clear();
                },
                icon: const Icon(Icons.close, size: 20),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: commentController,
                decoration: const InputDecoration(
                  hintText: "Enter your comment...",
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                maxLines: 3,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      commentController.clear();
                    },
                    child: const Text("Cancel"),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _addComment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF6C0A5A),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text("Add Comment"),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: const Color(0xFF6C0A5A),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text("Book a Ride", style: TextStyle(fontSize: 18)),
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
                  "Step 3 of 5",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6C0A5A),
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: LinearProgressIndicator(
                    value: 0.6,
                    backgroundColor: Colors.purple.shade100,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFF6C0A5A),
                    ),
                    minHeight: 4,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ],
            ),
          ),

          // Map Section (Further reduced height)
          Container(
            height:
                MediaQuery.of(context).size.height * 0.20, // Further reduced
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
                          width: 35,
                          height: 35,
                          point: widget.pickupLatLng,
                          child: const Icon(
                            Icons.local_taxi,
                            size: 25,
                            color: Color(0xFF6C0A5A),
                          ),
                        ),
                        Marker(
                          width: 35,
                          height: 35,
                          point: widget.destinationLatLng,
                          child: const Icon(
                            Icons.location_on,
                            size: 25,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // Pickup & Destination Card (More compact)
                Positioned(
                  top: 6,
                  left: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 4),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.my_location,
                              color: Colors.purple,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                widget.pickup,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 8, thickness: 0.5),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              color: Colors.red,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                widget.destination,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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

          // Main Content Area (Scrollable)
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                children: [
                  // Passenger & Fare Details (Compact)
                  Container(
                    padding: const EdgeInsets.all(14),
                    color: Colors.white,
                    margin: const EdgeInsets.only(top: 6),
                    child: Column(
                      children: [
                        // Number of Passengers
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Passengers",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  onPressed: numberOfPassengers > 1
                                      ? () {
                                          setState(() {
                                            numberOfPassengers--;
                                            _calculateFare();
                                          });
                                        }
                                      : null,
                                  icon: const Icon(Icons.remove, size: 16),
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.grey.shade200,
                                    padding: const EdgeInsets.all(4),
                                    minimumSize: const Size(32, 32),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  "$numberOfPassengers",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                IconButton(
                                  onPressed: numberOfPassengers < 6
                                      ? () {
                                          setState(() {
                                            numberOfPassengers++;
                                            _calculateFare();
                                          });
                                        }
                                      : null,
                                  icon: const Icon(Icons.add, size: 16),
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.grey.shade200,
                                    padding: const EdgeInsets.all(4),
                                    minimumSize: const Size(32, 32),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Total Fare
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Your Fare",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                "PKR ${totalFare.toStringAsFixed(0)}",
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Ride Schedule Selection (Compact)
                  Container(
                    padding: const EdgeInsets.all(14),
                    color: Colors.white,
                    margin: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Schedule Ride",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Current Ride Option
                        _buildScheduleOption(
                          title: "Ride Now",
                          subtitle: "Get a driver immediately",
                          value: "current",
                          isSelected: rideSchedule == "current",
                        ),
                        const SizedBox(height: 6),

                        // Scheduled Ride Option
                        _buildScheduleOption(
                          title: "Schedule for later",
                          subtitle: "Plan your ride in advance",
                          value: "scheduled",
                          isSelected: rideSchedule == "scheduled",
                        ),

                        // Show selected schedule details
                        if (rideSchedule == "current") ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Colors.blue.shade100),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.access_time,
                                  color: Colors.blue.shade600,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    "Ride Now - ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year} ${TimeOfDay.now().hour}:${TimeOfDay.now().minute.toString().padLeft(2, '0')}",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.blue.shade800,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        // Date & Time Picker (only for scheduled rides)
                        if (rideSchedule == "scheduled") ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: _selectDate,
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.grey.shade300,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}",
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                        const Icon(
                                          Icons.calendar_today,
                                          size: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: GestureDetector(
                                  onTap: _selectTime,
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.grey.shade300,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "${selectedTime.hour}:${selectedTime.minute.toString().padLeft(2, '0')}",
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                        const Icon(Icons.access_time, size: 16),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.purple.shade50,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Colors.purple.shade100),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.schedule,
                                  color: Color(0xFF6C0A5A),
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    "Scheduled for: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year} ${selectedTime.hour}:${selectedTime.minute.toString().padLeft(2, '0')}",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.purple.shade800,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Comments Section
                  Container(
                    padding: const EdgeInsets.all(14),
                    color: Colors.white,
                    margin: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Comments Header
                        Row(
                          children: [
                            const Text(
                              "Comments",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              onPressed: _showCommentDialog,
                              icon: const Icon(Icons.add_comment, size: 16),
                              style: IconButton.styleFrom(
                                padding: const EdgeInsets.all(4),
                                minimumSize: const Size(28, 28),
                              ),
                            ),
                          ],
                        ),

                        // Show comments list
                        if (comments.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          ...comments.asMap().entries.map((entry) {
                            final index = entry.key;
                            final comment = entry.value;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 4),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      comment,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => _removeComment(index),
                                    icon: const Icon(Icons.close, size: 14),
                                    padding: const EdgeInsets.all(2),
                                    constraints: const BoxConstraints(
                                      minWidth: 20,
                                      minHeight: 20,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ] else ...[
                          const SizedBox(height: 4),
                          Text(
                            "No comments added",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Continue Button
                  Container(
                    padding: const EdgeInsets.all(14),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6C0A5A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BookRideStep4(
                                pickup: widget.pickup,
                                destination: widget.destination,
                                pickupLatLng: widget.pickupLatLng,
                                destinationLatLng: widget.destinationLatLng,
                                rideType: widget.rideType,
                                numberOfPassengers: numberOfPassengers,
                                totalFare: totalFare,
                                rideSchedule: rideSchedule,
                                scheduledDate: rideSchedule == "scheduled"
                                    ? selectedDate
                                    : null,
                                scheduledTime: rideSchedule == "scheduled"
                                    ? selectedTime
                                    : null,
                                comments: comments,
                              ),
                            ),
                          );
                        },
                        child: const Text(
                          "Continue",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleOption({
    required String title,
    required String subtitle,
    required String value,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() {
          rideSchedule = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.purple.shade50 : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Color(0xFF6C0A5A) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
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
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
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
