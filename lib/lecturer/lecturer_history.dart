// lecturer_history.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LecturerHistory extends StatefulWidget {
  final int userId;

  const LecturerHistory({super.key, required this.userId});

  @override
  State<LecturerHistory> createState() => _LecturerHistoryState();
}

class _LecturerHistoryState extends State<LecturerHistory> {
  final TextEditingController _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _allRooms = [];
  List<Map<String, dynamic>> _filteredRooms = [];
  bool _isLoading = true;
  String? _errorMessage;
  late String _baseUrl;
  Timer? _autoRefreshTimer;

  @override
  void initState() {
    super.initState();
    debugPrint('LecturerHistory initialized for userId: ${widget.userId}');
    _setBaseUrlAndFetch();
    _searchCtrl.addListener(_applyFilter);
    _startAutoRefresh();
  }

  void _startAutoRefresh() {
    _autoRefreshTimer?.cancel();
    // 🔁 auto refresh ทุก 10 วิ แบบไม่กระตุกจอ
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!mounted || _isLoading) return;
      _fetchRoomsWithHistory(showFullLoading: false);
    });
  }

  // ใช้ JWT จาก SharedPreferences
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

  void _setBaseUrlAndFetch() async {
    String? hostIp = dotenv.env['HOST_IP'];
    if (hostIp == null || hostIp.isEmpty) {
      debugPrint("HOST_IP not found in .env file. Using fallback 10.0.2.2");
      _baseUrl = 'http://10.0.2.2:3000/api';
    } else {
      _baseUrl = 'http://$hostIp:3000/api';
    }
    await _fetchRoomsWithHistory(); // โหลดรอบแรกแบบ full loading
  }

  Future<void> _fetchRoomsWithHistory({bool showFullLoading = true}) async {
    if (showFullLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final uri = Uri.parse("$_baseUrl/history/rooms");

      final headers = await _getAuthHeaders();
      if (headers.isEmpty) {
        if (!mounted) return;
        if (showFullLoading) {
          setState(() {
            _errorMessage = "Error 401: You are not logged in.";
            _isLoading = false;
          });
        } else {
          debugPrint("No token on auto refresh.");
        }
        return;
      }

      final response = await http
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        if (!mounted) return;
        setState(() {
          _allRooms = data.cast<Map<String, dynamic>>();
          _applyFilter();
          _errorMessage = null;
        });
      } else {
        if (!mounted) return;
        final body = json.decode(response.body);
        final msg =
            'Error ${response.statusCode}: ${body['error'] ?? 'Unknown error'}';

        if (showFullLoading) {
          setState(() {
            _errorMessage = msg;
          });
        } else {
          debugPrint("Auto refresh error: $msg");
        }
      }
    } catch (e) {
      if (!mounted) return;
      if (showFullLoading) {
        setState(() => _errorMessage = 'Failed to connect to server: $e');
      } else {
        debugPrint("Auto refresh exception: $e");
      }
    } finally {
      if (!mounted) return;
      if (showFullLoading) {
        setState(() => _isLoading = false);
      }
    }
  }
  void _applyFilter() {
    final query = _searchCtrl.text.toLowerCase().trim();
    setState(() {
      _filteredRooms = _allRooms.where((room) {
        final roomName = room['room_name'] as String? ?? '';
        return roomName.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF8FBCBB),
        title: const Text(
          'History',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        elevation: 0,
      ),
      body: RefreshIndicator(
        // ดึงเอง = full loading
        onRefresh: () => _fetchRoomsWithHistory(showFullLoading: true),
        child: Container(
          color: const Color(0xFFF2F6F6),
          padding: const EdgeInsets.all(16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchCtrl,
                        onChanged: (v) => _applyFilter(),
                        decoration: InputDecoration(
                          hintText: 'Search by room name',
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: Colors.white,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: Colors.black12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildBodyContent(),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBodyContent() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(32.0),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.all(32.0),
        child: Center(
          child: Text(
            _errorMessage!,
            style: const TextStyle(color: Colors.red, fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (_filteredRooms.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(32.0),
        child: Center(
          child: Text(
            _allRooms.isEmpty
                ? 'No rooms found.'
                : 'No rooms match your search.',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
        ),
      );
    }

    return Column(
      children: _filteredRooms.map((room) {
        final String roomName = room['room_name'];
        final int roomId = room['room_id'];
        final int historyCount =
            int.tryParse(room['history_count'].toString()) ?? 0;

        return Card(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            title: Text(
              roomName,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              'History: $historyCount',
              style: TextStyle(
                color: historyCount > 0 ? Colors.black54 : Colors.grey,
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => _RoomHistoryDetailPage(
                    roomName: roomName,
                    roomId: roomId,
                    userId: widget.userId,
                    role: 'lecturer',
                    baseUrl: _baseUrl,
                    getAuthHeaders: _getAuthHeaders,
                  ),
                ),
              );
            },
          ),
        );
      }).toList(),
    );
  }
}
// ================== Room History Detail Page ==================
class _RoomHistoryDetailPage extends StatefulWidget {
  final String roomName;
  final int roomId;
  final int userId;
  final String role;
  final String baseUrl;
  // ใช้ดึง header ที่มี JWT
  final Future<Map<String, String>> Function() getAuthHeaders;

  const _RoomHistoryDetailPage({
    required this.roomName,
    required this.roomId,
    required this.userId,
    required this.role,
    required this.baseUrl,
    required this.getAuthHeaders,
  });

  @override
  State<_RoomHistoryDetailPage> createState() => _RoomHistoryDetailPageState();
}

class _RoomHistoryDetailPageState extends State<_RoomHistoryDetailPage> {
  List<Map<String, dynamic>> _allHistory = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<Map<String, dynamic>> _filteredHistory = [];
  final TextEditingController _searchController = TextEditingController();
  String _selectedTimeSlot = 'All';

  static const List<String> _fixedTimeChoices = [
    'All',
    '08:00-10:00',
    '10:00-12:00',
    '13:00-15:00',
    '15:00-17:00',
  ];

  @override
  void initState() {
    super.initState();
    _fetchRoomHistory();
    _searchController.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchRoomHistory() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final uri = Uri.parse("${widget.baseUrl}/rooms/${widget.roomId}/history");

      final headers = await widget.getAuthHeaders();
      if (headers.isEmpty && mounted) {
        setState(() {
          _errorMessage = "Error 401: You are not logged in.";
          _isLoading = false;
        });
        return;
      }

      final response = await http.get(
        uri,
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _allHistory = data.cast<Map<String, dynamic>>();
          _filteredHistory = List.from(_allHistory);
          _errorMessage = null;
        });
      } else {
        setState(() {
          _errorMessage =
              'Error ${response.statusCode}: ${json.decode(response.body)['error']}';
        });
      }
    } catch (e) {
      setState(() => _errorMessage = 'Failed to connect to server: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _applyFilters() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      _filteredHistory = _allHistory.where((h) {
        final String nameToSearch =
            (widget.role == 'staff' ? h['approver_name'] : h['student_name'])
                    as String? ??
                '';
        final time = h['time_period'] as String? ?? '';
        final matchSearch =
            query.isEmpty || nameToSearch.toLowerCase().contains(query);
        final matchTime =
            _selectedTimeSlot == 'All' || time == _selectedTimeSlot;
        return matchSearch && matchTime;
      }).toList();
    });
  }

  void _openTimeFilterDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Filter by time slot'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _fixedTimeChoices.map((time) {
            return RadioListTile<String>(
              value: time,
              groupValue: _selectedTimeSlot,
              title: Text(time),
              onChanged: (v) {
                setState(() {
                  _selectedTimeSlot = v!;
                  _applyFilters();
                });
                Navigator.pop(ctx);
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _selectedTimeSlot = 'All';
                _applyFilters();
              });
              Navigator.pop(ctx);
            },
            child: const Text("Clear"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String searchHint = widget.role == 'staff'
        ? 'Search by approver'
        : 'Search by student';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF8FBCBB),
        title: Text(
          'History of ${widget.roomName}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _fetchRoomHistory,
        child: Container(
          color: const Color(0xFFF2F6F6),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: searchHint,
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 16,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Colors.black54,
                            width: 1.0,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Colors.black,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    icon: const Icon(Icons.access_time),
                    onPressed: _openTimeFilterDialog,
                  ),
                ],
              ),
              const SizedBox(height: 10),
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
                        : _filteredHistory.isEmpty
                            ? Center(
                                child: Text(
                                  _allHistory.isEmpty
                                      ? 'No history found for this room.'
                                      : 'No history found for these filters.',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
                                itemCount: _filteredHistory.length,
                                itemBuilder: (context, index) {
                                  final it = _filteredHistory[index];
                                  final String status =
                                      it['status'] as String? ?? 'pending';
                                  Color statusColor;
                                  String statusText;
                                  if (status == 'approved') {
                                    statusColor = Colors.green;
                                    statusText = 'Approved';
                                  } else if (status == 'rejected') {
                                    statusColor = Colors.red;
                                    statusText = 'Rejected';
                                  } else {
                                    statusColor = Colors.orange;
                                    statusText = 'Pending';
                                  }

                                  final String dateStr =
                                      it['booking_date'] as String? ?? '';
                                  String formattedDate = dateStr;
                                  try {
                                    formattedDate = DateTime.parse(
                                      dateStr,
                                    )
                                        .toLocal()
                                        .toIso8601String()
                                        .split('T')[0];
                                  } catch (e) {
                                    // ignore
                                  }

                                  final String student =
                                      it['student_name'] as String? ?? 'N/A';
                                  final String? approver =
                                      it['approver_name'] as String?;
                                  final String note =
                                      it['reason'] as String? ?? '';

                                  return Card(
                                    color: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    elevation: 2,
                                    margin: const EdgeInsets.symmetric(
                                        vertical: 6),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _line('Date', formattedDate),
                                          _line('Time',
                                              it['time_period'] ?? 'N/A'),
                                          Row(
                                            children: [
                                              const Text(
                                                'Status: ',
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  color: Colors.black87,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Text(
                                                statusText,
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  color: statusColor,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          _line('Student', student),
                                          if (widget.role == 'staff' &&
                                              approver != null)
                                            _line('Approver', approver),
                                          if (note.isNotEmpty)
                                            _line('Note', note),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _line(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Text(
        '$label: $value',
        style: const TextStyle(fontSize: 12.5, color: Colors.black87),
      ),
    );
  }
}
