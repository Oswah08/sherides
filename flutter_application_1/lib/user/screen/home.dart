// ignore_for_file: duplicate_import, unused_element
import 'dart:io';
import 'dart:ui';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'location_circle_map.dart';
import 'location_permission_page.dart';
import 'search.dart';
import 'services_page.dart';
import 'history_page.dart';
import '../../user/splash/splash_screen1.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _locationAllowed = false;
  String _currentLocation = "Location Off";
  bool _isProfileOpen = false;
  Map<String, dynamic> _userData = {};
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _imagePicker = ImagePicker();
  String? _profileImageUrl;

  // Carousel state
  // ignore: unused_field
  late final CarouselController _carouselController = CarouselController();
  int _currentOfferIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadLocationStatus();
    _loadUserData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    User? user = _auth.currentUser;
    if (user != null) {
      try {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (userDoc.exists) {
          setState(() {
            _userData = userDoc.data() as Map<String, dynamic>;
            _profileImageUrl = _userData['profileImageUrl'];
          });
        }
      } catch (e) {
        // keep original behaviour
        print("Error loading user data: $e");
      }
    }
  }

  Future<void> _updateProfileImage(String imageUrl) async {
    User? user = _auth.currentUser;
    if (user != null) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({'profileImageUrl': imageUrl});

        setState(() {
          _profileImageUrl = imageUrl;
          _userData['profileImageUrl'] = imageUrl;
        });
      } catch (e) {
        print("Error updating profile image: $e");
      }
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (image != null) {
        // storing path locally (as your current logic)
        _updateProfileImage(image.path);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile picture updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print("Error picking image: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating profile picture: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _logout() async {
    await _auth.signOut();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const SplashScreen()),
        (route) => false,
      );
    }
  }

  Future<void> _loadLocationStatus() async {
    final prefs = await SharedPreferences.getInstance();
    bool? allowed = prefs.getBool('locationAllowed');
    setState(() {
      _locationAllowed = allowed ?? false;
    });

    if (_locationAllowed) {
      _getCurrentLocation();
    }
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _currentLocation = "GPS Off";
      });
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        setState(() {
          _currentLocation = "Location Off";
        });
        return;
      }
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        setState(() {
          _currentLocation =
              "${place.locality ?? ''}, ${place.administrativeArea ?? ''}";
        });
      } else {
        setState(() {
          _currentLocation = "Location Unavailable";
        });
      }
    } catch (e) {
      setState(() {
        _currentLocation = "Location Unavailable";
      });
    }
  }

  Future<void> _requestLocationPermission() async {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LocationPermissionPage()),
    ).then((_) => _loadLocationStatus());
  }

  // PROFILE DRAWER
  Widget _buildProfileDrawer() {
    final screenWidth = MediaQuery.of(context).size.width;
    final drawerWidth = screenWidth * 0.8; // 80% of screen width

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      right: _isProfileOpen ? 0 : -drawerWidth,
      top: 0,
      bottom: 0,
      width: drawerWidth,
      child: Material(
        elevation: 16.0,
        child: Container(
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 255, 255, 255),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(-5, 0),
              ),
            ],
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Header
                Container(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 20,
                    left: 16,
                    right: 16,
                    bottom: 20,
                  ),
                  color: const Color(0xFF6C095A),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _isProfileOpen = false;
                          });
                        },
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        "My Profile",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                // User Info
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Profile Picture with Edit Button
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: screenWidth * 0.14, // INCREASED
                              backgroundImage: _profileImageUrl != null
                                  ? (_profileImageUrl!.startsWith('http')
                                        ? NetworkImage(_profileImageUrl!)
                                        : FileImage(File(_profileImageUrl!))
                                              as ImageProvider)
                                  : const AssetImage(
                                      "assets/images/driver.jpg",
                                    ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: _pickImage,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF6C095A),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.add_a_photo,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // User Name
                        Text(
                          _userData['fullName'] ??
                              _userData['firstName'] ??
                              'User Name',
                          style: TextStyle(
                            fontSize: screenWidth * 0.06,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: 8),

                        // User Email
                        Text(
                          _userData['email'] ?? _auth.currentUser?.email ?? '',
                          style: TextStyle(
                            fontSize: screenWidth * 0.035,
                            color: Colors.grey,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: 24),

                        const Divider(color: Colors.grey),

                        // Profile Options
                        Expanded(
                          child: ListView(
                            padding: EdgeInsets.zero,
                            children: [
                              _profileOption(Icons.person, "Edit Profile", () {
                                _pickImage();
                              }),
                              _profileOption(
                                Icons.security,
                                "Privacy & Security",
                                () {
                                  // placeholder
                                },
                              ),
                              _profileOption(Icons.help, "Help & Support", () {
                                // placeholder
                              }),
                              _profileOption(Icons.settings, "Settings", () {
                                // placeholder
                              }),
                            ],
                          ),
                        ),

                        // Logout Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _logout,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              "Logout",
                              style: TextStyle(
                                fontSize: screenWidth * 0.04,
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
          ),
        ),
      ),
    );
  }

  Widget _profileOption(IconData icon, String text, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF6C095A)),
      title: Text(text, style: const TextStyle(fontSize: 16)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  // BUILD
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    // ignore: unused_local_variable
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.deepPurple[50],
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // Header (logo + profile)
                _buildHeader(screenWidth),

                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildWelcomeSection(),

                        const SizedBox(height: 16),

                        _buildSearchBar(),

                        const SizedBox(height: 20),

                        // SPECIAL OFFERS (carousel)
                        _buildSpecialOffers(screenWidth),

                        const SizedBox(height: 20),

                        // QUICK ACTIONS (square)
                        _buildQuickActions(screenWidth),

                        const SizedBox(height: 20),

                        // bottom padding
                        SizedBox(
                          height: MediaQuery.of(context).padding.bottom + 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Profile Drawer Overlay
          if (_isProfileOpen)
            GestureDetector(
              onTap: () {
                setState(() {
                  _isProfileOpen = false;
                });
              },
              child: Container(
                color: Colors.black.withOpacity(0.5),
                width: double.infinity,
                height: double.infinity,
              ),
            ),

          // Profile Drawer
          _buildProfileDrawer(),
        ],
      ),

      // Bottom Navigation
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  // HEADER
  Widget _buildHeader(double screenWidth) {
    return Container(
      color: Colors.deepPurple[50],
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Icon(Icons.menu, size: 28, color: Colors.black),

          // Logo image
          Image.asset(
            "assets/images/logo3.png",
            height: 80,
            fit: BoxFit.contain,
          ),

          GestureDetector(
            onTap: () {
              setState(() {
                _isProfileOpen = true;
              });
            },
            child: Stack(
              children: [
                CircleAvatar(
                  radius: screenWidth * 0.07, // increased from 0.05
                  backgroundImage: _profileImageUrl != null
                      ? (_profileImageUrl!.startsWith('http')
                            ? NetworkImage(_profileImageUrl!)
                            : FileImage(File(_profileImageUrl!))
                                  as ImageProvider)
                      : const AssetImage("assets/images/driver.jpg"),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFF6C095A),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.edit,
                      color: Colors.white,
                      size: 12,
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

  // WELCOME & LOCATION
  Widget _buildWelcomeSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Welcome ${_userData['fullName'] ?? _userData['firstName'] ?? 'User'} ",
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6C095A),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          const Text(
            "Your Current Location",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: _requestLocationPermission,
            child: Row(
              children: [
                Icon(
                  Icons.location_on,
                  size: 20,
                  color: _locationAllowed ? Colors.green.shade700 : Colors.red,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _locationAllowed ? _currentLocation : "Location Off",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: _locationAllowed
                          ? Colors.green.shade700
                          : Colors.red,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // SEARCH BAR
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SearchLocationPage()),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: const [
              Icon(Icons.search, size: 24, color: Colors.black54),
              SizedBox(width: 12),
              Text(
                "Where do you want to go?",
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // SPECIAL OFFERS (carousel)
  Widget _buildSpecialOffers(double screenWidth) {
    final offers = [
      {"image": "assets/images/ride2.jpg", "title": "GET 20% OFF"},
      {"image": "assets/images/ride4.png", "title": "RIDE SAFE"},
      {"image": "assets/images/ride5.jpg", "title": "REFER & EARN"},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            "Special Offers",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 12),
        CarouselSlider.builder(
          itemCount: offers.length,
          itemBuilder: (context, index, realIdx) {
            final offer = offers[index];
            return Container(
              margin: const EdgeInsets.only(right: 12),
              width: screenWidth * 0.85,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                image: DecorationImage(
                  image: AssetImage(offer['image']!),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    Colors.black.withOpacity(0.35),
                    BlendMode.darken,
                  ),
                ),
              ),
              child: Stack(
                children: [
                  // optional subtle blur effect using translucent overlay
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withOpacity(0.18),
                            Colors.black.withOpacity(0.12),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),

                  // Large centered text
                  Center(
                    child: Text(
                      offer['title']!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.6,
                        shadows: [
                          Shadow(
                            offset: Offset(0, 6),
                            blurRadius: 12,
                            color: Colors.black54,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
          options: CarouselOptions(
            height: 140,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
            enlargeCenterPage: true,
            viewportFraction: 0.88,
            onPageChanged: (index, reason) {
              setState(() {
                _currentOfferIndex = index;
              });
            },
          ),
        ),

        // indicator dots
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (i) {
            return Container(
              width: _currentOfferIndex == i ? 18 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: _currentOfferIndex == i
                    ? const Color(0xFF6C095A)
                    : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(6),
              ),
            );
          }),
        ),
      ],
    );
  }

  // QUICK ACTIONS (square)
  // QUICK ACTIONS (square with images and blur effect)
  Widget _buildQuickActions(double screenWidth) {
    // List of action items with images and labels
    final List<Map<String, dynamic>> quickActions = [
      {
        "label": "Book Ride",
        "image": "assets/images/ride1.jpg", // Replace with your image
        "icon": Icons.directions_car,
        "onTap": () {
          // Book ride action
        },
      },
      {
        "label": "Share Ride",
        "image": "assets/images/ride2.jpg", // Replace with your image
        "icon": Icons.share_location,
        "onTap": () {
          // Share ride action
        },
      },
      {
        "label": "Schedule",
        "image": "assets/images/ride3.jpg", // Replace with your image
        "icon": Icons.schedule,
        "onTap": () {
          // Schedule action
        },
      },
      {
        "label": "Favorites",
        "image": "assets/images/ride4.png", // Replace with your image
        "icon": Icons.star,
        "onTap": () {
          // Favorites action
        },
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Recommendations", // Changed from "Quick Actions"
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ServicesPage()),
                  );
                },
                child: const Text(
                  "See All",
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6C095A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Grid of square boxes with blur images
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio:
                  1.1, // Slightly taller than wide for better text display
            ),
            itemCount: quickActions.length,
            itemBuilder: (context, index) {
              final action = quickActions[index];
              return _blurImageActionItem(
                image: action["image"] as String,
                label: action["label"] as String,
                icon: action["icon"] as IconData,
                onTap: action["onTap"] as VoidCallback,
              );
            },
          ),
        ],
      ),
    );
  }

  // New widget for blur image action items
  Widget _blurImageActionItem({
    required String image,
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // Blurred background image
              Positioned.fill(child: Image.asset(image, fit: BoxFit.cover)),

              // Blur overlay
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.3),
                        Colors.black.withOpacity(0.5),
                      ],
                    ),
                  ),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                    child: Container(color: Colors.transparent),
                  ),
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        icon,
                        size: 24,
                        color: const Color(0xFF6C095A),
                      ),
                    ),

                    // Label with better styling
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                            shadows: [
                              Shadow(
                                blurRadius: 4,
                                color: Colors.black45,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 30,
                          height: 2,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _squareActionItem(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            height: 78,
            width: 78,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 6),
              ],
            ),
            child: Icon(icon, size: 34, color: const Color(0xFF6C095A)),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  // BOTTOM NAV
  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(Icons.home, "Home", true, () {}),
              _navItem(Icons.location_on, "Location", false, () async {
                final prefs = await SharedPreferences.getInstance();
                bool? allowed = prefs.getBool('locationAllowed');
                if (allowed == true) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LocationCircleMap(canSkip: true),
                    ),
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const LocationPermissionPage(canSkip: false),
                    ),
                  );
                }
              }),
              _navItem(Icons.miscellaneous_services, "Services", false, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ServicesPage()),
                );
              }),
              _navItem(Icons.history, "History", false, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => HistoryPage()),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(
    IconData icon,
    String title,
    bool active,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 24,
            color: active ? const Color(0xFF6C095A) : Colors.black54,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: active ? Color(0xFF6C095A) : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
