// ignore_for_file: unused_local_variable, unused_element

import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SheRide Driver',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Color(0xFFf5f5f5),
      ),
      home: DriverHomePage(),
    );
  }
}

class DriverHomePage extends StatefulWidget {
  @override
  _DriverHomePageState createState() => _DriverHomePageState();
}

class _DriverHomePageState extends State<DriverHomePage> {
  bool _isOnline = false;
  String _status = "Offline";
  int _selectedIndex = 0;
  double _rating = 4.8;
  int _completedTrips = 127;
  double _earningsToday = 2450.0;

  // Initialize lists with empty values to avoid null
  List<Map<String, dynamic>> _rideRequests = [];
  List<Map<String, dynamic>> _upcomingRides = [];
  List<Map<String, dynamic>> _quickActions = [];

  @override
  void initState() {
    super.initState();
    // Initialize data in initState
    _initializeData();
  }

  void _initializeData() {
    // Mock ride requests
    _rideRequests = [
      {
        'id': '1',
        'passengerName': 'Warda Khan',
        'pickup': 'jail Road',
        'destination': 'District Jail Road',
        'distance': '12.5 km',
        'fare': 'Rs350',
        'time': '5 min',
        'rating': 4.9,
        'passengerImage': 'https://randomuser.me/api/portraits/women/32.jpg',
      },
      {
        'id': '2',
        'passengerName': 'Warda Gull',
        'pickup': 'lahore',
        'destination': 'Jail Road',
        'distance': '8.2 km',
        'fare': 'Rs 280',
        'time': '3 min',
        'rating': 4.7,
        'passengerImage': 'https://randomuser.me/api/portraits/women/44.jpg',
      },
    ];

    // Mock upcoming rides
    _upcomingRides = [
      {
        'time': '10:30 AM',
        'passenger': 'Mall Road',
        'pickup': 'Lahore OKara bypass',
        'type': 'Scheduled',
      },
    ];

    // Quick actions
    _quickActions = [
      {
        'icon': Icons.directions_car,
        'label': 'Go Online',
        'color': Colors.green,
      },
      {'icon': Icons.map, 'label': 'Navigation', 'color': Colors.blue},
      {'icon': Icons.receipt, 'label': 'Ride History', 'color': Colors.purple},
      {'icon': Icons.support, 'label': 'Support', 'color': Colors.orange},
      {
        'icon': Icons.local_gas_station,
        'label': 'Fuel Log',
        'color': Colors.red,
      },
      {'icon': Icons.car_repair, 'label': 'Vehicle', 'color': Colors.teal},
      {
        'icon': Icons.account_balance_wallet,
        'label': 'Earnings',
        'color': Colors.amber,
      },
      {'icon': Icons.settings, 'label': 'Settings', 'color': Colors.grey},
    ];
  }

  void _toggleOnlineStatus() {
    setState(() {
      _isOnline = !_isOnline;
      _status = _isOnline ? "Online - Accepting Rides" : "Offline";
    });
  }

  void _acceptRide(String rideId) {
    // Remove the accepted ride from the list
    setState(() {
      _rideRequests.removeWhere((ride) => ride['id'] == rideId);
    });

    // Show confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Ride accepted successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _rejectRide(String rideId) {
    setState(() {
      _rideRequests.removeWhere((ride) => ride['id'] == rideId);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Ride rejected'), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenWidth < 360;
    final isLargeScreen = screenWidth > 600;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: isSmallScreen ? 24 : 30,
              height: isSmallScreen ? 24 : 30,
              decoration: BoxDecoration(
                color: const Color(0xFF6C095A),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                Icons.directions_car,
                size: isSmallScreen ? 16 : 20,
                color: Colors.white,
              ),
            ),
            SizedBox(width: isSmallScreen ? 8 : 12),
            Text(
              'SheRide Driver',
              style: TextStyle(
                fontSize: isSmallScreen ? 16 : 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications, size: isSmallScreen ? 20 : 24),
            onPressed: () {},
          ),
          Padding(
            padding: EdgeInsets.only(right: isSmallScreen ? 8 : 16),
            child: CircleAvatar(
              radius: isSmallScreen ? 14 : 16,
              backgroundColor: Colors.grey[300],
              child: Icon(Icons.person, size: isSmallScreen ? 18 : 20),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: screenHeight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status Card
                _buildStatusCard(context),

                // Quick Stats
                _buildQuickStats(context),

                // Ride Requests (only when online) - Check if list exists and has items
                if (_isOnline && _rideRequests.isNotEmpty)
                  _buildRideRequests(context),

                // Upcoming Rides - Check if list exists and has items
                if (_upcomingRides.isNotEmpty) _buildUpcomingRides(context),

                // Quick Actions - Check if list exists and has items
                if (_quickActions.isNotEmpty) _buildQuickActionsGrid(context),

                // Earnings Summary
                _buildEarningsSummary(context),

                // Spacer for bottom padding
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context),
    );
  }

  Widget _buildStatusCard(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 360;

    return Container(
      margin: EdgeInsets.all(isSmallScreen ? 12 : 16),
      padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Driver Status',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 14 : 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    _status,
                    style: TextStyle(
                      fontSize: isSmallScreen ? 18 : 22,
                      fontWeight: FontWeight.bold,
                      color: _isOnline ? Colors.green : Colors.red,
                    ),
                  ),
                ],
              ),
              Switch.adaptive(
                value: _isOnline,
                onChanged: (value) {
                  setState(() {
                    _isOnline = value;
                    _status = _isOnline
                        ? "Online - Accepting Rides"
                        : "Offline";
                  });
                },
                activeColor: Colors.green,
              ),
            ],
          ),
          SizedBox(height: isSmallScreen ? 12 : 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(context, Icons.star, '$_rating', 'Rating'),
              _buildStatItem(
                context,
                Icons.directions_car,
                '$_completedTrips',
                'Trips',
              ),
              _buildStatItem(context, Icons.timer, '4.7', 'Avg Rating'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    final isSmallScreen = MediaQuery.of(context).size.width < 360;

    return Column(
      children: [
        Icon(
          icon,
          color: const Color(0xFF6C095A),
          size: isSmallScreen ? 24 : 30,
        ),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: isSmallScreen ? 16 : 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: isSmallScreen ? 10 : 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStats(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final padding = isSmallScreen ? 12.0 : 16.0;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: padding),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              context,
              Icons.account_balance_wallet,
              'Today\'s Earnings',
              'RS$_earningsToday',
              Colors.green,
            ),
          ),
          SizedBox(width: isSmallScreen ? 8 : 12),
          Expanded(
            child: _buildStatCard(
              context,
              Icons.today,
              'Online Hours',
              '6h 30m',
              const Color(0xFF6C095A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    IconData icon,
    String title,
    String value,
    Color color,
  ) {
    final isSmallScreen = MediaQuery.of(context).size.width < 360;

    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isSmallScreen ? 8 : 10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: isSmallScreen ? 18 : 22),
          ),
          SizedBox(width: isSmallScreen ? 8 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 10 : 12,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRideRequests(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 360;
    final padding = isSmallScreen ? 12.0 : 16.0;

    return Container(
      margin: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: isSmallScreen ? 8 : 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'New Ride Requests',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 16 : 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Chip(
                  label: Text('${_rideRequests.length} new'),
                  backgroundColor: Colors.orange[100],
                  labelStyle: TextStyle(fontSize: isSmallScreen ? 10 : 12),
                ),
              ],
            ),
          ),
          // Use a null-safe map and check for empty lists
          ..._rideRequests
              .map((ride) => _buildRideRequestCard(context, ride))
              .toList(),
        ],
      ),
    );
  }

  Widget _buildRideRequestCard(
    BuildContext context,
    Map<String, dynamic> ride,
  ) {
    final isSmallScreen = MediaQuery.of(context).size.width < 360;

    // Null-safe access to ride properties
    final passengerName = ride['passengerName']?.toString() ?? 'Passenger';
    final rating = ride['rating']?.toString() ?? '4.5';
    final fare = ride['fare']?.toString() ?? 'Rs0';
    final distance = ride['distance']?.toString() ?? '0 km';
    final pickup = ride['pickup']?.toString() ?? 'Location';
    final destination = ride['destination']?.toString() ?? 'Destination';
    final time = ride['time']?.toString() ?? '0 min';
    final rideId = ride['id']?.toString() ?? '';

    return Card(
      margin: EdgeInsets.only(bottom: isSmallScreen ? 8 : 12),
      child: Padding(
        padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: isSmallScreen ? 20 : 25,
                  backgroundColor: Colors.grey[300],
                  child: Icon(Icons.person, size: isSmallScreen ? 24 : 30),
                ),
                SizedBox(width: isSmallScreen ? 8 : 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        passengerName,
                        style: TextStyle(
                          fontSize: isSmallScreen ? 14 : 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.star,
                            color: Colors.amber,
                            size: isSmallScreen ? 14 : 16,
                          ),
                          SizedBox(width: 2),
                          Text(
                            rating,
                            style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      fare,
                      style: TextStyle(
                        fontSize: isSmallScreen ? 16 : 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    Text(
                      distance,
                      style: TextStyle(fontSize: isSmallScreen ? 10 : 12),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: isSmallScreen ? 8 : 12),
            _buildLocationRow(context, Icons.location_on, 'Pickup: $pickup'),
            SizedBox(height: isSmallScreen ? 4 : 8),
            Row(
              children: [
                Icon(
                  Icons.flag,
                  color: Colors.green,
                  size: isSmallScreen ? 16 : 18,
                ),
                SizedBox(width: isSmallScreen ? 4 : 8),
                Expanded(
                  child: Text(
                    'Destination: $destination',
                    style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(Icons.access_time, size: isSmallScreen ? 16 : 18),
                SizedBox(width: 2),
                Text(
                  '$time away',
                  style: TextStyle(fontSize: isSmallScreen ? 10 : 12),
                ),
              ],
            ),
            SizedBox(height: isSmallScreen ? 12 : 16),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: isSmallScreen ? 40 : 48,
                    child: ElevatedButton(
                      onPressed: () => _rejectRide(rideId),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[200],
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Reject',
                        style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: isSmallScreen ? 8 : 12),
                Expanded(
                  child: SizedBox(
                    height: isSmallScreen ? 40 : 48,
                    child: ElevatedButton(
                      onPressed: () => _acceptRide(rideId),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C095A),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Accept Ride',
                        style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationRow(BuildContext context, IconData icon, String text) {
    final isSmallScreen = MediaQuery.of(context).size.width < 360;

    return Row(
      children: [
        Icon(
          icon,
          color: const Color(0xFF6C095A),
          size: isSmallScreen ? 16 : 18,
        ),
        SizedBox(width: isSmallScreen ? 4 : 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildUpcomingRides(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 360;
    final padding = isSmallScreen ? 12.0 : 16.0;

    return Container(
      margin: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: isSmallScreen ? 8 : 12),
            child: Text(
              'Upcoming Rides',
              style: TextStyle(
                fontSize: isSmallScreen ? 16 : 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // Null-safe map iteration
          ..._upcomingRides
              .map((ride) => _buildUpcomingRideCard(context, ride))
              .toList(),
        ],
      ),
    );
  }

  Widget _buildUpcomingRideCard(
    BuildContext context,
    Map<String, dynamic> ride,
  ) {
    final isSmallScreen = MediaQuery.of(context).size.width < 360;

    // Null-safe access
    final passenger = ride['passenger']?.toString() ?? 'Passenger';
    final pickup = ride['pickup']?.toString() ?? 'Location';
    final time = ride['time']?.toString() ?? 'Time';
    final type = ride['type']?.toString() ?? 'Regular';

    return Card(
      margin: EdgeInsets.only(bottom: isSmallScreen ? 8 : 12),
      child: Padding(
        padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
              decoration: BoxDecoration(
                color: const Color(0xFF6C095A).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.schedule,
                color: const Color(0xFF6C095A),
                size: isSmallScreen ? 18 : 22,
              ),
            ),
            SizedBox(width: isSmallScreen ? 12 : 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    passenger,
                    style: TextStyle(
                      fontSize: isSmallScreen ? 14 : 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Pickup: $pickup',
                    style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Time: $time',
                    style: TextStyle(fontSize: isSmallScreen ? 11 : 13),
                  ),
                ],
              ),
            ),
            Chip(
              label: Text(
                type,
                style: TextStyle(fontSize: isSmallScreen ? 10 : 12),
              ),
              backgroundColor: type == 'Scheduled'
                  ? Colors.orange[100]
                  : const Color.fromARGB(255, 207, 59, 180),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionsGrid(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isLargeScreen = screenWidth > 600;
    final padding = isSmallScreen ? 12.0 : 16.0;

    return Container(
      margin: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: isSmallScreen ? 8 : 12),
            child: Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: isSmallScreen ? 16 : 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isLargeScreen ? 4 : 3,
              crossAxisSpacing: isSmallScreen ? 8 : 12,
              mainAxisSpacing: isSmallScreen ? 8 : 12,
              childAspectRatio: 0.9,
            ),
            itemCount: _quickActions.length,
            itemBuilder: (context, index) {
              final action = _quickActions[index];
              final icon = action['icon'] as IconData? ?? Icons.error;
              final label = action['label']?.toString() ?? 'Action';
              final color = action['color'] as Color? ?? Colors.grey;

              return GestureDetector(
                onTap: () {
                  if (index == 0) {
                    setState(() {
                      _isOnline = !_isOnline;
                      _status = _isOnline
                          ? "Online - Accepting Rides"
                          : "Offline";
                    });
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.all(isSmallScreen ? 10 : 12),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          icon,
                          color: color,
                          size: isSmallScreen ? 22 : 28,
                        ),
                      ),
                      SizedBox(height: isSmallScreen ? 4 : 8),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: isSmallScreen ? 10 : 12,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEarningsSummary(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 360;
    final padding = isSmallScreen ? 12.0 : 16.0;

    return Container(
      margin: EdgeInsets.all(padding),
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: isSmallScreen ? 8 : 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Earnings Summary',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 16 : 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: Text(
                    'View Details',
                    style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildEarningItem(context, 'Today', 'Rs2,450', Colors.green),
              _buildEarningItem(
                context,
                'This Week',
                'Rs16,800',
                const Color(0xFF6C095A),
              ),
              _buildEarningItem(
                context,
                'This Month',
                'Rs58,400',
                Colors.purple,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEarningItem(
    BuildContext context,
    String period,
    String amount,
    Color color,
  ) {
    final isSmallScreen = MediaQuery.of(context).size.width < 360;

    return Column(
      children: [
        Text(
          period,
          style: TextStyle(
            fontSize: isSmallScreen ? 12 : 14,
            color: Colors.grey[600],
          ),
        ),
        SizedBox(height: 4),
        Text(
          amount,
          style: TextStyle(
            fontSize: isSmallScreen ? 14 : 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 360;

    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      selectedItemColor: const Color(0xFF6C095A),
      unselectedItemColor: Colors.grey[600],
      selectedLabelStyle: TextStyle(fontSize: isSmallScreen ? 10 : 12),
      unselectedLabelStyle: TextStyle(fontSize: isSmallScreen ? 10 : 12),
      iconSize: isSmallScreen ? 20 : 24,
      onTap: (index) {
        setState(() {
          _selectedIndex = index;
        });
      },
      type: BottomNavigationBarType.fixed,
      items: [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Trips'),
        BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Earnings'),
        BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
      ],
    );
  }
}
