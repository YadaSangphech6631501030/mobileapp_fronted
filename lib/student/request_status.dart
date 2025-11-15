import 'dart:async'; // ✅ NEW: for Timer
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // For API calls
import 'dart:convert'; // For jsonDecode
import 'dart:io'; // For SocketException

import '../models/booking_model.dart'; // Import the new booking model
import 'package:flutter_dotenv/flutter_dotenv.dart';
// ✅ 1. IMPORT SharedPreferences
import 'package:shared_preferences/shared_preferences.dart';

class RequestStatus extends StatefulWidget {
  final int userId;
  final String role;

  const RequestStatus({super.key, required this.userId, required this.role});

  @override
  State<RequestStatus> createState() => _RequestStatusState();
}

class _RequestStatusState extends State<RequestStatus> {
  late final String _baseUrl;

  List<Booking> _allBookings = [];
  bool _isLoading = true;
  String? _errorMessage;

  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _setBaseUrl();
    _fetchBookings();
    _startAutoRefresh();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  void _startAutoRefresh() {
    _pollingTimer?.cancel();
    // 10 seconds is a reasonable refresh interval. 1s is too fast.
    _pollingTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (!mounted) return;
      if (!_isLoading) {
        // Pass false to prevent full-screen loader on auto-refresh
        _fetchBookings(showFullLoading: false);
      }
    });
  }

  void _setBaseUrl() {
    String? hostIp = dotenv.env['HOST_IP'];
    _baseUrl = 'http://$hostIp:3000/api';
  }

  // ✅ 2. ADD HELPER FUNCTION to get auth headers
  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('token');

    if (token == null) {
      debugPrint("Auth Token not found!");
      return {};
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<void> _fetchBookings({bool showFullLoading = true}) async {
    // Only show full-screen loader on initial load or pull-to-refresh
    if (showFullLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      // ✅ 3. CLEAN UP URL
      // The backend route is /bookings/user/:userId
      // The `role` query param is no longer needed.
      // The :userId param is also ignored by the backend but is required by the router.
      final uri = Uri.parse(
        '$_baseUrl/bookings/user/${widget.userId}',
      );

      // ✅ 4. GET AUTH HEADERS
      final headers = await _getAuthHeaders();
      if (headers.isEmpty && mounted) {
        setState(() {
          _errorMessage = "Error 401: You are not logged in.";
          _isLoading = false;
        });
        return;
      }

      // ✅ 5. PASS HEADERS to the request
      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        if (!mounted) return;
        final List<Booking> loadedBookings = bookingFromJson(response.body);
        setState(() {
          _allBookings = loadedBookings;
          _isLoading = false;
          _errorMessage = null; // Clear error on success
        });
      } else {
        String errorMsg =
            'Failed to load bookings (Status Code: ${response.statusCode})';
        try {
          final data = json.decode(response.body);
          if (data['error'] != null) {
            errorMsg = 'Error ${response.statusCode}: ${data['error']}';
          }
        } catch (e) {
          // Could not parse JSON, use default error
        }

        setState(() {
          _errorMessage = errorMsg;
          _isLoading = false;
        });
      }
    } on SocketException {
      if (!showFullLoading) return; // Don't show error for background fail
      setState(() {
        _errorMessage =
            'Network error. Please check your connection and the IP address.';
        _isLoading = false;
      });
    } catch (e) {
      if (!showFullLoading) return;
      setState(() {
        _errorMessage = 'An unexpected error occurred: $e';
        _isLoading = false;
      });
    }
  }

  // Helper method to build the main body content
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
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
                onPressed: () => _fetchBookings(),
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    // Filter the fetched bookings to ONLY show "Pending"
    final pendingRequests = _allBookings
        .where((booking) => booking.status.toLowerCase() == 'pending')
        .toList();

    if (pendingRequests.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _fetchBookings(), // Allow pull-to-refresh
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            Container(
              height: MediaQuery.of(context).size.height * 0.7,
              alignment: Alignment.center,
              child: const Text(
                'No pending requests.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
          ],
        ),
      );
    }

    // --- Show the list ---
    return RefreshIndicator(
      onRefresh: () => _fetchBookings(), // Allow pull-to-refresh
      child: ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: pendingRequests.length,
        itemBuilder: (context, index) {
          final request = pendingRequests[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            elevation: 3,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              title: Text(
                request.roomName, // Use model property
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Use model properties
                  Text(
                    'Date: ${request.bookingDate}',
                    style: const TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                  Text(
                    'Time: ${request.timePeriod}',
                    style: const TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                  Text(
                    'Status: ${request.status}',
                    style: const TextStyle(
                      color: Color(0xFF44D0FF), // Pending is blue
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Standard BG
      appBar: AppBar(
        title: const Text(
          'Request Status',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF95C6C9), // Standard AppBar
        iconTheme: const IconThemeData(
          color: Colors.white,
        ), // Makes back arrow white
      ),
      body: _buildBody(), // Use the helper method
    );
  }
}