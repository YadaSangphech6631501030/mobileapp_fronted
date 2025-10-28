// lib/staff/staff_dashboard.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Import your new shared model
// The '../' goes up one directory from 'staff' to 'lib'
import '../models/room_model.dart';

class StaffDashboard extends StatefulWidget {
  const StaffDashboard({super.key});

  @override
  State<StaffDashboard> createState() => _StaffDashboardState();
}

class _StaffDashboardState extends State<StaffDashboard> {
  // --- API URL UPDATED WITH YOUR IP ---
  final String _apiUrl = "http://192.168.1.103:3000/api/rooms";

  late Future<List<Room>> _roomsFuture;

  @override
  void initState() {
    super.initState();
    // Fetch data when the widget is first created
    _roomsFuture = _fetchRooms();
  }

  /// Fetches the list of rooms from your API
  Future<List<Room>> _fetchRooms() async {
    try {
      final response = await http.get(Uri.parse(_apiUrl));

      if (response.statusCode == 200) {
        // If the server returns a 200 OK response, parse the JSON.
        List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => Room.fromJson(json)).toList();
      } else {
        // If the server did not return a 200 OK response,
        // throw an exception.
        throw Exception(
          'Failed to load rooms (Status code: ${response.statusCode})',
        );
      }
    } catch (e) {
      // Handle errors (e.g., no internet, DNS error)
      throw Exception('Failed to fetch rooms: $e');
    }
  }

  /// Helper function to calculate status counts from the room list
  Map<String, int> _calculateStatusCounts(List<Room> rooms) {
    int free = 0;
    int reserved = 0;
    int pending = 0;
    int disable = 0;

    for (var room in rooms) {
      switch (room.status) {
        case 'Available':
          free++;
          break;
        case 'Reserved': // Assuming 'Reserved' is a possible status
          reserved++;
          break;
        case 'Pending':
          pending++;
          break;
        case 'Disable':
          disable++;
          break;
      }
    }

    return {
      'free': free,
      'reserved': reserved,
      'pending': pending,
      'disable': disable,
    };
  }

  /// Helper function to get the color for a room's status
  Color _getStatusColor(String status) {
    switch (status) {
      case 'Available':
        return Colors.green.shade600;
      case 'Pending':
        return Colors.orange.shade700;
      case 'Disable':
        return Colors.red.shade600;
      case 'Reserved':
        return Colors.blue.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 1. AppBar
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: const Color(0xFFB2DFDB), // Teal color from image
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF5F5F5), // Light grey background
      // 2. Body with FutureBuilder to handle loading/error/data states
      body: FutureBuilder<List<Room>>(
        future: _roomsFuture,
        builder: (context, snapshot) {
          // Loading State
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Error State
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  'Error fetching data:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          // Data (Success) State
          if (snapshot.hasData) {
            final rooms = snapshot.data!;
            if (rooms.isEmpty) {
              return const Center(child: Text('No rooms found.'));
            }

            final counts = _calculateStatusCounts(rooms);
            return _buildDashboardBody(rooms, counts);
          }

          // Default state (shouldn't be reached)
          return const Center(child: Text('No data available.'));
        },
      ),
    );
  }

  /// Builds the main scrolling body once data is loaded
  Widget _buildDashboardBody(List<Room> rooms, Map<String, int> counts) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Status Grid ---
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            shrinkWrap: true, // Important inside SingleChildScrollView
            physics:
                const NeverScrollableScrollPhysics(), // Disable grid scrolling
            children: [
              _buildStatusCard(
                icon: Icons.groups_outlined,
                title: 'Free',
                count: counts['free']!,
                color: Colors.green.shade400,
              ),
              _buildStatusCard(
                icon: Icons.calendar_month_outlined,
                title: 'Reserved',
                count: counts['reserved']!,
                color: Colors.blue.shade400,
              ),
              _buildStatusCard(
                icon: Icons.pending_actions_outlined,
                title: 'Pending',
                count: counts['pending']!,
                color: Colors.yellow.shade700,
              ),
              _buildStatusCard(
                icon: Icons.block_flipped,
                title: 'Disable',
                count: counts['disable']!,
                color: Colors.red.shade400,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // --- Room List Header ---
          const Text(
            'Room Status',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // --- Room List ---
          ListView.builder(
            itemCount: rooms.length,
            shrinkWrap: true, // Important inside SingleChildScrollView
            physics:
                const NeverScrollableScrollPhysics(), // Disable list scrolling
            itemBuilder: (context, index) {
              final room = rooms[index];
              return _buildRoomStatusCard(room);
            },
          ),
        ],
      ),
    );
  }

  /// Helper Widget for the top grid cards
  Widget _buildStatusCard({
    required IconData icon,
    required String title,
    required int count,
    required Color color,
  }) {
    return Card(
      elevation: 3,
      shadowColor: Colors.black.withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.black.withOpacity(0.5), width: 1.5),
      ),
      color: color,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.white),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              count.toString(),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Helper Widget for the bottom room list cards
  Widget _buildRoomStatusCard(Room room) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              room.roomName,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
            ),
            Row(
              children: [
                const Text(
                  'Status: ',
                  style: TextStyle(fontSize: 15, color: Colors.black54),
                ),
                Text(
                  room.status,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _getStatusColor(room.status),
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
