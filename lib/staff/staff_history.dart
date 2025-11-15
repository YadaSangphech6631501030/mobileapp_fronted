import 'dart:async'; // 👈 เพิ่ม สำหรับ Timer
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';

// 📘 หน้าแรก: แสดงรายชื่อห้องทั้งหมด
class StaffHistory extends StatefulWidget {
  final int userId;

  const StaffHistory({super.key, required this.userId});

  @override
  State<StaffHistory> createState() => _StaffHistoryState();
}

class _StaffHistoryState extends State<StaffHistory> {
  List<Map<String, dynamic>> _allRooms = [];
  bool _isLoading = true;
  String? _errorMessage;
  late String _baseUrl;

  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _filteredRooms = [];

  Timer? _pollingTimer; // 👈 ตัวแปรสำหรับ auto refresh

  @override
  void initState() {
    super.initState();
    _setBaseUrlAndFetch();
    _searchController.addListener(_applyFilter);
    _startPolling(); // 👈 เริ่ม auto refresh
  }

  @override
  void dispose() {
    _pollingTimer?.cancel(); // 👈 ยกเลิก timer ตอนปิดหน้า
    _searchController.dispose();
    super.dispose();
  }

  /// Starts a timer to fetch data every 15 seconds
  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      // ไม่ต้องโชว์ loading ใหญ่ ถ้ากำลังโหลดอยู่แล้วก็ไม่ต้องซ้ำ
      if (!_isLoading) {
        _fetchRoomsWithHistory(showFullLoading: false);
      }
    });
  }

  /// Sets the base URL from .env and then fetches ALL rooms
  void _setBaseUrlAndFetch() async {
    String? hostIp = dotenv.env['HOST_IP'];
    if (hostIp == null) {
      print("HOST_IP not found in .env file. Using fallback 10.0.2.2");
      _baseUrl = 'http://10.0.2.2:3000/api';
    } else {
      _baseUrl = 'http://$hostIp:3000/api';
    }
    // ดึงครั้งแรก แสดง loading เต็มจอ
    _fetchRoomsWithHistory(showFullLoading: true);
  }

  /// Fetches rooms + history count from the new shared endpoint
  Future<void> _fetchRoomsWithHistory({bool showFullLoading = true}) async {
    // ถ้าเป็นการโหลดแบบเต็ม (เปิดหน้า / pull-to-refresh)
    if (showFullLoading) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final uri = Uri.parse(
        "$_baseUrl/history/rooms?role=staff&userId=${widget.userId}",
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _allRooms = data.cast<Map<String, dynamic>>();
          _filteredRooms = List.from(_allRooms);
          _errorMessage = null; // Clear previous errors
        });
      } else {
        setState(() {
          _errorMessage =
              'Error ${response.statusCode}: ${json.decode(response.body)['error']}';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to connect to server: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _applyFilter() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      _filteredRooms = _allRooms
          .where((r) => (r['room_name'] ?? '')
              .toString()
              .toLowerCase()
              .contains(query))
          .toList();
    });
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
        // ดึงลงรีเฟรช → ถือว่าเป็น full loading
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
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search by room name',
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
                              color: Colors.black87,
                              width: 1.2,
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
                      const SizedBox(height: 10),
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
        final int historyCount =
            int.tryParse(room['history_count'].toString()) ?? 0;

        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: ListTile(
            title: Text(
              room['room_name'] ?? '',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'History: $historyCount',
              style: TextStyle(
                color: historyCount > 0 ? Colors.black54 : Colors.grey,
              ),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RoomHistoryDetail(
                    roomName: room['room_name'] ?? '',
                    roomId: room['room_id'],
                    userId: widget.userId,
                    role: 'staff',
                    baseUrl: _baseUrl,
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


class RoomHistoryDetail extends StatefulWidget {
  final String roomName;
  final int roomId;
  final int userId;
  final String role; // 'staff' or 'lecturer'
  final String baseUrl;

  const RoomHistoryDetail({
    super.key,
    required this.roomName,
    required this.roomId,
    required this.userId,
    required this.role,
    required this.baseUrl,
  });

  @override
  State<RoomHistoryDetail> createState() => _RoomHistoryDetailState();
}

class _RoomHistoryDetailState extends State<RoomHistoryDetail> {
  List<Map<String, dynamic>> _allHistory = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<Map<String, dynamic>> _filteredHistory = [];
  final TextEditingController _searchController = TextEditingController();
  String _selectedTimeSlot = 'All';

  Timer? _pollingTimer; // 👈 เพิ่มตัวแปร timer

  @override
  void initState() {
    super.initState();
    _fetchRoomHistory(showFullLoading: true);
    _searchController.addListener(_applyFilters);
    _startPolling(); // 👈 เริ่ม auto refresh
  }

  @override
  void dispose() {
    _pollingTimer?.cancel(); // 👈 ยกเลิก timer
    _searchController.dispose();
    super.dispose();
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      if (!_isLoading) {
        _fetchRoomHistory(showFullLoading: false);
      }
    });
  }

  /// Fetches the history for THIS specific room using the new route
  Future<void> _fetchRoomHistory({bool showFullLoading = true}) async {
    if (showFullLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final uri = Uri.parse(
        "${widget.baseUrl}/rooms/${widget.roomId}/history?role=${widget.role}&userId=${widget.userId}",
      );
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _allHistory = data.cast<Map<String, dynamic>>();
          _filteredHistory = List.from(_allHistory);
          _errorMessage = null; // Clear error on success
        });
        _applyFilters(); // รีเฟรช filter ให้สอดคล้องกับ search & time
      } else {
        setState(() {
          _errorMessage =
              'Error ${response.statusCode}: ${json.decode(response.body)['error']}';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to connect to server: $e';
      });
    } finally {
      if (showFullLoading) {
        setState(() {
          _isLoading = false;
        });
      } else {
        // background refresh เสร็จแล้วไม่ต้องไปยุ่งกับ _isLoading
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
          children: [
            'All',
            '08:00-10:00',
            '10:00-12:00',
            '13:00-15:00',
            '15:00-17:00',
          ].map((time) {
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
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () => _fetchRoomHistory(showFullLoading: true),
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
                            color: Colors.black87,
                            width: 1.2,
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
                                    statusText = 'Reject';
                                  } else {
                                    statusColor = Colors.orange;
                                    statusText = 'Pending';
                                  }

                                  final String date = DateTime.parse(
                                    it['booking_date'],
                                  )
                                      .toIso8601String()
                                      .split('T')[0];
                                  final String note =
                                      it['reason'] as String? ?? '';
                                  final String student =
                                      it['student_name'] as String? ?? 'N/A';

                                  final String? approver =
                                      it['approver_name'] as String?;

                                  return Card(
                                    margin:
                                        const EdgeInsets.symmetric(vertical: 6),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(10),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _line('Date', date),
                                          _line('Time',
                                              it['time_period'] ?? 'N/A'),
                                          Row(
                                            children: [
                                              const Text(
                                                'Status: ',
                                                style: TextStyle(
                                                    fontSize: 12.5),
                                              ),
                                              Text(
                                                statusText,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: statusColor,
                                                ),
                                              ),
                                            ],
                                          ),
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
