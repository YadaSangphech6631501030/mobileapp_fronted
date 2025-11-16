import 'dart:async'; // สำหรับ Timer
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class StudentHistory extends StatefulWidget {
  final int userId;

  const StudentHistory({super.key, required this.userId});

  @override
  State<StudentHistory> createState() => _StudentHistoryState();
}

class _StudentHistoryState extends State<StudentHistory> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchText = '';
  String? _filterDateStr; // yyyy-MM-dd

  List<Map<String, dynamic>> _allHistory = [];
  bool _isLoading = true;
  String? _errorMessage;
  late String _baseUrl;

  Timer? _autoRefreshTimer; // auto refresh

  @override
  void initState() {
    super.initState();

    // whenever search changes
    _searchCtrl.addListener(() {
      setState(() {
        _searchText = _searchCtrl.text;
      });
    });

    _setBaseUrlAndFetch();

    // auto refresh ทุก 10 วินาที แบบไม่ดึง loading ใหญ่
    _autoRefreshTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) {
        if (!mounted) return;
        _fetchHistory(showFullLoading: false);
      },
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _autoRefreshTimer?.cancel();
    super.dispose();
  }

  /// Sets the base URL from .env and then fetches history
  void _setBaseUrlAndFetch() {
    String? hostIp = dotenv.env['HOST_IP'];
    if (hostIp == null || hostIp.isEmpty) {
      debugPrint("HOST_IP not found in .env file. Using fallback 10.0.2.2");
      _baseUrl = 'http://10.0.2.2:3000/api';
    } else {
      _baseUrl = 'http://$hostIp:3000/api';
    }
    _fetchHistory(); // โหลดรอบแรกแบบ showFullLoading = true
  }
  /// Fetches the list of student history (ใช้ JWT token)
  Future<void> _fetchHistory({bool showFullLoading = true}) async {
    if (showFullLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      // ดึง JWT token ที่เก็บตอนล็อกอิน
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        if (!mounted) return;
        setState(() {
          _errorMessage = 'No token found. Please login again.';
          if (showFullLoading) _isLoading = false;
        });
        return;
      }

      // backend ใช้ user จาก token แล้ว แต่เรายังส่ง userId ใน path ได้ตามเดิม
      final uri = Uri.parse("$_baseUrl/bookings/user/${widget.userId}");

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // สำคัญมาก
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        if (!mounted) return;
        setState(() {
          _allHistory = data.map((item) {
            final String dateString = item['booking_date'];
            final String formattedDate =
                DateTime.parse(dateString).toIso8601String().split('T')[0];

            String status = item['status'] ?? 'pending';
            if (status == 'approved') status = 'Approved';
            if (status == 'rejected') status = 'Reject';

            return {
              'room': item['room_name'] ?? 'N/A',
              'date': formattedDate,
              'time': item['time_period'] ?? 'N/A',
              'status': status,
              'note': item['reject_reason'] ?? '',
              'approver': item['approver_name'] ?? 'N/A',
            };
          }).toList();
          _errorMessage = null;
        });
      } else {
        if (!mounted) return;
        final body = json.decode(response.body);
        setState(() {
          _errorMessage =
              'Error ${response.statusCode}: ${body['error'] ?? 'Unknown error'}';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to connect to server: $e';
      });
    } finally {
      if (!mounted) return;
      if (showFullLoading) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _yyyyMMdd(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  String _prettyDate(String yyyyMMdd) {
    try {
      final parts = yyyyMMdd.split('-');
      final y = parts[0];
      final m = int.parse(parts[1]);
      final d = parts[2];

      const months = [
        '',
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];

      return '$d ${months[m]} $y';
    } catch (_) {
      return yyyyMMdd;
    }
  }
  @override
  Widget build(BuildContext context) {
    final filtered = _allHistory.where((item) {
      final okSearch = _searchText.isEmpty ||
          (item['room'] as String)
              .toLowerCase()
              .contains(_searchText.toLowerCase());

      final okDate = _filterDateStr == null || item['date'] == _filterDateStr;
      return okSearch && okDate;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF95C6C9),
        elevation: 0,
        title: const Text(
          'History',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Search + Filter Bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    style: const TextStyle(fontSize: 15),
                    decoration: InputDecoration(
                      hintText: 'Search by room name',
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF587A7A),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFE0F2F1),
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFF587A7A),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Filter by date button
                Container(
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.teal.shade200),
                  ),
                  child: IconButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _filterDateStr != null
                            ? DateTime.tryParse(_filterDateStr!) ??
                                DateTime.now()
                            : DateTime.now(),
                        firstDate: DateTime(2024),
                        lastDate: DateTime(2026),
                        helpText: 'Filter by Date',
                      );
                      if (picked != null) {
                        setState(() {
                          _filterDateStr = _yyyyMMdd(picked);
                        });
                      }
                    },
                    icon: const Icon(
                      Icons.calendar_today,
                      color: Color(0xFF587A7A),
                    ),
                    tooltip: 'Filter by date',
                  ),
                ),
              ],
            ),
          ),

          // Active Date Filter Chip
          if (_filterDateStr != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Chip(
                  label: Text('Date: ${_prettyDate(_filterDateStr!)}'),
                  avatar: const Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: Color(0xFF587A7A),
                  ),
                  backgroundColor: const Color(0xFFE0F2F1),
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF587A7A),
                  ),
                  onDeleted: () {
                    setState(() {
                      _filterDateStr = null;
                    });
                  },
                  deleteIconColor: const Color(0xFF587A7A),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: const BorderSide(color: Color(0xFFB2DFDB)),
                  ),
                ),
              ),
            ),

          // History List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 16,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : filtered.isEmpty
                        ? Center(
                            child: Text(
                              _allHistory.isEmpty
                                  ? 'You have no booking history.'
                                  : 'No history found for selected filters.',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey.shade600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          )
                        : ListView.builder(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: filtered.length,
                            itemBuilder: (context, i) {
                              final it = filtered[i];
                              final isApproved =
                                  it['status'] as String == 'Approved';

                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                elevation: 2,
                                color: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            it['room'] as String,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isApproved
                                                  ? Colors.green.shade50
                                                  : Colors.red.shade50,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: isApproved
                                                    ? Colors.green.shade200
                                                    : Colors.red.shade200,
                                              ),
                                            ),
                                            child: Text(
                                              it['status'] as String,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: isApproved
                                                    ? Colors.green.shade700
                                                    : Colors.red.shade700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),

                                      _buildInfoRow(
                                        Icons.calendar_today,
                                        'Date',
                                        _prettyDate(
                                          it['date'] as String,
                                        ),
                                      ),
                                      const SizedBox(height: 6),

                                      _buildInfoRow(
                                        Icons.access_time,
                                        'Time',
                                        it['time'] as String,
                                      ),
                                      const SizedBox(height: 6),

                                      _buildInfoRow(
                                        Icons.person,
                                        'Approver',
                                        it['approver'] as String,
                                      ),

                                      if (!isApproved &&
                                          (it['note'] as String).isNotEmpty)
                                        ...[
                                          const SizedBox(height: 6),
                                          _buildInfoRow(
                                            Icons.notes,
                                            'Note',
                                            it['note'] as String,
                                            isNote: true,
                                          ),
                                        ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    bool isNote = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: const Color(0xFF587A7A),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 14,
              ),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(
                  text: value,
                  style: TextStyle(
                    fontWeight: isNote ? FontWeight.w500 : FontWeight.normal,
                    fontStyle: isNote ? FontStyle.italic : FontStyle.normal,
                    color: isNote ? Colors.grey.shade700 : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
