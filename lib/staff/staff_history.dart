import 'package:flutter/material.dart';

class StaffHistory extends StatefulWidget {
  const StaffHistory({super.key});

  @override
  State<StaffHistory> createState() => _StaffHistoryState();
}

class _StaffHistoryState extends State<StaffHistory> {
  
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

  
  String _selectedStatus = 'All'; 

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
        // search by room number
        final matchesRoom = query.isEmpty ||
            item['room']!.toLowerCase().contains(query);

        // flter status
        final matchesStatus = _selectedStatus == 'All' ||
            item['status'] == _selectedStatus;

        return matchesRoom && matchesStatus;
      }).toList();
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
                trailing: _selectedStatus == 'All'
                    ? const Icon(Icons.check, color: Colors.teal)
                    : null,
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
                trailing: _selectedStatus == 'Approved'
                    ? const Icon(Icons.check, color: Colors.teal)
                    : null,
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
                trailing: _selectedStatus == 'Reject'
                    ? const Icon(Icons.check, color: Colors.teal)
                    : null,
                onTap: () {
                  setState(() {
                    _selectedStatus = 'Reject';
                    _applyFilters();
                  });
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _clearStatusFilter() {
    setState(() {
      _selectedStatus = 'All';
      _applyFilters();
    });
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
          // Search + Status Filter Row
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

                // Filter by Status Button
                IconButton(
                  onPressed: _showStatusFilter,
                  icon: const Icon(Icons.filter_list),
                  tooltip: 'Filter by status',
                  color: Colors.black54,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(12),
                  ),
                ),
              ],
            ),
          ),

          
          if (_selectedStatus != 'All')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Chip(
                  label: Text(_selectedStatus),
                  backgroundColor: _selectedStatus == 'Approved'
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  deleteIcon: const Icon(Icons.close, size: 18),
                  onDeleted: _clearStatusFilter,
                ),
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

      
    );
  }
}