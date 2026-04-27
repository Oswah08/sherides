// ignore_for_file: unused_local_variable
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../shared/services/user_service.dart';
import '../../shared/services/history_service.dart';

class HistoryPage extends StatefulWidget {
  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final HistoryService historyService = HistoryService();
  List<dynamic> historyList = [];
  List<dynamic> upcomingList = [];
  bool isLoading = true;
  bool showHistory = true;

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    // Don't show loading if we're just refreshing after cancel
    if (!isLoading) {
      setState(() {
        isLoading = true;
      });
    }

    final firebaseUser = FirebaseAuth.instance.currentUser;
    String uid = firebaseUser?.uid ?? UserService.instance.uid ?? '';
    if (uid.isEmpty) {
      setState(() => isLoading = false);
      return;
    }
    print("Loading history for user: $uid");

    try {
      final historyResult = await historyService.getHistory(uid);
      final upcomingResult = await historyService.getUpcomingRides(uid);

      print("History API Response: $historyResult");
      print("Upcoming API Response: $upcomingResult");

      setState(() {
        historyList = historyResult;
        upcomingList = upcomingResult;
        isLoading = false;

        // AUTO-SWITCH TO UPCOMING IF NO HISTORY BUT HAVE UPCOMING RIDES
        if (historyList.isEmpty && upcomingList.isNotEmpty) {
          showHistory = false;
        }
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print("Error loading history: $e");
    }
  }

  // NEW: Cancel ride function
  // UPDATED: Cancel ride function with immediate refresh
  Future<void> _cancelRide(String rideId) async {
    try {
      setState(() {
        isLoading = true; // Show loading immediately
      });

      final success = await historyService.cancelRide(rideId);

      if (success) {
        // Reload data to reflect changes
        await loadHistory();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ride cancelled successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        setState(() {
          isLoading = false; // Hide loading on error
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to cancel ride'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        isLoading = false; // Hide loading on error
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error cancelling ride: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _toggleView(bool isHistory) {
    setState(() {
      showHistory = isHistory;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Text(
              'My rides',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF1E1E1E),
                fontSize: 24,
                fontFamily: 'Inria Serif',
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 20),
            _buildTabs(),
            _tabIndicator(),
            SizedBox(height: 20),
            _monthText(),
            SizedBox(height: 16),
            Expanded(
              child: isLoading
                  ? Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF6C095A),
                      ),
                    )
                  : _buildContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final List<dynamic> currentList = showHistory ? historyList : upcomingList;

    if (currentList.isEmpty) {
      return Center(
        child: Text(
          showHistory ? "No ride history found" : "No upcoming rides",
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16),
      itemCount: currentList.length,
      itemBuilder: (context, index) {
        final ride = currentList[index];
        return Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: _buildRideCard(ride),
        );
      },
    );
  }

  Widget _buildRideCard(Map<String, dynamic> ride) {
    final String fromLocation = ride["from"] ?? "Unknown";
    final String toLocation = ride["to"] ?? "Unknown";
    final dynamic priceValue = ride["price"] ?? 0;
    final String price =
        "PKR ${priceValue is String ? priceValue : priceValue.toString()}";
    final String status = ride["status"]?.toString().toLowerCase() ?? "";
    final String driverName = ride["driverName"] ?? "Unknown Driver";
    final String rideId = ride["id"] ?? "";

    final String displayTime = _getDisplayTime(ride);
    final bool isCompleted = status == "completed" || status == "success";
    final bool isCancelled = status == "cancelled" || status == "cancel";
    final bool isPending = status == "pending";

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        minHeight: 160, // Minimum height to ensure content fits
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Color(0xA06C095A)),
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Driver Info
            Row(
              children: [
                Icon(Icons.person, size: 16, color: Color(0xFF6C095A)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Driver: $driverName",
                    style: TextStyle(
                      color: Color(0xFF6C095A),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: 8),

                // UPDATED: Delete icon and status badge in same row, properly aligned
                if (isPending && !showHistory)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () =>
                            _showCancelConfirmation(rideId, driverName),
                        child: Container(
                          padding: EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(status),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          status.toUpperCase(),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(status),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      status.toUpperCase(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),

            SizedBox(height: 12),

            // From Location
            Row(
              children: [
                _dot(false),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "From: $fromLocation",
                    style: TextStyle(color: Color(0x7A090008), fontSize: 16),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
                Text(
                  price,
                  style: TextStyle(
                    color: Color(0x7A090008),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            SizedBox(height: 2),

            // UPDATED: Centered vertical line between From and To
            Row(
              children: [
                SizedBox(width: 10), // Align with the center of dots
                Container(height: 20, width: 2, color: Color(0x7A090008)),
              ],
            ),

            SizedBox(height: 2),

            // To Location
            Row(
              children: [
                _dot(isCompleted),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "To: $toLocation",
                    style: TextStyle(color: Color(0x7A090008), fontSize: 16),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
              ],
            ),

            SizedBox(height: 12),

            // Date/Time, Type and Cancel Icon
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: Color(0xFFF34849)),
                SizedBox(width: 4),
                Expanded(
                  child: Text(
                    displayTime,
                    style: TextStyle(color: Color(0xFFF34849), fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: 8),
                Text(
                  ride["scheduledDate"] != null ? "Scheduled" : "Instant",
                  style: TextStyle(color: Color(0xFF6C095A), fontSize: 14),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // NEW: Show cancellation confirmation dialog
  void _showCancelConfirmation(String rideId, String driverName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Cancel Ride?'),
          content: Text(
            'Are you sure you want to cancel your ride with $driverName?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('No', style: TextStyle(color: Color(0xFF6C095A))),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _cancelRide(rideId);
              },
              child: Text('Yes, Cancel', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  // UPDATED: Better date/time handling
  String _getDisplayTime(Map<String, dynamic> ride) {
    // Try scheduled date first
    if (ride["scheduledDate"] != null &&
        ride["scheduledDate"].toString().isNotEmpty) {
      try {
        final scheduledDate = DateTime.parse(ride["scheduledDate"].toString());
        final scheduledTime = ride["scheduledTime"] ?? "";
        return "${scheduledDate.day}/${scheduledDate.month}/${scheduledDate.year} $scheduledTime";
      } catch (e) {
        print("Error parsing scheduled date: $e");
      }
    }

    // Fallback to createdAt
    final createdAt = ride["createdAt"]?.toString() ?? "";
    if (createdAt.isNotEmpty) {
      try {
        final dt = DateTime.parse(createdAt);
        return "${dt.hour}:${dt.minute.toString().padLeft(2, '0')} ${dt.day}/${dt.month}/${dt.year}";
      } catch (e) {
        print("Error parsing createdAt: $e");
      }
    }

    // Final fallback
    return "Time not available";
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'success':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
      case 'cancel':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => _toggleView(false),
              child: Container(
                height: 49,
                decoration: BoxDecoration(
                  color: showHistory ? Color(0xFFFFCDF5) : Color(0xFF6C095A),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Center(
                  child: Text(
                    "Upcoming",
                    style: TextStyle(
                      color: showHistory ? Color(0xFF6C095A) : Colors.white,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              onTap: () => _toggleView(true),
              child: Container(
                height: 49,
                decoration: BoxDecoration(
                  color: showHistory ? Color(0xFF6C095A) : Color(0xFFFFCDF5),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Center(
                  child: Text(
                    "History",
                    style: TextStyle(
                      color: showHistory ? Colors.white : Color(0xFF6C095A),
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // UPDATED: Fixed tab indicator alignment - centered below each tab
  Widget _tabIndicator() {
    return Padding(
      padding: EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 3.5,
              child: Center(
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  width: showHistory ? 0 : 58,
                  height: 3.5,
                  decoration: BoxDecoration(
                    color: Color(0xFF6C095A),
                    borderRadius: BorderRadius.circular(21),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 3.5,
              child: Center(
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  width: showHistory ? 58 : 0,
                  height: 3.5,
                  decoration: BoxDecoration(
                    color: Color(0xFF6C095A),
                    borderRadius: BorderRadius.circular(21),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // UPDATED: Header with logo image instead of text
  Widget _buildHeader() {
    return Container(
      height: 100,
      child: Stack(
        children: [
          Positioned(
            left: 16,
            top: 16,
            child: IconButton(
              icon: Icon(Icons.arrow_back, color: Color(0xFF6C095A)),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          Center(
            child: Image.asset(
              'assets/images/logo2.png', // Make sure this path is correct for your project
              height: 200, // Adjust height as needed
              width: 200, // Adjust width as needed
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }

  Widget _monthText() {
    return Padding(
      padding: const EdgeInsets.only(left: 16),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          showHistory ? "This month" : "Upcoming rides",
          style: TextStyle(color: Color(0xFF1E1E1E), fontSize: 15),
        ),
      ),
    );
  }

  Widget _dot(bool filled) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: filled ? Color(0xFF6C095A) : null,
        shape: BoxShape.circle,
        border: Border.all(color: Color(0x7A090008)),
      ),
      child: filled ? Icon(Icons.check, size: 14, color: Colors.white) : null,
    );
  }
}
