import 'dart:async';
import 'dart:convert'; // For jsonEncode, jsonDecode
import 'dart:io'; // For SocketException
import 'package:http/http.dart' as http; // For API calls
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart'; // ✅ ใช้ดึง token

import '../models/room_model.dart';
import 'request_status.dart'; // Import the destination page

// --- MODEL สำหรับ time slot จาก API ---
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
      status: json['time_slot_status'],
    );
  }

  // "08:00-10:00" -> "08:00 - 10:00"
  String get formattedTimePeriod {
    return timePeriod.replaceAll('-', ' - ');
  }
}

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

  late Timer timer; // ใช้อัพเดทเวลา
  Timer? _slotRefreshTimer; // 🔁 auto refresh slot

  late String _baseUrl; // For API
  bool _isBooking = false; // Loading state for booking

  // --- time slot state ---
  bool _isLoadingSlots = true;
  String? _slotFetchError;
  Map<String, int> timeSlots = {}; // '08:00 - 10:00': slot_id
  Map<int, String> timeSlotStatus = {}; // slot_id: status
  @override
  void initState() {
    super.initState();
    _setBaseUrl();
    _updateDateTime();
    _fetchTimeSlots(); // โหลดรอบแรก

    // อัพเดทนาฬิกาบนหน้า ทุก 1 วิ
    timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _updateDateTime(),
    );

    // auto refresh slot ทุก 10 วิ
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
    String? hostIp = dotenv.env['HOST_IP'];
    if (hostIp == null || hostIp.isEmpty) {
      debugPrint("HOST_IP not found. Using fallback 10.0.2.2");
      _baseUrl = 'http://10.0.2.2:3000/api';
    } else {
      _baseUrl = 'http://$hostIp:3000/api';
    }
  }

  // ดึง time slots จาก backend (public ไม่ต้องใช้ token)
  Future<void> _fetchTimeSlots() async {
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

        final Map<String, int> newTimeSlots = {};
        final Map<int, String> newTimeSlotStatus = {};

        for (var slot in fetchedSlots) {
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
    _slotRefreshTimer?.cancel();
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
  /// ✅ ใช้ JWT token ในการจอง (ไม่ใช้ user_id จาก body แล้ว)
  Future<void> _createBooking(int slotId, String? reason) async {
    setState(() => _isBooking = true);

    final String apiUrl = '$_baseUrl/bookings';

    try {
      // ดึง token จาก SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        setState(() => _isBooking = false);
        Navigator.pop(context); // ปิด dialog
        _showErrorDialog('No token found. Please login again.');
        return;
      }

      final body = json.encode({
        // ❌ ไม่ต้องส่ง user_id เพราะ backend ดูจาก token แล้ว
        'room_id': widget.room.roomId,
        'slot_id': slotId,
        'booking_date': currentDate, // controller ยัง require field นี้อยู่
        'reason': reason,            // สามารถเป็น null ได้
      });

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // 🔥 สำคัญสุด
        },
        body: body,
      );

      setState(() => _isBooking = false);
      if (!mounted) return;

      // ปิด dialog ยืนยัน
      Navigator.pop(context);

      if (response.statusCode == 201) {
        // ไปหน้า RequestStatus แทน BookingPage
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => RequestStatus(
              userId: widget.userId,
              role: 'student',
            ),
          ),
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Booking request sent successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        final data = json.decode(response.body);
        _showErrorDialog(data['error'] ?? 'Failed to send request.');
      }
    } on SocketException {
      setState(() => _isBooking = false);
      Navigator.pop(context);
      _showErrorDialog('Network error. Check your connection and IP.');
    } catch (e) {
      setState(() => _isBooking = false);
      Navigator.pop(context);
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

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text(
          'Confirm Booking',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        content: Text(
          'DETAILS\n'
          'Room: ${widget.room.roomName}\n'
          'Date: $currentDate\n'
          'Slot: $selectedTimePeriod',
          style: const TextStyle(fontSize: 16, color: Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
            ),
            onPressed: _isBooking
                ? null
                : () {
                    _createBooking(selectedSlotId, null); // reason = null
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
  // ================= BODY =================
  Widget _buildBody() {
    // 1. Loading
    if (_isLoadingSlots) {
      return const Center(child: CircularProgressIndicator());
    }

    // 2. Error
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

    // 3. ไม่มี slot
    if (timeSlots.isEmpty) {
      return RefreshIndicator(
        onRefresh: _fetchTimeSlots,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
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

    // 4. มีข้อมูล
    final slotKeys = timeSlots.keys.toList();
    final nowString = currentTime; // "HH:mm"

    return RefreshIndicator(
      onRefresh: _fetchTimeSlots,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // การ์ด Date + Time
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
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

            // การ์ด Time Slots
            ...slotKeys.map((slot) {
              final slotId = timeSlots[slot]!;
              final apiStatus = timeSlotStatus[slotId] ?? 'free';
              final index = slotKeys.indexOf(slot);
              final isSelected = selectedSlotIndex == index;

              String displayStatus = apiStatus;
              bool isPastTime = false;

              try {
                final String endTimeString = slot.split(' - ')[1]; // "10:00"
                if (nowString.compareTo(endTimeString) > 0) {
                  isPastTime = true;
                }
              } catch (e) {
                debugPrint("Error parsing time slot: $e");
              }

              if (isPastTime && apiStatus.toLowerCase() == 'free') {
                displayStatus = 'disable';
              }

              final bool canTap = displayStatus.toLowerCase() == 'free';

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isSelected
                        ? const Color(0xFF587A7A)
                        : Colors.transparent,
                    width: 3,
                  ),
                ),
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
                    displayStatus.toUpperCase(),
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
    );
  }

  // ================= BUILD =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(
          'Book: ${widget.room.roomName}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF95C6C9),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _buildBody(),
      bottomSheet: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Card(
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
                  onPressed: selectedSlotIndex == -1 || _isLoadingSlots
                      ? null
                      : _showConfirmDialog,
                  style: ElevatedButton.styleFrom(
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
