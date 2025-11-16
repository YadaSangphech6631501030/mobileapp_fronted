import 'dart:async'; // for Timer
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // For API calls
import 'dart:convert'; // For jsonDecode
import 'dart:io'; // For SocketException
import '../models/booking_model.dart'; // Import booking model
import 'package:flutter_dotenv/flutter_dotenv.dart';
// SharedPreferences for token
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

  // 🔁 Auto refresh timer
  Timer? _pollingTimer;
  @override
  void initState() {
    super.initState();
    _setBaseUrl();
    _fetchBookings();      // โหลดรอบแรก
    _startAutoRefresh();   // เริ่มรีเฟรชทุก 10 วินาที
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();  // ยกเลิก Timer
    super.dispose();
  }

  // 🔁 รีเฟรชทุก 10 วินาที
  void _startAutoRefresh() {
    _pollingTimer?.cancel();

    _pollingTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (!mounted) return;

      if (!_isLoading) {
        _fetchBookings(showFullLoading: false); // false = ไม่โชว์วงกลมตรงกลาง
      }
    });
  }
  void _setBaseUrl() {
    String? hostIp = dotenv.env['HOST_IP'];

    if (hostIp == null || hostIp.isEmpty) {
      debugPrint("HOST_IP not found, using fallback 10.0.2.2");
      _baseUrl = 'http://10.0.2.2:3000/api';
    } else {
      _baseUrl = 'http://$hostIp:3000/api';
    }
  }

  // ⭐ ดึง token เพื่อใช้ในการยิง API แบบ JWT
  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('token');

    if (token == null) {
      debugPrint("Token not found!");
      return {};
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }
  Future<void> _fetchBookings({bool showFullLoading = true}) async {
    if (showFullLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final uri = Uri.parse('$_baseUrl/bookings/user/${widget.userId}');

      final headers = await _getAuthHeaders();

      if (headers.isEmpty && mounted) {
        setState(() {
          _errorMessage = "Error 401: You are not logged in.";
          _isLoading = false;
        });
        return;
      }

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final List<Booking> loadedBookings = bookingFromJson(response.body);

        if (!mounted) return;

        setState(() {
          _allBookings = loadedBookings;
          _isLoading = false;
          _errorMessage = null;
        });
      } else {
        String err = "Failed to load bookings (${response.statusCode})";

        try {
          final data = json.decode(response.body);
          if (data['error'] != null) {
            err = "Error ${response.statusCode}: ${data['error']}";
          }
        } catch (_) {}

        setState(() {
          _errorMessage = err;
          _isLoading = false;
        });
      }
    } on SocketException {
      if (!showFullLoading) return;

      setState(() {
        _errorMessage = "Network error. Please check your IP/connection.";
        _isLoading = false;
      });
    } catch (e) {
      if (!showFullLoading) return;

      setState(() {
        _errorMessage = "Unexpected error: $e";
        _isLoading = false;
      });
    }
  }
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
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.red),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => _fetchBookings(),
                child: const Text("Try Again"),
              )
            ],
          ),
        ),
      );
    }

    final pendingRequests = _allBookings
        .where((b) => b.status.toLowerCase() == 'pending')
        .toList();

    if (pendingRequests.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _fetchBookings(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.7,
              child: const Center(
                child: Text(
                  "No pending requests.",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
            )
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _fetchBookings(),
      child: ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: pendingRequests.length,
        itemBuilder: (context, index) {
          final r = pendingRequests[index];

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              title: Text(
                r.roomName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Date: ${r.bookingDate}"),
                  Text("Time: ${r.timePeriod}"),
                  const SizedBox(height: 4),
                  const Text(
                    "Status: PENDING",
                    style: TextStyle(
                      color: Color(0xFF44D0FF),
                      fontWeight: FontWeight.bold,
                    ),
                  )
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
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          "Request Status",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF95C6C9),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _buildBody(),
    );
  }
}
