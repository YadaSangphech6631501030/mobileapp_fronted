import 'package:flutter/material.dart';

// 📘 หน้าแรก: แสดงรายชื่อห้องทั้งหมด
class StaffHistory extends StatefulWidget {
  const StaffHistory({super.key});

  @override
  State<StaffHistory> createState() => _StaffHistoryState();
}

class _StaffHistoryState extends State<StaffHistory> {
  final List<Map<String, String>> _rooms = [
    {'room': 'Room 101', 'status': 'Disable'},
    {'room': 'Room 102', 'status': 'Disable'},
    {'room': 'Room 103', 'status': 'Disable'},
    {'room': 'Room 104', 'status': 'Available'},
    {'room': 'Room 105', 'status': 'Available'},
    {'room': 'Room 106', 'status': 'Available'},
  ];
// asdasd
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, String>> _filteredRooms = [];

  @override
  void initState() {
    super.initState();
    _filteredRooms = List.from(_rooms);
    _searchController.addListener(_applyFilter);
  }

  void _applyFilter() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      _filteredRooms = _rooms
          .where((r) => r['room']!.toLowerCase().contains(query))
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
      body: Container(
        color: const Color(0xFFF2F6F6),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search bar (เพิ่มไอคอนแว่น + ขอบดำ)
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
                  borderSide: const BorderSide(color: Colors.black, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: _filteredRooms.length,
                itemBuilder: (context, index) {
                  final room = _filteredRooms[index];
                  final available = room['status'] == 'Available';
                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ListTile(
                      title: Text(
                        room['room']!,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Status: ${room['status']}',
                        style: TextStyle(
                          color: available ? Colors.green : Colors.red,
                        ),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                RoomHistoryDetail(roomName: room['room']!),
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

class RoomHistoryDetail extends StatefulWidget {
  final String roomName;
  const RoomHistoryDetail({super.key, required this.roomName});

  @override
  State<RoomHistoryDetail> createState() => _RoomHistoryDetailState();
}

class _RoomHistoryDetailState extends State<RoomHistoryDetail> {
  final List<Map<String, String>> _allHistory = [
    {
      'room': 'Room 101',
      'date': '2 Oct 2025',
      'time': '10:00 - 12:00',
      'status': 'Approved',
      'approver': 'Sittichai',
      'note': '',
    },
    {
      'room': 'Room 101',
      'date': '3 Oct 2025',
      'time': '13:00 - 15:00',
      'status': 'Approved',
      'approver': 'Surapong',
      'note': '',
    },
    {
      'room': 'Room 101',
      'date': '4 Oct 2025',
      'time': '15:00 - 17:00',
      'status': 'Reject',
      'approver': 'Sittichai',
      'note': 'Room maintenance',
    },
  ];

  List<Map<String, String>> _filteredHistory = [];
  final TextEditingController _searchController = TextEditingController();
  String _selectedTimeSlot = 'All';

  @override
  void initState() {
    super.initState();
    _filteredHistory = _allHistory
        .where((h) => h['room'] == widget.roomName)
        .toList();
    _searchController.addListener(_applyFilters);
  }

  void _applyFilters() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      _filteredHistory = _allHistory.where((h) {
        final matchRoom = h['room'] == widget.roomName;
        final matchApprover =
            query.isEmpty || h['approver']!.toLowerCase().contains(query);
        final matchTime =
            _selectedTimeSlot == 'All' || h['time'] == _selectedTimeSlot;
        return matchRoom && matchApprover && matchTime;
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
          children:
              [
                'All',
                '08:00 - 10:00',
                '10:00 - 12:00',
                '13:00 - 15:00',
                '15:00 - 17:00',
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
    return Scaffold(
      //  AppBar: สีเหมือนหน้าแรก + title เดียวกัน + ลูกศรสีดำ
      appBar: AppBar(
        backgroundColor: const Color(0xFF8FBCBB),
        title: Text(
          'History of ${widget.roomName}', // ✅ แสดงชื่อห้องที่กดเข้ามา
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black), // ✅ ลูกศรสีดำ
        elevation: 0,
      ),

      body: Container(
        color: const Color(0xFFF2F6F6),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            //  Search +  Filter
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by approver name',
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
                Container(
                  // decoration: BoxDecoration(
                  //   color: Colors.white,
                  //   borderRadius: BorderRadius.circular(10),
                  //   border: Border.all(color: Colors.black87, width: 1.2),
                  // ),
                  child: IconButton(
                    icon: const Icon(Icons.access_time),
                    onPressed: _openTimeFilterDialog,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // 🗂️ รายการประวัติ
            Expanded(
              child: ListView.builder(
                itemCount: _filteredHistory.length,
                itemBuilder: (context, index) {
                  final it = _filteredHistory[index];
                  final approved = it['status'] == 'Approved';
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _line('Date', it['date']!),
                          _line('Time', it['time']!),
                          Row(
                            children: [
                              const Text(
                                'Status: ',
                                style: TextStyle(fontSize: 12.5),
                              ),
                              Text(
                                it['status']!,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: approved ? Colors.green : Colors.red,
                                ),
                              ),
                            ],
                          ),
                          _line('Approver', it['approver']!),
                          if (it['note']!.isNotEmpty)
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
      padding: const EdgeInsets.only(bottom: 3),
      child: Text(
        '$label: $value',
        style: const TextStyle(fontSize: 12.5, color: Colors.black87),
      ),
    );
  }
}
