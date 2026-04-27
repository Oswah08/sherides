import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'paymentpage.dart';


class SelectDriverPage extends StatefulWidget {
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

  const SelectDriverPage({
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
  });

  @override
  State<SelectDriverPage> createState() => _SelectDriverPageState();
}

class _SelectDriverPageState extends State<SelectDriverPage> {
  List<Driver> availableDrivers = [];
  Driver? selectedDriver;

  @override
  void initState() {
    super.initState();
    _loadDrivers();
  }

  void _loadDrivers() {
    // Simulate drivers data
    setState(() {
      availableDrivers = [
        Driver(
          id: '1',
          name: 'Amara Khan',
          rating: 4.8,
          carModel: 'Toyota Corolla 2022',
          carNumber: 'ABC-123',
          eta: '5 min',
          imageUrl: 'assets/images/driver1.jpg',
          carImageUrl: 'assets/images/car.jpg',
          fare: widget.totalFare,
          totalRides: 1247,
          languages: ['Urdu', 'English'],
        ),
        Driver(
          id: '2',
          name: 'Uzma Ali',
          rating: 4.9,
          carModel: 'Honda City 2023',
          carNumber: 'XYZ-789',
          eta: '7 min',
          imageUrl: 'assets/images/driver2.jpg',
          carImageUrl: 'assets/images/car2.jpg',
          fare: widget.totalFare,
          totalRides: 892,
          languages: ['Urdu', 'Punjabi'],
        ),
        Driver(
          id: '3',
          name: 'Bilqees Ahmed',
          rating: 4.7,
          carModel: 'Suzuki Swift 2021',
          carNumber: 'DEF-456',
          eta: '3 min',
          imageUrl: 'assets/images/driver3.jpg',
          carImageUrl: 'assets/images/singlecar.jpg',
          fare: widget.totalFare,
          totalRides: 1563,
          languages: ['Urdu', 'Sindhi'],
        ),
        Driver(
          id: '4',
          name: 'Zainab Malik',
          rating: 4.6,
          carModel: 'Toyota Yaris 2020',
          carNumber: 'GHI-789',
          eta: '8 min',
          imageUrl: 'assets/images/driver4.png',
          carImageUrl: 'assets/images/car3.jpg',
          fare: widget.totalFare,
          totalRides: 734,
          languages: ['Urdu', 'English'],
        ),
      ];
    });
  }

  void _selectDriver(Driver driver) {
    setState(() {
      selectedDriver = driver;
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

  void _proceedToPayment() {
    // Store in local variable for safety
    final currentDriver = selectedDriver;

    if (currentDriver == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a driver to continue'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentPage(
          driver: currentDriver,
          pickup: widget.pickup,
          destination: widget.destination,
          totalFare: widget.totalFare,
          rideType: widget.rideType,
          numberOfPassengers: widget.numberOfPassengers,
          wantsRecurringRide: widget.wantsRecurringRide,
          recurrenceType: widget.recurrenceType,
          recurrenceCount: widget.recurrenceCount,
          rideSchedule: widget.rideSchedule,
          scheduledDate: widget.scheduledDate,
          scheduledTime: widget.scheduledTime,
          comment: widget.comment,
        ),
      ),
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
        title: const Text("Select Driver"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Selected Driver & Proceed Button (Fixed at top)
          if (selectedDriver != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade300,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    "Selected: ${selectedDriver!.name}",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.purple,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "ETA: ${selectedDriver!.eta} • PKR ${selectedDriver!.fare.toStringAsFixed(0)}",
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),

                  // Recurring Ride Info
                  if (widget.wantsRecurringRide) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.purple.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.repeat,
                            size: 14,
                            color: Colors.purple.shade600,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _getRecurrenceText(),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.purple.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 10),
                  SizedBox(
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
                      onPressed: _proceedToPayment,
                      child: const Text(
                        "Confirm & Proceed to Payment",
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

          // Main Content with Scrolling
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Ride Summary Card with Purple Border
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF6C0A5A),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.shade200,
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Ride Locations
                        Row(
                          children: [
                            const Icon(
                              Icons.my_location,
                              color: Color(0xFF6C0A5A),
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                widget.pickup,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Column(
                            children: [
                              SizedBox(height: 4),
                              Icon(
                                Icons.more_vert,
                                size: 12,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 4),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              color: Colors.red,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                widget.destination,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Divider(color: Colors.grey.shade300),

                        // Schedule and Recurrence Info
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "${widget.rideType} Ride • ${widget.numberOfPassengers} Passenger${widget.numberOfPassengers > 1 ? 's' : ''}",
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                Text(
                                  "PKR ${widget.totalFare.toStringAsFixed(0)}",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(
                                  Icons.schedule,
                                  size: 14,
                                  color: Colors.blue.shade600,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    _getScheduleText(),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.blue.shade600,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (widget.wantsRecurringRide) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.repeat,
                                    size: 14,
                                    color: Color(0xFF6C0A5A),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      _getRecurrenceText(),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.purple.shade600,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            if (widget.comment.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.comment,
                                    size: 14,
                                    color: Colors.orange.shade600,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      "Note: ${widget.comment}",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.orange.shade600,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Available Drivers Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.directions_car,
                          color: Colors.green,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          "Available Drivers",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            "${availableDrivers.length} found",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green.shade800,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Drivers List with reduced width
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: availableDrivers.length,
                      itemBuilder: (context, index) {
                        final driver = availableDrivers[index];
                        return _buildDriverCard(driver);
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDriverCard(Driver driver) {
    final isSelected = selectedDriver?.id == driver.id;

    return GestureDetector(
      onTap: () => _selectDriver(driver),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12), // Reduced padding
        decoration: BoxDecoration(
          color: isSelected ? Colors.purple.shade50 : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Color(0xFF6C0A5A) : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Driver Image and Rating
            Column(
              children: [
                // Driver Image (Reduced size)
                Container(
                  width: 60, // Reduced from 70
                  height: 60, // Reduced from 70
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey.shade200,
                    image: const DecorationImage(
                      image: AssetImage('assets/images/driver3.jpg'),
                      fit: BoxFit.cover,
                    ),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                ),
                const SizedBox(height: 4), // Reduced spacing
                // Rating
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6, // Reduced padding
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.amber.shade200),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.star,
                        size: 12,
                        color: Colors.amber.shade600,
                      ), // Reduced icon size
                      const SizedBox(width: 2),
                      Text(
                        driver.rating.toString(),
                        style: TextStyle(
                          fontSize: 11, // Reduced font size
                          fontWeight: FontWeight.bold,
                          color: Colors.amber.shade800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(width: 10), // Reduced spacing
            // Driver Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    driver.name,
                    style: const TextStyle(
                      fontSize: 16, // Reduced font size
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2), // Reduced spacing
                  Text(
                    driver.carModel,
                    style: TextStyle(
                      fontSize: 13, // Reduced font size
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    driver.carNumber,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ), // Reduced font size
                  ),
                  const SizedBox(height: 4), // Reduced spacing
                  Row(
                    children: [
                      Icon(
                        Icons.person,
                        size: 12,
                        color: Colors.grey.shade600,
                      ), // Reduced icon size
                      const SizedBox(width: 2), // Reduced spacing
                      Text(
                        "${driver.totalRides} rides",
                        style: TextStyle(
                          fontSize: 11, // Reduced font size
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(width: 8), // Reduced spacing
                      Icon(
                        Icons.language,
                        size: 12, // Reduced icon size
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 2), // Reduced spacing
                      Flexible(
                        child: Text(
                          driver.languages.join(', '),
                          style: TextStyle(
                            fontSize: 11, // Reduced font size
                            color: Colors.grey.shade600,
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

            // ETA, Car Image and Fare
            Column(
              children: [
                // Car Image (Reduced size)
                Container(
                  width: 50, // Reduced from 60
                  height: 30, // Reduced from 35
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: Colors.grey.shade100,
                    image: const DecorationImage(
                      image: AssetImage('assets/images/car3.jpg'),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 6), // Reduced spacing
                // ETA
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8, // Reduced padding
                    vertical: 4, // Reduced padding
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Text(
                    driver.eta,
                    style: TextStyle(
                      fontSize: 12, // Reduced font size
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade800,
                    ),
                  ),
                ),
                const SizedBox(height: 4), // Reduced spacing
                // Fare
                Text(
                  "PKR ${driver.fare.toStringAsFixed(0)}",
                  style: const TextStyle(
                    fontSize: 13, // Reduced font size
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class Driver {
  final String id;
  final String name;
  final double rating;
  final String carModel;
  final String carNumber;
  final String eta;
  final String imageUrl;
  final String carImageUrl;
  final double fare;
  final int totalRides;
  final List<String> languages;

  Driver({
    required this.id,
    required this.name,
    required this.rating,
    required this.carModel,
    required this.carNumber,
    required this.eta,
    required this.imageUrl,
    required this.carImageUrl,
    required this.fare,
    required this.totalRides,
    required this.languages,
  });
}
