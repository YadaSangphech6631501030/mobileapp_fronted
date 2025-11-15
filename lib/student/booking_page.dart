import 'dart:async';
import 'dart:convert'; // For jsonEncode, jsonDecode
import 'dart:io'; // For SocketException
import 'package:http/http.dart' as http; // For API calls
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/room_model.dart';
import 'request_status.dart'; // Import the destination page
import 'package:flutter_dotenv/flutter_dotenv.dart';

// --- ADDED: A model to parse the time slot data from the API ---
class TimeSlot {
  final int slotId;
  final int roomId;
  final String timePeriod; // e.g., "08:00-10:00"
  final String status; // e.g., "Free", "Pending", "Reserved", "Disable"

  TimeSlot({
    required this.slotId,
    required this.roomId,
    required this.timePeriod,
    required this.status,
  });

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      slotId: json['slot_id'],
      roomId: json['room_id'],
      timePeriod: json['time_period'],
      // Matches the 'as time_slot_status' alias in your API query
      status: json['time_slot_status'],
    );
  }

  // Helper to format the time_period to match the UI's expectation
  // "08:00-10:00" -> "08:00 - 10:00"
  String get formattedTimePeriod {
    return timePeriod.replaceAll('-', ' - ');
  }
}
// --- END OF ADDED MODEL ---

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

  late Timer timer;                // ใช้อัพเดทเวลา
  Timer? _slotRefreshTimer;        // 🔁 ใช้ auto refresh slot

  late final String _baseUrl; // For API
  bool _isBooking = false; // Loading state for booking

  // --- CHANGED: These are now populated from the API ---
  bool _isLoadingSlots = true;
  String? _slotFetchError;
  Map<String, int> timeSlots = {}; // '08:00 - 10:00': slot_id
  Map<int, String> timeSlotStatus = {}; // slot_id: status
  // --- END OF CHANGES ---

  @override
  void initState() {
    super.initState();
    _setBaseUrl();
    _updateDateTime();
    _fetchTimeSlots(); // ครั้งแรกตอนเข้าเพจ

    // ⏱ อัพเดทเวลาในหัวการ์ดทุก 1 วิ
    timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _updateDateTime(),
    );

    // 🔁 AUTO REFRESH SLOT ทุก 10 วิ (ไม่ไปกระตุก UI)
    _slotRefreshTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) {
        if (!_isLoadingSlots) {
          _fetchTimeSlots();
        }
      },
    );
  }

  void _setBaseUrl() {
    // --- USE YOUR COMPUTER'S WI-FI IP HERE ---
    String? hostIp = dotenv.env['HOST_IP']; // <-- Your IP
    _baseUrl = 'http://$hostIp:3000/api';
  }

  // --- NEW FUNCTION: To fetch time slots from the API ---
  Future<void> _fetchTimeSlots() async {
    // Only show loading indicator on first load
    // On refresh, the RefreshIndicator shows its own spinner
    if (_isLoadingSlots) {
      setState(() {
        _slotFetchError = null;
      });
    } else {
      setState(() {
        _isLoadingSlots = true;
        _slotFetchError = null;
      });
    }

    final String apiUrl = '$_baseUrl/rooms/${widget.room.roomId}/slots';

    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (!mounted) return;

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final List<TimeSlot> fetchedSlots =
            data.map((json) => TimeSlot.fromJson(json)).toList();

        // Temporary maps to hold new data
        final Map<String, int> newTimeSlots = {};
        final Map<int, String> newTimeSlotStatus = {};

        for (var slot in fetchedSlots) {
          // Use the helper to format the key, e.g., "08:00 - 10:00"
          newTimeSlots[slot.formattedTimePeriod] = slot.slotId;
          newTimeSlotStatus[slot.slotId] = slot.status;
        }

        setState(() {
          timeSlots = newTimeSlots;
          timeSlotStatus = newTimeSlotStatus;
          _isLoadingSlots = false;
        });
      } else {
        final data = json.decode(response.body);
        setState(() {
          _slotFetchError = data['error'] ?? 'Failed to load time slots.';
          _isLoadingSlots = false;
        });
      }
    } on SocketException {
      if (!mounted) return;
      setState(() {
        _slotFetchError = 'Network error. Check connection and IP.';
        _isLoadingSlots = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _slotFetchError = 'An unexpected error occurred: $e';
        _isLoadingSlots = false;
      });
    }
  }
  // --- END OF NEW FUNCTION ---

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
    _slotRefreshTimer?.cancel(); // 🔁 ยกเลิก auto refresh ด้วย
    super.dispose();
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'disable':
        return Colors.red;
      case 'reserved':
        return const Color(0xFFEFAE20);
      case 'pending':
        return const Color(0xFF44D0FF);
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
              backgroundColor: Colors.green,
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

  // --- NEW WIDGET: To build the body content ---
  Widget _buildBody() {
    // 1. Loading State
    if (_isLoadingSlots) {
      return const Center(child: CircularProgressIndicator());
    }

    // 2. Error State
    if (_slotFetchError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _slotFetchError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red, fontSize: 16),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _fetchTimeSlots,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    // 3. Empty State (Successful fetch, but no slots)
    if (timeSlots.isEmpty) {
      // ✅ WRAPPED with RefreshIndicator
      return RefreshIndicator(
        onRefresh: _fetchTimeSlots,
        child: ListView(
          // Must be a scrollable view for refresh to work
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            // Use a SizedBox to roughly center the text
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.5,
              child: const Center(
                child: Text(
                  'No time slots available for this room.\nPull down to refresh.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // 4. Success State (Data is loaded)
    final slotKeys = timeSlots.keys.toList();
    // <-- ADDED: Get current time string to compare -->
    final nowString = currentTime; // This is already in 'HH:mm' format

    // ✅ WRAPPED with RefreshIndicator
    return RefreshIndicator(
      onRefresh: _fetchTimeSlots, // <-- The function to call on refresh
      child: SingleChildScrollView(
        // ✅ Ensures pull-to-refresh works even if list is short
        physics: const AlwaysScrollableScrollPhysics(),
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
              // <-- CHANGED: Renamed to apiStatus -->
              final apiStatus = timeSlotStatus[slotId] ?? 'free';
              final index = slotKeys.indexOf(slot);
              final isSelected = selectedSlotIndex == index;

              // --- NEW LOGIC ADDED: Check if time slot is in the past ---
              String displayStatus = apiStatus;
              bool isPastTime = false;

              try {
                // Extract end time from "08:00 - 10:00"
                final String endTimeString = slot.split(' - ')[1]; // "10:00"

                // Compare currentTime ("HH:mm") with endTimeString ("HH:mm")
                // String comparison works correctly for "HH:mm" format
                if (nowString.compareTo(endTimeString) > 0) {
                  isPastTime = true;
                }
              } catch (e) {
                // Fallback in case string parsing fails, don't disable
                debugPrint("Error parsing time slot: $e");
              }

              // If the slot is 'free' but the time is past, set status to 'disable'
              if (isPastTime && apiStatus.toLowerCase() == 'free') {
                displayStatus = 'disable';
              }

              // Final check for tappable state
              final bool canTap = displayStatus.toLowerCase() == 'free';
              // --- END OF NEW LOGIC ---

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
                // <-- CHANGED: Use displayStatus for color -->
                color: getStatusColor(displayStatus),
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
                    // <-- CHANGED: Use displayStatus for text -->
                    displayStatus.toUpperCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  // <-- CHANGED: Use canTap for onTap logic -->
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
            const SizedBox(height: 150), // <-- Space for the bottom sheet
          ],
        ),
      ),
    );
  }
  // --- END OF NEW WIDGET ---

  @override
  Widget build(BuildContext context) {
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
      // --- CHANGED: Use the new _buildBody method ---
      body: _buildBody(),
      // --- END OF CHANGE ---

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
                      // --- CHANGED: Also disable if loading slots ---
                      : _isLoadingSlots
                          ? null
                          : _showConfirmDialog,
                  style: ElevatedButton.styleFrom(
                    // Style: Match template's primary button
                    backgroundColor: Colors.green,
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