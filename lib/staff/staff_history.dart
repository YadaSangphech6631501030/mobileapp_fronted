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
        title: const Text(
          "History",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        backgroundColor: const Color(0xFF95C6C9),
        elevation: 0,
      ),
      body: Container(
        color: const Color(0xFFF5F5F5),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search bar
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by room name',
                // prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.black, width: 2.0),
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
                    color: Colors.white, // พื้นหลังขาว #FFFFFF
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ), // ห่าง 16 ด้านข้าง
                      title: Text(
                        room['room']!,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(
                          top: 8.0,
                        ), // ห่างจาก Room ลงมา 8 (รวมแล้ว ~16)
                        child: Text(
                          'Status: ${room['status']}',
                          style: TextStyle(
                            color: available ? Colors.green : Colors.red,
                          ),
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

// 📗 หน้าที่สอง: แสดงประวัติของห้องที่เลือก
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
      'time': '10:00-12:00',
      'status': 'Approved',
      'approver': 'Sittichai',
      'note': '',
    },
    {
      'room': 'Room 101',
      'date': '3 Oct 2025',
      'time': '13:00-15:00',
      'status': 'Approved',
      'approver': 'Surapong',
      'note': '',
    },
    {
      'room': 'Room 101',
      'date': '4 Oct 2025',
      'time': '15:00-17:00',
      'status': 'Reject',
      'approver': 'Sittichai',
      'note': 'Room maintenance',
    },
  ];

  List<Map<String, String>> _filteredHistory = [];
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = 'All';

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
        final matchStatus =
            _selectedStatus == 'All' || h['status'] == _selectedStatus;
        return matchRoom && matchApprover && matchStatus;
      }).toList();
    });
  }

  void _openFilterDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Filter by status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['All', 'Approved', 'Reject'].map((status) {
            return RadioListTile<String>(
              value: status,
              groupValue: _selectedStatus,
              title: Text(status),
              onChanged: (v) {
                setState(() {
                  _selectedStatus = v!;
                  _applyFilters();
                });
                Navigator.pop(ctx);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "History of ${widget.roomName}",
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF8FBCBB),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        // color: const Color.fromARGB(255, 150, 239, 6),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search approver
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by approver name',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: _openFilterDialog,
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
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
                          _line('Room', it['room']!),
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
                          if (!approved && it['note']!.isNotEmpty)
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
