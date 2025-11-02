// lib/staff/staff_dashboard.dart

import 'dart:async'; // Import for Timer
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

// Import your new shared model
// The '../' goes up one directory from 'staff' to 'lib'
import '../models/room_model.dart';

class LecturerDashboard extends StatefulWidget {
  const LecturerDashboard({super.key});

  @override
  State<LecturerDashboard> createState() => _LecturerDashboardState();
}

class _LecturerDashboardState extends State<LecturerDashboard> {
  // --- API URL UPDATED WITH YOUR IP ---
  final String _apiUrl = "http://${dotenv.env['HOST_IP']}:3000/api/rooms";

  // State variables to replace the FutureBuilder
  List<Room> _rooms = [];
  bool _isLoading = true;
  String? _error;
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    // Fetch data when the widget is first created
    _fetchRooms();
    // Start polling for real-time updates
    _startPolling();
  }

  @override
  void dispose() {
    // Cancel the timer when the widget is removed
    _pollingTimer?.cancel();
    super.dispose();
  }

  /// Starts a timer to fetch data every 15 seconds
  void _startPolling() {
    _pollingTimer?.cancel(); // Cancel any existing timer
    _pollingTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      // Don't poll if a full-screen load is already in progress
      if (!_isLoading) {
        _fetchRooms(showLoadingSpinner: false);
      }
    });
  }

  /// Fetches the list of rooms from your API
  Future<void> _fetchRooms({bool showLoadingSpinner = true}) async {
    // Only show the full-screen spinner on initial load or pull-to-refresh
    if (showLoadingSpinner) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final response = await http
          .get(Uri.parse(_apiUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        // If the server returns a 200 OK response, parse the JSON.
        List<dynamic> jsonList = json.decode(response.body);
        if (mounted) {
          setState(() {
            _rooms = jsonList.map((json) => Room.fromJson(json)).toList();
            _isLoading = false;
            _error = null;
          });
        }
      } else {
        // If the server did not return a 200 OK response,
        // throw an exception.
        throw Exception(
          'Failed to load rooms (Status code: ${response.statusCode})',
        );
      }
    } catch (e) {
      // Handle errors (e.g., no internet, DNS error)
      if (mounted) {
        setState(() {
          // Only show the full error screen on a manual load
          if (showLoadingSpinner) {
            _isLoading = false;
            _error = 'Failed to fetch rooms: $e';
          }
          // If it's a background poll, just fail silently
        });
      }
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
        return Color(0xFF44D0FF);
      case 'Disable':
        return Colors.red.shade600;
      case 'Reserved':
        return Color(0xFFEFAE20);
      default:
        return Colors.grey.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 1. AppBar
      appBar: AppBar(
        title: const Text(
          'Dashboard',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
            fontFamily: 'Roboto',
          ),
        ),
        backgroundColor: const Color(0xFF95C6C9),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: const Color(0xFFF5F5F5),
      // 2. Body with RefreshIndicator to handle loading/error/data states
      body: RefreshIndicator(
        onRefresh: _fetchRooms, // Pull-to-refresh
        child: _buildBodyContent(),
      ),
    );
  }

  /// Builds the main body content based on the current state
  Widget _buildBodyContent() {
    // Loading State
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Error State
    if (_error != null) {
      // Use a LayoutBuilder to ensure RefreshIndicator works even on error screen
      return LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text(
                    'Error fetching data:\n$_error',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    // Data (Success) State
    if (_rooms.isEmpty) {
      return const Center(child: Text('No rooms found.'));
    }

    final counts = _calculateStatusCounts(_rooms);
    return _buildDashboardBody(_rooms, counts);
  }

  /// Builds the main scrolling body once data is loaded
  Widget _buildDashboardBody(List<Room> rooms, Map<String, int> counts) {
    return SingleChildScrollView(
      // Added physics to ensure pull-to-refresh works even if content is short
      physics: const AlwaysScrollableScrollPhysics(),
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
                color: Color(0xFFEFAE20),
              ),
              _buildStatusCard(
                icon: Icons.pending_actions_outlined,
                title: 'Pending',
                count: counts['pending']!,
                color: Color(0xFF44D0FF),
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
      elevation: 2, // <-- CHANGED
      // shadowColor and side removed for consistency
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
      color: Colors.white,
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
              style: const TextStyle(
                fontSize: 16, // <-- CHANGED
                fontWeight: FontWeight.bold, // <-- CHANGED
              ),
            ),
            Row(
              children: [
                const Text(
                  'Status: ',
                  style: TextStyle(
                    fontSize: 14, // <-- CHANGED
                    color: Colors.black54, // <-- CHANGED
                  ),
                ),
                Text(
                  room.status,
                  style: TextStyle(
                    fontSize: 14, // <-- CHANGED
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
