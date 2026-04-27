import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'book_ride.dart';

class SearchLocationPage extends StatefulWidget {
  const SearchLocationPage({super.key});

  @override
  State<SearchLocationPage> createState() => _SearchLocationPageState();
}

class _SearchLocationPageState extends State<SearchLocationPage> {
  final TextEditingController pickupController = TextEditingController();
  final TextEditingController destinationController = TextEditingController();

  String? selectedPickup;
  String? selectedDestination;

  double? selectedPickupLat;
  double? selectedPickupLon;

  double? selectedDestinationLat;
  double? selectedDestinationLon;

  List<Map<String, dynamic>> searchResults = [];

  bool isPickupActive = false;
  bool isDestinationActive = false;

  Timer? _debounceTimer;
  bool _isLoading = false;

  @override
  void dispose() {
    pickupController.dispose();
    destinationController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  // ------------------- SEARCH FUNCTION WITH NOMINATIM API -------------------
  Future<void> searchLocation(String query, bool isPickup) async {
    if (query.isEmpty) {
      setState(() {
        searchResults = [];
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final encodedQuery = Uri.encodeComponent("$query, Lahore, Pakistan");
      final url = Uri.parse(
        "https://nominatim.openstreetmap.org/search?"
        "q=$encodedQuery"
        "&format=json"
        "&limit=15"
        "&countrycodes=pk",
      );

      final response = await http
          .get(url, headers: {'User-Agent': 'RideBookingApp/1.0'})
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        final results = data.map<Map<String, dynamic>>((item) {
          String name = item['display_name'] ?? 'Unknown';
          if (name.contains(',')) {
            name = name.split(',')[0];
          }

          return {
            "name": name,
            "lat": double.parse(item['lat']),
            "lon": double.parse(item['lon']),
          };
        }).toList();

        setState(() {
          searchResults = results;
          isPickupActive = isPickup;
          isDestinationActive = !isPickup;
          _isLoading = false;
        });
      } else {
        setState(() {
          searchResults = [];
          _isLoading = false;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Search failed. Please try again."),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      print("Search error: $e");
      setState(() {
        searchResults = [];
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Network error. Please check connection."),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void onSearchChanged(String value, bool isPickup) {
    if (_debounceTimer?.isActive ?? false) {
      _debounceTimer?.cancel();
    }

    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      searchLocation(value, isPickup);
    });
  }

  void tryNavigateToBookRide() {
    if (selectedPickup != null &&
        selectedDestination != null &&
        selectedPickupLat != null &&
        selectedDestinationLat != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BookRidePage(
            pickup: selectedPickup!,
            destination: selectedDestination!,
            pickupLatLng: LatLng(selectedPickupLat!, selectedPickupLon!),
            destinationLatLng: LatLng(
              selectedDestinationLat!,
              selectedDestinationLon!,
            ),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Please select both pickup and destination"),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  // Responsive padding method
  EdgeInsets getResponsivePadding(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 1200) {
      // Large tablets and desktop
      return const EdgeInsets.all(40);
    } else if (screenWidth > 800) {
      // Medium tablets
      return const EdgeInsets.all(30);
    } else {
      // Mobile phones
      return const EdgeInsets.all(20);
    }
  }

  // Responsive font size method
  double getResponsiveFontSize(BuildContext context, double baseSize) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 1200) {
      return baseSize * 1.2;
    } else if (screenWidth > 800) {
      return baseSize * 1.1;
    }
    return baseSize;
  }

  // Responsive icon size method
  double getResponsiveIconSize(BuildContext context, double baseSize) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 1200) {
      return baseSize * 1.3;
    } else if (screenWidth > 800) {
      return baseSize * 1.15;
    }
    return baseSize;
  }

  @override
  Widget build(BuildContext context) {
    final responsivePadding = getResponsivePadding(context);
    final titleFontSize = getResponsiveFontSize(context, 16);
    final hintFontSize = getResponsiveFontSize(context, 14);
    final resultFontSize = getResponsiveFontSize(context, 15);
    final emptyStateFontSize = getResponsiveFontSize(context, 16);

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(
          "Search Location",
          style: TextStyle(fontSize: getResponsiveFontSize(context, 20)),
        ),
        foregroundColor: Colors.white,
        backgroundColor: const Color(0xFF6C0A5A),
        toolbarHeight: MediaQuery.of(context).size.width > 800 ? 80 : 56,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: responsivePadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Pickup Location
                    Text(
                      "Pickup Location",
                      style: TextStyle(
                        fontSize: titleFontSize,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: MediaQuery.of(context).size.height * 0.01),

                    // Pickup Field
                    TextField(
                      controller: pickupController,
                      style: TextStyle(fontSize: hintFontSize),
                      decoration: InputDecoration(
                        hintText: "Search your pickup point",
                        hintStyle: TextStyle(fontSize: hintFontSize),
                        prefixIcon: Icon(
                          Icons.my_location,
                          color: const Color(0xFF6C0A5A),
                          size: getResponsiveIconSize(context, 24),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: const Color(0xFF6C0A5A),
                            width: 1.5,
                          ),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: MediaQuery.of(context).size.width * 0.04,
                          vertical: MediaQuery.of(context).size.height * 0.02,
                        ),
                      ),
                      onChanged: (value) => onSearchChanged(value, true),
                    ),

                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.025,
                    ),

                    // Destination
                    Text(
                      "Destination",
                      style: TextStyle(
                        fontSize: titleFontSize,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: MediaQuery.of(context).size.height * 0.01),

                    // Destination Field
                    TextField(
                      controller: destinationController,
                      style: TextStyle(fontSize: hintFontSize),
                      decoration: InputDecoration(
                        hintText: "Search your destination",
                        hintStyle: TextStyle(fontSize: hintFontSize),
                        prefixIcon: Icon(
                          Icons.location_on,
                          color: Colors.red,
                          size: getResponsiveIconSize(context, 24),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.red, width: 1.5),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: MediaQuery.of(context).size.width * 0.04,
                          vertical: MediaQuery.of(context).size.height * 0.02,
                        ),
                      ),
                      onChanged: (value) => onSearchChanged(value, false),
                    ),

                    SizedBox(height: MediaQuery.of(context).size.height * 0.03),

                    // Results Section
                    if (_isLoading)
                      Center(
                        child: Padding(
                          padding: EdgeInsets.all(
                            MediaQuery.of(context).size.height * 0.03,
                          ),
                          child: Column(
                            children: [
                              CircularProgressIndicator(
                                color: const Color(0xFF6C0A5A),
                                strokeWidth: getResponsiveIconSize(context, 3),
                              ),
                              SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.015,
                              ),
                              Text(
                                "Searching locations...",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: hintFontSize,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (searchResults.isNotEmpty)
                      Container(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.5,
                        ),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: searchResults.length,
                          itemBuilder: (context, index) {
                            final data = searchResults[index];
                            return ListTile(
                              leading: Icon(
                                Icons.location_pin,
                                color: const Color(0xFF6C0A5A),
                                size: getResponsiveIconSize(context, 30),
                              ),
                              title: Text(
                                data["name"],
                                style: TextStyle(
                                  fontSize: resultFontSize,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal:
                                    MediaQuery.of(context).size.width * 0.02,
                                vertical:
                                    MediaQuery.of(context).size.height * 0.01,
                              ),
                              onTap: () {
                                setState(() {
                                  if (isPickupActive) {
                                    selectedPickup = data["name"];
                                    selectedPickupLat = data["lat"];
                                    selectedPickupLon = data["lon"];
                                    pickupController.text = data["name"];
                                  } else {
                                    selectedDestination = data["name"];
                                    selectedDestinationLat = data["lat"];
                                    selectedDestinationLon = data["lon"];
                                    destinationController.text = data["name"];
                                  }
                                  searchResults = [];
                                  _isLoading = false;
                                });

                                if (selectedPickup != null &&
                                    selectedDestination != null) {
                                  tryNavigateToBookRide();
                                }
                              },
                            );
                          },
                        ),
                      )
                    else if (searchResults.isEmpty &&
                        (pickupController.text.isNotEmpty ||
                            destinationController.text.isNotEmpty))
                      Center(
                        child: Padding(
                          padding: EdgeInsets.all(
                            MediaQuery.of(context).size.height * 0.05,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.location_searching,
                                size: getResponsiveIconSize(context, 64),
                                color: Colors.grey.shade400,
                              ),
                              SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.02,
                              ),
                              Text(
                                "No locations found",
                                style: TextStyle(
                                  fontSize: emptyStateFontSize,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.01,
                              ),
                              Text(
                                "Try a different search term",
                                style: TextStyle(
                                  fontSize: hintFontSize,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Center(
                        child: Padding(
                          padding: EdgeInsets.all(
                            MediaQuery.of(context).size.height * 0.05,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.search,
                                size: getResponsiveIconSize(context, 64),
                                color: Colors.grey.shade400,
                              ),
                              SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.02,
                              ),
                              Text(
                                "Search for locations",
                                style: TextStyle(
                                  fontSize: emptyStateFontSize,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.01,
                              ),
                              Text(
                                "Enter pickup or destination above",
                                style: TextStyle(
                                  fontSize: hintFontSize,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
