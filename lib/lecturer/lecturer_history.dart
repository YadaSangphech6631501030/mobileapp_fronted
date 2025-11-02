import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class LecturerHistory extends StatefulWidget {
  final int userId; // This is the lecturer's ID

  const LecturerHistory({super.key, required this.userId});

  @override
  State<LecturerHistory> createState() => _LecturerHistoryState();
}

class _LecturerHistoryState extends State<LecturerHistory> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchText = '';

  List<Map<String, dynamic>> _allRooms = [];
  bool _isLoading = true;
  String? _errorMessage;
  late String _baseUrl;

  @override
  void initState() {
    super.initState();
    _setBaseUrlAndFetch();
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
    // ✅ CHANGED: Renamed function
    _fetchRoomsWithHistory();
  }

  /// ✅ RENAMED & UPDATED: Fetches rooms + history count
  Future<void> _fetchRoomsWithHistory() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // ✅ CHANGED: Calls the new backend endpoint
      final uri = Uri.parse(
        "$_baseUrl/history/lecturer/${widget.userId}/rooms",
      );
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _allRooms = data.cast<Map<String, dynamic>>();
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

  @override
  Widget build(BuildContext context) {
    // Filter the rooms based on search text
    final filteredRooms = _allRooms.where((room) {
      final roomName = room['room_name'] as String? ?? '';
      return roomName.toLowerCase().contains(_searchText.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF8FBCBB),
        title: const Text(
          'History',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        elevation: 0,
      ),
      body: Container(
        color: const Color(0xFFF2F6F6),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _searchText = v),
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
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.black12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.black45),
                ),
              ),
            ),
            const SizedBox(height: 12),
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
                  : filteredRooms.isEmpty
                  ? Center(
                      child: Text(
                        _allRooms.isEmpty
                            ? 'No rooms found.'
                            : 'No rooms match your search.',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredRooms.length,
                      itemBuilder: (context, i) {
                        final room = filteredRooms[i];
                        final String roomName = room['room_name'];
                        final int roomId = room['room_id'];
                        // ✅ GET THE COUNT: Convert from String/int
                        final int historyCount =
                            int.tryParse(room['history_count'].toString()) ?? 0;

                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            title: Text(
                              roomName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            // ✅ FIX: Show the history count in the subtitle
                            subtitle: Text(
                              'History: $historyCount',
                              style: TextStyle(
                                color: historyCount > 0
                                    ? Colors.black54
                                    : Colors.grey,
                              ),
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => _RoomDetailPage(
                                    roomName: roomName,
                                    roomId: roomId,
                                    lecturerId: widget.userId,
                                    baseUrl: _baseUrl,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ============== Room Detail Page ==============
/// This page remains unchanged and will fetch its own data.
class _RoomDetailPage extends StatefulWidget {
  final String roomName;
  final int roomId;
  final int lecturerId;
  final String baseUrl;

  const _RoomDetailPage({
    required this.roomName,
    required this.roomId,
    required this.lecturerId,
    required this.baseUrl,
  });

  @override
  State<_RoomDetailPage> createState() => _RoomDetailPageState();
}

class _RoomDetailPageState extends State<_RoomDetailPage> {
  static const List<String> _fixedTimeChoices = <String>[
    'All',
    '08:00-10:00',
    '10:00-12:00',
    '13:00-15:00',
    '15:00-17:00',
  ];

  String _timeFilter = 'All';
  List<Map<String, dynamic>> _allBookings = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchRoomHistory();
  }

  /// Fetches the history for THIS specific room
  Future<void> _fetchRoomHistory() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final uri = Uri.parse(
        "${widget.baseUrl}/rooms/${widget.roomId}/history/${widget.lecturerId}",
      );
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _allBookings = data.cast<Map<String, dynamic>>();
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

  List<Map<String, dynamic>> get _filteredBookings {
    if (_timeFilter == 'All') return _allBookings;
    return _allBookings
        .where((b) => b['time_period'] as String == _timeFilter)
        .toList();
  }

  Future<void> _openTimeFilterDialog() async {
    String selected = _timeFilter;

    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: const Text('Filter by time slot'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: _fixedTimeChoices.map((t) {
                return RadioListTile<String>(
                  value: t,
                  groupValue: selected,
                  title: Text(t),
                  onChanged: (v) {
                    if (v == null) return;
                    selected = v;
                    setState(() => _timeFilter = v);
                    Navigator.pop(ctx);
                  },
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() => _timeFilter = 'All');
                Navigator.pop(ctx);
              },
              child: const Text('Clear'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredBookings;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF8FBCBB),
        title: Text(
          widget.roomName,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        elevation: 0,
      ),
      body: Container(
        color: const Color(0xFFF2F6F6),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _timeFilter == 'All' ? 'All times' : _timeFilter,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.black87,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Filter by time slot',
                  icon: const Icon(
                    Icons.access_time_rounded,
                    color: Colors.black87,
                    size: 26,
                  ),
                  onPressed: _openTimeFilterDialog,
                ),
              ],
            ),
            const SizedBox(height: 8),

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
                        _allBookings.isEmpty
                            ? 'No history found for this room.'
                            : 'No history found for this time slot.',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final it = filtered[i];
                        final approved = it['status'] as String == 'approved';
                        final statusColor = approved
                            ? Colors.green[700]
                            : Colors.red[700];
                        final String date = DateTime.parse(
                          it['booking_date'],
                        ).toIso8601String().split('T')[0];
                        final String statusText = approved
                            ? 'Approved'
                            : 'Reject';

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _infoRow(Icons.calendar_today, 'Date', date),
                                const SizedBox(height: 6),
                                _infoRow(
                                  Icons.access_time,
                                  'Time',
                                  it['time_period'] as String,
                                ),
                                const SizedBox(height: 6),
                                _infoRow(
                                  Icons.verified,
                                  'Status',
                                  statusText,
                                  valueColor: statusColor,
                                ),
                                const SizedBox(height: 6),
                                _infoRow(
                                  Icons.person,
                                  'Student',
                                  it['student_name'] as String,
                                ),
                                if (!approved &&
                                    (it['reason'] != null &&
                                        (it['reason'] as String)
                                            .isNotEmpty)) ...[
                                  const SizedBox(height: 6),
                                  _infoRow(
                                    Icons.notes,
                                    'Note',
                                    it['reason'] as String,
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
      ),
    );
  }

  Widget _infoRow(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: const Color(0xFF587A7A)),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              color: valueColor ?? Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
