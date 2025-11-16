import 'dart:async'; // สำหรับ Timer
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CheckRequest extends StatefulWidget {
  final int userId;
  final String role;

  const CheckRequest({super.key, required this.userId, required this.role});

  @override
  State<CheckRequest> createState() => _CheckRequestState();
}

class _CheckRequestState extends State<CheckRequest> {
  List<Map<String, dynamic>> _requests = [];
  late String _baseUrl;

  late Future<void> _initRequestsFuture; // ใช้กับ FutureBuilder
  Timer? _autoRefreshTimer; // ใช้ auto refresh

  @override
  void initState() {
    super.initState();
    final hostIp = dotenv.env['HOST_IP'];
    debugPrint(
      'CheckRequest.initState() HOST_IP=${hostIp ?? "null"} | userId=${widget.userId} | role=${widget.role}',
    );

    // โหลดรอบแรก (FutureBuilder จะใช้ future นี้)
    _initRequestsFuture = _setBaseUrlAndFetch();

    // Auto refresh ทุก 10 วิ แบบเบื้องหลัง
    _autoRefreshTimer = Timer.periodic(
      const Duration(seconds: 10),
      (timer) async {
        if (!mounted) return;
        try {
          await _fetchRequests();
        } catch (e) {
          debugPrint('Auto refresh failed: $e');
        }
      },
    );
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    super.dispose();
  }

  /// เซ็ต base URL จาก .env แล้วค่อย fetch
  Future<void> _setBaseUrlAndFetch() async {
    String? hostIp = dotenv.env['HOST_IP'];
    if (hostIp == null || hostIp.isEmpty) {
      debugPrint("HOST_IP not found in .env file. Using fallback 10.0.2.2");
      _baseUrl = 'http://10.0.2.2:3000/api';
    } else {
      _baseUrl = 'http://$hostIp:3000/api';
    }
    await _fetchRequests();
  }

  /// ดึง header ที่มี JWT token
  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('token');

    if (token == null) {
      debugPrint("Token not found!");
      // ให้ backend ตอบ 401 แล้วไปจัดการใน FutureBuilder
      return {'Content-Type': 'application/json; charset=UTF-8'};
    }

    return {
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    };
  }
  /// ดึงรายการ request จาก backend
  Future<void> _fetchRequests() async {
    try {
      final uri = Uri.parse("$_baseUrl/bookings/user/${widget.userId}");

      final headers = await _getAuthHeaders();
      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        if (mounted) {
          setState(() {
            _requests = data
                .where((req) => req['status'] == 'pending')
                .toList()
                .cast<Map<String, dynamic>>();
          });
        }
      } else if (response.statusCode == 401) {
        throw Exception('Session expired. Please log in again.');
      } else {
        throw Exception(
          'Error ${response.statusCode}: ${json.decode(response.body)['error']}',
        );
      }
    } catch (e) {
      debugPrint("Error in _fetchRequests: $e");
      // rethrow ให้ FutureBuilder / pull-to-refresh จัดการ
      throw Exception(
        'Failed to load requests. ${e.toString().replaceFirst("Exception: ", "")}',
      );
    }
  }

  /// ใช้ทั้ง approve / reject
  Future<void> _handleRequest(
    int historyId,
    String action, {
    String? reason,
  }) async {
    final String apiUrl = "$_baseUrl/bookings/$historyId/approve";

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Processing request...')));

    try {
      final headers = await _getAuthHeaders();

      final body = json.encode({'action': action, 'reason': reason});

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: headers,
        body: body,
      );

      if (response.statusCode == 200) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Request $action successfully.')),
        );

        // รีเฟรช list หลังจาก approve/reject เสร็จ
        try {
          await _fetchRequests();
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to refresh list: $e')),
            );
          }
        }
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${json.decode(response.body)['error']}'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Connection Error: $e')));
    }
  }

  /// popup ให้กรอกเหตุผล reject
  void _rejectRequest(int historyId) {
    TextEditingController reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          'Reason for Rejection',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: reasonController,
          decoration: InputDecoration(
            hintText: 'Enter reason...',
            filled: true,
            fillColor: const Color(0xFFF5F5F5),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              if (reasonController.text.isNotEmpty) {
                _handleRequest(
                  historyId,
                  'rejected',
                  reason: reasonController.text,
                );
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please provide a reason.')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Reject', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  /// ใช้กับ RefreshIndicator (ลากลง refresh)
  Future<void> _onRefresh() async {
    setState(() {
      _initRequestsFuture = _setBaseUrlAndFetch();
    });
    await _initRequestsFuture;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Approved':
        return Colors.green;
      case 'Rejected':
        return Colors.redAccent;
      default: // Pending
        return Colors.orange.shade700;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status) {
      case 'Approved':
        return Icons.check_circle;
      case 'Rejected':
        return Icons.cancel;
      default:
        return Icons.hourglass_bottom;
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF95C6C9),
        title: const Text(
          'Check Requests',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder<void>(
        future: _initRequestsFuture,
        builder: (context, snapshot) {
          // กำลังโหลดรอบแรก
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ถ้ารอบแรก error
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      snapshot.error.toString(),
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: _onRefresh,
                      child: const Text("Try Again"),
                    ),
                  ],
                ),
              ),
            );
          }

          // ถ้าไม่มี request pending
          if (_requests.isEmpty) {
            return RefreshIndicator(
              onRefresh: _onRefresh,
              child: ListView(
                children: const [
                  SizedBox(height: 150),
                  Center(
                    child: Text(
                      'No pending requests found.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            );
          }

          // มีข้อมูล
          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: _requests.length,
              itemBuilder: (context, index) {
                final request = _requests[index];
                final status = request['status'] as String;
                final int historyId = request['history_id'];

                final String dateString = request['booking_date'];
                final String formattedDate =
                    DateTime.parse(dateString).toIso8601String().split('T')[0];

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  elevation: 3,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request['room_name'],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Student: ${request['student_name']}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black54,
                          ),
                        ),
                        Text(
                          'Time: $formattedDate ${request['time_period']}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Status: $status',
                          style: TextStyle(
                            fontSize: 14,
                            color: _getStatusColor(status),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ElevatedButton(
                              onPressed: () => _rejectRequest(historyId),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                              ),
                              child: const Text(
                                'Reject',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () =>
                                  _handleRequest(historyId, 'approved'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                              child: const Text(
                                'Approve',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
