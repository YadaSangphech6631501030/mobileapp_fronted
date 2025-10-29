// lib/request_status.dart

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // For API calls
import 'dart:io'; // For SocketException

import '../models/booking_model.dart'; // Import the new booking model
import 'package:flutter_dotenv/flutter_dotenv.dart';

class RequestStatus extends StatefulWidget {
  // We now require the userId and role to fetch the correct data
  final int userId;
  final String role;

  const RequestStatus({super.key, required this.userId, required this.role});

  @override
  State<RequestStatus> createState() => _RequestStatusState();
}

class _RequestStatusState extends State<RequestStatus> {
  late final String _baseUrl;

  // State variables for managing data, loading, and errors
  List<Booking> _allBookings = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _setBaseUrl();
    _fetchBookings(); // Fetch bookings when the widget is first created
  }

  void _setBaseUrl() {
    // --- USE YOUR COMPUTER'S WI-FI IP HERE ---
    String? hostIp = dotenv.env['HOST_IP']; // <-- Your IP
    _baseUrl = 'http://$hostIp:3000/api';
  }

  Future<void> _fetchBookings() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      // Build the URL with query parameters for userId and role
      // --- THIS IS THE FIX ---
      // --- TO THIS LINE ---
      final uri = Uri.parse(
        '$_baseUrl/bookings/user/${widget.userId}?role=${widget.role}',
      );
      // --- END OF FIX ---

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final List<Booking> loadedBookings = bookingFromJson(response.body);
        setState(() {
          _allBookings = loadedBookings;
          _isLoading = false;
        });
      } else {
        setState(() {
          // You will still get a 404 here if the user has no bookings
          // but the API returns 404 instead of an empty list.
          // For now, we'll treat 404 as an error.
          _errorMessage =
              'Failed to load bookings (Status Code: ${response.statusCode})';
          _isLoading = false;
        });
      }
    } on SocketException {
      setState(() {
        _errorMessage =
            'Network error. Please check your connection and the IP address.';
        _isLoading = false;
      });
    } catch (e) {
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
                onPressed: _fetchBookings,
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    // --- This is your original requirement ---
    // Filter the fetched bookings to ONLY show "Pending"
    final pendingRequests = _allBookings
        .where((booking) => booking.status == 'Pending')
        .toList();

    if (pendingRequests.isEmpty) {
      return const Center(
        child: Text(
          'No pending requests.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    // --- Show the list ---
    return ListView.builder(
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
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Use model properties
                Text(
                  'Date: ${request.bookingDate}',
                  style: const TextStyle(
                    fontSize: 14, // <-- CHANGED
                    color: Colors.black54, // <-- CHANGED
                  ),
                ),
                Text(
                  'Time: ${request.timePeriod}',
                  style: const TextStyle(
                    fontSize: 14, // <-- CHANGED
                    color: Colors.black54, // <-- CHANGED
                  ),
                ),
                Text(
                  'Status: ${request.status}',
                  style: const TextStyle(
                    color: Colors.orange, // Pending is orange
                    fontWeight: FontWeight.bold,
                    fontSize: 14, // <-- CHANGED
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
