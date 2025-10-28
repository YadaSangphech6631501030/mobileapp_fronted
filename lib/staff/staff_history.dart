// In each history contain Room name, Date, Time slot, status, note(reason for reject) and Approver name
// Add search bar that staff can seacrh history by lecturer name
// Add filter by using IconButton filter by date

import 'package:flutter/material.dart';

class StaffHistory extends StatefulWidget {
  const StaffHistory({super.key});

  @override
  State<StaffHistory> createState() => _StaffHistoryState();
}

class _StaffHistoryState extends State<StaffHistory> {
  // ข้อมูลตัวอย่าง
  final List<Map<String, String>> _allHistory = [
    {
      'room': 'Room 1',
      'date': '2 Oct 2025',
      'time': '12:00pm-1:00pm',
      'status': 'Approved',
      'approver': 'Sittichai',
      'note': '',
      'lecturer': 'Dr. Somchai',
    },
    {
      'room': 'Room 2',
      'date': '2 Oct 2025',
      'time': '12:00pm-1:00pm',
      'status': 'Approved',
      'approver': 'Surapong',
      'note': '',
      'lecturer': 'Prof. Aree',
    },
    {
      'room': 'Room 3',
      'date': '3 Oct 2025',
      'time': '12:00pm-1:00pm',
      'status': 'Reject',
      'approver': 'Sittichai',
      'note': 'Room is under maintenance',
      'lecturer': 'Dr. Somchai',
    },
    {
      'room': 'Room 4',
      'date': '4 Oct 2025',
      'time': '12:00pm-1:00pm',
      'status': 'Reject',
      'approver': 'Surapong',
      'note': 'Conflict with another booking',
      'lecturer': 'Asst. Prof. Boon',
    },
  ];

  List<Map<String, String>> _filteredHistory = [];
  final TextEditingController _searchController = TextEditingController();

  // ตัวกรอง
  DateTime? _selectedDate;
  String? _selectedStatus; // 'All', 'Approved', 'Reject'

  @override
  void initState() {
    super.initState();
    _filteredHistory = List.from(_allHistory);
    _searchController.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _searchController.removeListener(_applyFilters);
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    final query = _searchController.text.toLowerCase().trim();

    setState(() {
      _filteredHistory = _allHistory.where((item) {
        // ค้นหาเลขห้อง
        final matchesRoom = query.isEmpty ||
            item['room']!.toLowerCase().contains(query);

        // กรองสถานะ
        final matchesStatus = _selectedStatus == null ||
            _selectedStatus == 'All' ||
            item['status'] == _selectedStatus;

        // กรองวันที่
        final matchesDate = _selectedDate == null ||
            item['date'] == _formatDate(_selectedDate!);

        return matchesRoom && matchesStatus && matchesDate;
      }).toList();
    });
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: Colors.teal),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _applyFilters();
      });
    }
  }

  void _clearDateFilter() {
    setState(() {
      _selectedDate = null;
      _applyFilters();
    });
  }

  void _showStatusFilter() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Filter by Status',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.all_inclusive),
                title: const Text('All'),
                onTap: () {
                  setState(() {
                    _selectedStatus = 'All';
                    _applyFilters();
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.check_circle, color: Colors.green),
                title: const Text('Approved'),
                onTap: () {
                  setState(() {
                    _selectedStatus = 'Approved';
                    _applyFilters();
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.cancel, color: Colors.red),
                title: const Text('Reject'),
                onTap: () {
                  setState(() {
                    _selectedStatus = 'Reject';
                    _applyFilters();
                  });
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE0F2F1),
        title: const Text(
          'History',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Search + Filter Row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                // Search by Room Number
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by room number',
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Filter by Date
                IconButton(
                  onPressed: () => _pickDate(context),
                  icon: const Icon(Icons.calendar_today),
                  tooltip: 'Filter by date',
                  color: Colors.black54,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(12),
                  ),
                ),

                const SizedBox(width: 4),

                // Filter by Status
          //       IconButton(
          //         onPressed: _showStatusFilter,
          //         icon: const Icon(Icons.filter_list),
          //         tooltip: 'Filter by status',
          //         color: Colors.black54,
          //         style: IconButton.styleFrom(
          //           backgroundColor: Colors.white,
          //           shape: const CircleBorder(),
          //           padding: const EdgeInsets.all(12),
          //         ),
          //       ),
          //     ],
          //   ),
          // ),

          // Show selected filters
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Wrap(
              spacing: 8,
              children: [
                if (_selectedDate != null)
                  Chip(
                    label: Text(_formatDate(_selectedDate!)),
                    backgroundColor: Colors.teal.shade50,
                    deleteIcon: const Icon(Icons.close, size: 18),
                    onDeleted: _clearDateFilter,
                  ),
                if (_selectedStatus != null && _selectedStatus != 'All')
                  Chip(
                    label: Text(_selectedStatus!),
                    backgroundColor: _selectedStatus == 'Approved'
                        ? Colors.green.shade50
                        : Colors.red.shade50,
                    deleteIcon: const Icon(Icons.close, size: 18),
                    onDeleted: () {
                      setState(() {
                        _selectedStatus = 'All';
                        _applyFilters();
                      });
                    },
                  ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // History List
          Expanded(
            child: _filteredHistory.isEmpty
                ? const Center(
                    child: Text(
                      'No history found',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                    itemCount: _filteredHistory.length,
                    itemBuilder: (context, index) {
                      final item = _filteredHistory[index];
                      final isApproved = item['status'] == 'Approved';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['room']!,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text('Date: ${item['date']}'),
                            Text('Time: ${item['time']}'),
                            Text(
                              'Status: ${item['status']}',
                              style: TextStyle(
                                color: isApproved ? Colors.green : Colors.red,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (item['note']!.isNotEmpty)
                              Text('Note: ${item['note']}'),
                            Text('Approver: ${item['approver']}'),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      // ลบ BottomNavigationBar ออกตามคำขอ
    );
  }
}  
