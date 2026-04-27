import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'book_ride_step5.dart';

class BookRideStep4 extends StatefulWidget {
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
  final List<String> comments;

  const BookRideStep4({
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
    required this.comments,
  });

  @override
  State<BookRideStep4> createState() => _BookRideStep4State();
}

class _BookRideStep4State extends State<BookRideStep4> {
  bool wantsRecurringRide = false;
  String recurrenceType = "none"; // "none", "daily", "weekly", "monthly"
  int recurrenceCount = 1;

  List<String> recurrenceOptions = ["Daily", "Weekly", "Monthly"];

  Map<String, String> recurrenceDescriptions = {
    "Daily": "Repeat every day",
    "Weekly": "Repeat every week",
    "Monthly": "Repeat every month",
  };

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
          // Step Indicator
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            color: Colors.white,
            child: Column(
              children: [
                const Text(
                  "Step 4 of 5",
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
                    value: 0.8,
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

          // Main Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Ride Summary Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.shade300,
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Ride Summary",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF6C0A5A),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildSummaryRow("From", widget.pickup),
                        _buildSummaryRow("To", widget.destination),
                        _buildSummaryRow("Ride Type", widget.rideType),
                        _buildSummaryRow(
                          "Passengers",
                          "${widget.numberOfPassengers}",
                        ),
                        _buildSummaryRow(
                          "Schedule",
                          widget.rideSchedule == "current"
                              ? "Ride Now"
                              : "${widget.scheduledDate?.day}/${widget.scheduledDate?.month}/${widget.scheduledDate?.year} ${widget.scheduledTime?.hour}:${widget.scheduledTime?.minute.toString().padLeft(2, '0')}",
                        ),
                        const Divider(height: 20),
                        _buildSummaryRow(
                          "Total Fare",
                          "PKR ${widget.totalFare.toStringAsFixed(0)}",
                          isBold: true,
                          valueColor: Colors.green,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Recurring Ride Option
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.shade300,
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Recurring Ride",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF6C0A5A),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Set this ride to repeat automatically",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Toggle Switch
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Make this a recurring ride",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Switch(
                              value: wantsRecurringRide,
                              onChanged: (value) {
                                setState(() {
                                  wantsRecurringRide = value;
                                  if (!value) {
                                    recurrenceType = "none";
                                  }
                                });
                              },
                              activeColor: const Color(0xFF6C0A5A),
                            ),
                          ],
                        ),

                        // Recurrence Options (only show if recurring is enabled)
                        if (wantsRecurringRide) ...[
                          const SizedBox(height: 16),
                          const Text(
                            "Repeat every:",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Recurrence Type Selection
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: recurrenceOptions.map((option) {
                              bool isSelected =
                                  recurrenceType.toLowerCase() ==
                                  option.toLowerCase();
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    recurrenceType = option.toLowerCase();
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? Colors.purple.shade50
                                        : Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isSelected
                                          ? const Color(0xFF6C0A5A)
                                          : Colors.transparent,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        option,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: isSelected
                                              ? const Color(0xFF6C0A5A)
                                              : Colors.grey.shade800,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        recurrenceDescriptions[option]!,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),

                          // Number of Recurrences
                          const SizedBox(height: 16),
                          const Text(
                            "Number of recurrences:",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              IconButton(
                                onPressed: recurrenceCount > 1
                                    ? () {
                                        setState(() {
                                          recurrenceCount--;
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
                              const SizedBox(width: 8),
                              Text(
                                "$recurrenceCount",
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: recurrenceCount < 30
                                    ? () {
                                        setState(() {
                                          recurrenceCount++;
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
                              const SizedBox(width: 8),
                              Text(
                                "times",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),

                          // Recurrence Summary
                          if (recurrenceType != "none") ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.blue.shade100),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.repeat,
                                    color: Colors.blue.shade600,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      "This ride will repeat $recurrenceType for $recurrenceCount times",
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.blue.shade800,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ] else ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: Colors.grey.shade600,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    "This is a one-time ride only",
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade700,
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

                  const SizedBox(height: 30),

                  // Continue Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C0A5A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookRideStep5(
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
                              comments: widget.comments,
                              wantsRecurringRide: wantsRecurringRide,
                              recurrenceType: recurrenceType,
                              recurrenceCount: recurrenceCount,
                              comment: '',
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        "Find Drivers",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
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

  Widget _buildSummaryRow(
    String label,
    String value, {
    bool isBold = false,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: valueColor ?? Colors.grey.shade800,
            ),
          ),
        ],
      ),
    );
  }
}
