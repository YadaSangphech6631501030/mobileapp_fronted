import 'dart:async';
import 'dart:convert'; // For jsonEncode
import 'dart:io'; // For SocketException
import 'package:http/http.dart' as http; // For API calls
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/room_model.dart';
import 'request_status.dart'; // Import the destination page
import 'package:flutter_dotenv/flutter_dotenv.dart';

class BookingPage extends StatefulWidget {
  final Room room;
  final int userId;

  const BookingPage({super.key, required this.room, required this.userId});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  int selectedSlotIndex = -1;
  int bookedSlots = 0;
  late String currentDate;
  late String currentTime;
  late Timer timer;
  late final String _baseUrl; // For API
  bool _isBooking = false; // Loading state for booking

  // --- THIS SHOULD BE FETCHED FROM THE API ---
  // This is a temporary placeholder. You should fetch real-time
  // slot data for the selected room and date.
  final Map<String, int> timeSlots = {
    // 'time_period': slot_id (from database)
    '08:00 - 10:00': 1,
    '10:00 - 12:00': 2,
    '13:00 - 15:00': 3,
    '15:00 - 17:00': 4,
  };

  // --- THIS STATUS SHOULD ALSO COME FROM THE API ---
  final Map<int, String> timeSlotStatus = {
    // slot_id: status
    1: 'disable',
    2: 'reserved',
    3: 'pending',
    4: 'free',
  };

  @override
  void initState() {
    super.initState();
    _setBaseUrl();
    _updateDateTime();
    // TODO: Fetch real-time slot status here
    timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _updateDateTime(),
    );
  }

  void _setBaseUrl() {
    // --- USE YOUR COMPUTER'S WI-FI IP HERE ---
    String? hostIp = dotenv.env['HOST_IP']; // <-- Your IP
    _baseUrl = 'http://$hostIp:3000/api';
  }

  void _updateDateTime() {
    final now = DateTime.now();
    setState(() {
      currentDate = DateFormat('yyyy-MM-dd').format(now);
      currentTime = DateFormat('HH:mm').format(now);
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'disable':
        return Colors.grey;
      case 'reserved':
        return const Color(0xFFEFAE20);
      case 'pending':
        return const Color(0xFFC84D24);
      case 'free':
        return Colors.green;
      default:
        return Colors.black;
    }
  }

  // Make 'reason' nullable
  Future<void> _createBooking(int slotId, String? reason) async {
    setState(() => _isBooking = true);

    final String apiUrl = '$_baseUrl/bookings';
    final body = json.encode({
      'user_id': widget.userId,
      'room_id': widget.room.roomId,
      'slot_id': slotId,
      'booking_date': currentDate,
      'reason': reason, // This will be null, and your API handles it
    });

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      setState(() => _isBooking = false);
      if (!mounted) return;

      // Close the dialog
      Navigator.pop(context);

      if (response.statusCode == 201) {
        // --- NAVIGATION ---
        // This is "page replacement". It replaces BookingPage with RequestStatus.
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => RequestStatus(
              userId: widget.userId,
              role: 'student', // Assuming role is student
            ),
          ),
        );
        // Show a success message on the *new* page
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Booking request sent successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        // Show error on the *current* page
        final data = json.decode(response.body);
        _showErrorDialog(data['error'] ?? 'Failed to send request.');
      }
    } on SocketException {
      setState(() => _isBooking = false);
      Navigator.pop(context); // Close dialog
      _showErrorDialog('Network error. Check your connection and IP.');
    } catch (e) {
      setState(() => _isBooking = false);
      Navigator.pop(context); // Close dialog
      _showErrorDialog('An unexpected error occurred: $e');
    }
  }

  void _showErrorDialog(String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Booking Failed'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showConfirmDialog() {
    final selectedTimePeriod = timeSlots.keys.elementAt(selectedSlotIndex);
    final selectedSlotId = timeSlots[selectedTimePeriod]!;
    // --- REASON FIELD REMOVED ---
    // final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text(
          'Confirm Booking',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        content: Text(
          'DETAILS\n'
          'Room: ${widget.room.roomName}\n'
          'Date: $currentDate\n'
          'Slot: $selectedTimePeriod',
          style: const TextStyle(fontSize: 16, color: Colors.black87),
        ),
        actions: [
          // Cancel Button
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
            ),
          ),
          // Confirm Button
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              // Style: Match your primary button
              backgroundColor: const Color(0xFF587A7A),
            ),
            onPressed: _isBooking
                ? null
                : () {
                    // --- REASON FIELD REMOVED ---
                    // Pass null for the reason
                    _createBooking(selectedSlotId, null);
                  },
            child: _isBooking
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Confirm',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final slotKeys = timeSlots.keys.toList();

    return Scaffold(
      // Style: Match template
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(
          'Book: ${widget.room.roomName}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        // Style: Match template
        backgroundColor: const Color(0xFF95C6C9),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date + Time
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                // Style: Use subtle shadow like template
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              margin: const EdgeInsets.symmetric(vertical: 6),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text(
                        "Today: $currentDate",
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.access_time, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text(
                        "Time: $currentTime",
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Time Slots
            ...slotKeys.map((slot) {
              final slotId = timeSlots[slot]!;
              final status = timeSlotStatus[slotId] ?? 'free';
              final index = slotKeys.indexOf(slot);
              final isSelected = selectedSlotIndex == index;
              final bool canTap = status.toLowerCase() == 'free';

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  // Style: Show selection with border
                  side: BorderSide(
                    color: isSelected
                        ? const Color(0xFF587A7A)
                        : Colors.transparent,
                    width: 3,
                  ),
                ),
                color: getStatusColor(status),
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  title: Text(
                    slot,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                  trailing: Text(
                    status.toUpperCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  onTap: !canTap
                      ? null
                      : () {
                          setState(() {
                            if (selectedSlotIndex == index) {
                              selectedSlotIndex = -1;
                              bookedSlots = 0;
                            } else {
                              selectedSlotIndex = index;
                              bookedSlots = 1;
                            }
                          });
                        },
                ),
              );
            }).toList(),
            const SizedBox(height: 150),
          ],
        ),
      ),

      // Confirm Booking Bottom
      bottomSheet: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Card(
          // Style: Match template's AppBar color
          color: const Color(0xFF95C6C9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Your booking status:\n $bookedSlots / 1 slots selected.',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: selectedSlotIndex == -1
                      ? null
                      : _showConfirmDialog,
                  style: ElevatedButton.styleFrom(
                    // Style: Match template's primary button
                    backgroundColor: const Color(0xFF587A7A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Confirm Booking'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
