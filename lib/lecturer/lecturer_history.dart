import 'package:flutter/material.dart';

class LecturerHistory extends StatefulWidget {
  const LecturerHistory({super.key});
  @override
  State<LecturerHistory> createState() => _LecturerHistoryState();
}

class _LecturerHistoryState extends State<LecturerHistory> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchText = '';

  final List<Map<String, dynamic>> _rooms = [
    {
      'room': 'Room 101',
      'bookings': [
        {
          'date': '2025-10-02',
          'time': '10:00 - 12:00',
          'status': 'Approved',
          'note': '',
          'student': 'Sittichai',
        },
        {
          'date': '2025-10-03',
          'time': '13:00 - 15:00',
          'status': 'Reject',
          'note': 'Time conflict with another booking.',
          'student': 'Tor Kittiphat',
        },
      ],
    },
    {
      'room': 'Room 102',
      'bookings': [
        {
          'date': '2025-10-02',
          'time': '09:00 - 11:00',
          'status': 'Approved',
          'note': '',
          'student': 'Florentino',
        },
        {
          'date': '2025-10-04',
          'time': '10:00 - 12:00',
          'status': 'Reject',
          'note': 'Room under maintenance.',
          'student': 'Rin Yamaoka',
        },
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filteredRooms = _rooms.where((room) {
      return room['room']
          .toString()
          .toLowerCase()
          .contains(_searchText.toLowerCase());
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
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.black12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: filteredRooms.length,
                itemBuilder: (context, i) {
                  final room = filteredRooms[i];
                  final String roomName = room['room'];
                  final List bookings = List.from(room['bookings']);
                  return Card(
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
                      subtitle: Text('Bookings: ${bookings.length}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => _RoomDetailPage(
                              roomName: roomName,
                              allBookings:
                                  bookings.cast<Map<String, String>>(),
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

class _RoomDetailPage extends StatefulWidget {
  final String roomName;
  final List<Map<String, String>> allBookings;
  const _RoomDetailPage({
    required this.roomName,
    required this.allBookings,
  });
  @override
  State<_RoomDetailPage> createState() => _RoomDetailPageState();
}

class _RoomDetailPageState extends State<_RoomDetailPage> {

  static const List<String> _fixedTimeChoices = <String>[
    'All',
    '08:00 - 10:00',
    '10:00 - 12:00',
    '13:00 - 15:00',
    '15:00 - 17:00',
  ];

  String _timeFilter = 'All'; 
 
  List<Map<String, String>> get _filteredBookings {
    if (_timeFilter == 'All') return widget.allBookings;
    return widget.allBookings.where((b) => b['time'] == _timeFilter).toList();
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
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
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
                  icon: const Icon(Icons.access_time_rounded,
                      color: Colors.black87, size: 26),
                  onPressed: _openTimeFilterDialog,
                ),
              ],
            ),
            const SizedBox(height: 8),

       
            Expanded(
              child: filtered.isEmpty
                  ? const Center(child: Text('No bookings found.'))
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final it = filtered[i];
                        final approved = it['status'] == 'Approved';
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                          child: Padding(
                            padding:
                                const EdgeInsets.fromLTRB(12, 10, 12, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _line('Date', it['date']!),
                                _line('Time', it['time']!),
                                Row(
                                  children: [
                                    const Text('Status: ',
                                        style: TextStyle(fontSize: 12.5)),
                                    Text(
                                      it['status']!,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: approved
                                            ? Colors.green[700]
                                            : Colors.red[700],
                                      ),
                                    ),
                                  ],
                                ),
                                _line('Student', it['student']!),
                                if (!approved &&
                                    (it['note']?.isNotEmpty ?? false))
                                  _line('Note', it['note']!),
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

  Widget _line(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Text(
        '$label: $value',
        style: const TextStyle(fontSize: 12.5, color: Colors.black87),
      ),
    );
  }
}