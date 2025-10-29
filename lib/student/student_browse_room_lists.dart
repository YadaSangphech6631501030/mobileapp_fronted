// lib/student_browse_room_lists.dart

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // For API calls
import 'dart:io'; // For SocketException

import 'booking_page.dart'; // Your booking page
import '../models/room_model.dart'; // The new room model

class StudentBrowseRoomLists extends StatefulWidget {
  // --- FIX: Add userId to accept it from the parent ---
  final int userId;

  const StudentBrowseRoomLists({
    super.key,
    required this.userId, // Make it required
  });

  @override
  State<StudentBrowseRoomLists> createState() => _StudentBrowseRoomListsState();
}

class _StudentBrowseRoomListsState extends State<StudentBrowseRoomLists> {
  String searchQuery = '';
  String? statusFilter;

  // API connection
  late final String _baseUrl;

  // State variables for managing data, loading, and errors
  List<Room> _allRooms = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _setBaseUrl();
    _fetchRooms(); // Fetch rooms when the widget is first created
  }

  void _setBaseUrl() {
    // --- USE YOUR COMPUTER'S WI-FI IP HERE ---
    const String hostIp = '192.168.1.103'; // <-- Your IP
    _baseUrl = 'http://$hostIp:3000/api';
  }

  Future<void> _fetchRooms() async {
    try {
      // Set state to loading
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final response = await http.get(Uri.parse('$_baseUrl/rooms'));

      if (response.statusCode == 200) {
        // If server returns OK, parse the JSON
        final List<Room> loadedRooms = roomFromJson(response.body);
        setState(() {
          _allRooms = loadedRooms;
          _isLoading = false;
        });
      } else {
        // If server returns an error
        setState(() {
          _errorMessage =
              'Failed to load rooms (Status Code: ${response.statusCode})';
          _isLoading = false;
        });
      }
    } on SocketException {
      // Handle network errors (e.g., wrong IP, server not running)
      setState(() {
        _errorMessage =
            'Network error. Please check your connection and the IP address.';
        _isLoading = false;
      });
    } catch (e) {
      // Handle any other errors
      setState(() {
        _errorMessage = 'An unexpected error occurred: $e';
        _isLoading = false;
      });
    }
  }

  // Helper method to build the main body content
  Widget _buildBody() {
    if (_isLoading) {
      // Show loading spinner
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      // Show error message
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchRooms, // Add a retry button
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    // --- Data is loaded, apply filters ---
    final filteredRooms = _allRooms.where((room) {
      // Use the model's properties
      final matchesSearch = room.roomName.toLowerCase().contains(
        searchQuery.toLowerCase(),
      );
      final matchesStatus = statusFilter == null
          ? true
          : room.status == statusFilter;
      return matchesSearch && matchesStatus;
    }).toList();

    if (filteredRooms.isEmpty) {
      // Show "No rooms" message
      return const Center(
        child: Text(
          'No rooms found.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    // --- Show the list ---
    return ListView.builder(
      itemCount: filteredRooms.length,
      itemBuilder: (context, index) {
        final room = filteredRooms[index];
        // Check status from the API data
        final isAvailable = room.status == 'Available';
        // Check if description exists
        final hasDescription =
            room.roomDescription != null && room.roomDescription!.isNotEmpty;

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          elevation: 3,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            // Use isThreeLine to give more space for the subtitle
            isThreeLine: hasDescription,
            title: Text(
              room.roomName, // Use model property
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),

            // Use a Column to show both description and status
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Only show the description if it exists
                if (hasDescription)
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0, bottom: 4.0),
                    child: Text(
                      room.roomDescription!, // The "caption"
                      style: const TextStyle(
                        fontSize: 14, // <-- CHANGED
                        color: Colors.black54,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                // The Status
                Text(
                  'Status: ${room.status}', // Use model property
                  style: TextStyle(
                    color: isAvailable ? Colors.green : Colors.redAccent,
                    fontWeight: FontWeight.w500,
                    fontSize: 14, // <-- CHANGED
                  ),
                ),
              ],
            ),

            // Wrap the button in a Column to center it
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center, // This centers it
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isAvailable
                        ? const Color(0xFF587A7A) // <-- CHANGED
                        : Colors.grey,
                  ),
                  onPressed: isAvailable
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              // --- FIX: Pass the userId to the BookingPage ---
                              builder: (_) => BookingPage(
                                room: room,
                                userId: widget.userId, // Pass the ID here
                              ),
                            ),
                          );
                        }
                      : null, // Button is disabled if not available
                  child: const Text(
                    'Book',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Standard BG
      appBar: AppBar(
        title: const Text(
          'Browse Room Lists',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF95C6C9), // Standard AppBar
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            // Search Bar + Filter
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search room',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() => searchQuery = value);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  color: Colors.white,
                  icon: const Icon(Icons.filter_alt, color: Colors.grey),
                  onSelected: (value) {
                    setState(() {
                      statusFilter = value == 'Show All' ? null : value;
                    });
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'Available', // API value
                      child: Text(
                        'Available',
                        style: TextStyle(color: Colors.green),
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'Disable', // API value
                      child: Text(
                        'Disabled', // UI display text
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'Show All',
                      child: Text(
                        'Show All',
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Room List (now built by a separate method)
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }
}
