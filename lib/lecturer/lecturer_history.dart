import 'package:flutter/material.dart';

class LecturerHistory extends StatefulWidget {
  const LecturerHistory({super.key});

  @override
  State<LecturerHistory> createState() => _LecturerHistoryState();
}

class _LecturerHistoryState extends State<LecturerHistory> {
  /// Mock data:
  final List<Map<String, String>> _allHistory = [
    {
      'room': 'Room 1',
      'date': '2025-10-02',
      'time': '10:00 - 12:00',
      'status': 'Approved',
      'note': '',
      'student': 'Azzan’ka',
    },
    {
      'room': 'Room 2',
      'date': '2025-10-02',
      'time': '13:00 - 15:00',
      'status': 'Approved',
      'note': '',
      'student': 'Florentino',
    },
    {
      'room': 'Room 3',
      'date': '2025-10-03',
      'time': '09:00 - 11:00',
      'status': 'Reject',
      'note': 'Time conflict with another class.',
      'student': 'Tor Kittiphat',
    },
    {
      'room': 'Room 4',
      'date': '2025-10-04',
      'time': '10:00 - 12:00',
      'status': 'Reject',
      'note': 'Room under maintenance.',
      'student': 'Rin yamaoka',
    },
  ];

  List<Map<String, String>> _filteredHistory = [];
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = 'All'; // 'All', 'Approved', 'Reject'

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
        final matchesSearch =
            query.isEmpty || item['student']!.toLowerCase().contains(query);
        final matchesStatus =
            _selectedStatus == 'All' || item['status'] == _selectedStatus;
        return matchesSearch && matchesStatus;
      }).toList();
    });
  }

  void _showStatusFilter() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Filter by Status',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            _buildFilterOption('All', Icons.clear_all, null),
            _buildFilterOption('Approved', Icons.check_circle, Colors.green),
            _buildFilterOption('Reject', Icons.cancel, Colors.red),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterOption(String title, IconData icon, Color? color) {
    final isSelected = _selectedStatus == title;
    final primaryColor = const Color(0xFF587A7A);

    return ListTile(
      leading: Icon(icon, color: color ?? Colors.grey.shade700),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? primaryColor : Colors.black87,
        ),
      ),
      trailing: isSelected
          ? Icon(Icons.check, color: primaryColor, size: 20)
          : null,
      onTap: () {
        setState(() {
          _selectedStatus = title;
          _applyFilters();
        });
        Navigator.pop(context);
      },
    );
  }

  void _clearStatusFilter() {
    setState(() {
      _selectedStatus = 'All';
      _applyFilters();
    });
  }

  String _yyyyMMdd(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _prettyDate(String yyyyMMdd) {
    try {
      final y = int.parse(yyyyMMdd.substring(0, 4));
      final m = int.parse(yyyyMMdd.substring(5, 7));
      final d = int.parse(yyyyMMdd.substring(8, 10));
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
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Match style guide
      appBar: AppBar(
        backgroundColor: const Color(0xFF95C6C9), // Match style guide
        elevation: 0,
        title: const Text(
          'History',
          style: TextStyle(
            color: Colors.white, // Match style guide
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(
          color: Colors.white,
        ), // Match style guide
      ),
      body: Column(
        children: [
          // --- Search + Filter Bar (Copied & Adapted from StaffHistory) ---
          Container(
            padding: const EdgeInsets.fromLTRB(
              16,
              16,
              16,
              8,
            ), // Padding from StaffHistory
            // --- FIX: Background should match Scaffold ---
            // Removed decoration with white background and shadow
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(
                      fontSize: 15,
                    ), // Style from StaffHistory
                    decoration: InputDecoration(
                      // --- CHANGE: Hint text ---
                      hintText: 'Search by student name',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade500,
                      ), // Style from StaffHistory
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF587A7A),
                      ), // Use accent color
                      filled: true,
                      fillColor: const Color(0xFFE0F2F1), // Light teal fill
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ), // Style from StaffHistory
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          16,
                        ), // Style from StaffHistory
                        borderSide: BorderSide.none, // Style from StaffHistory
                      ),
                      // Optional: Keep focused border if desired, match StaffHistory style
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFF587A7A), // Accent color
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10), // Style from StaffHistory
                // --- FIX: Filter Button Style ---
                Container(
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.teal.shade200),
                  ),
                  child: IconButton(
                    onPressed: _showStatusFilter,
                    icon: const Icon(Icons.filter_list, color: Colors.teal),
                    tooltip: 'Filter by status',
                  ),
                ),
              ],
            ),
          ),

          // Active Filter Chip
          if (_selectedStatus != 'All')
            Padding(
              padding: const EdgeInsets.fromLTRB(
                16,
                8,
                16,
                0,
              ), // Adjusted padding
              child: Align(
                alignment: Alignment.centerLeft,
                child: Chip(
                  label: Text(_selectedStatus),
                  avatar: Icon(
                    _selectedStatus == 'Approved'
                        ? Icons.check_circle
                        : Icons.cancel,
                    size: 16,
                    color: _selectedStatus == 'Approved'
                        ? Colors.green.shade700
                        : Colors.red.shade700,
                  ),
                  backgroundColor: _selectedStatus == 'Approved'
                      ? Colors.green.shade100
                      : Colors.red.shade100,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _selectedStatus == 'Approved'
                        ? Colors.green.shade800
                        : Colors.red.shade800,
                  ),
                  onDeleted: _clearStatusFilter,
                  deleteIconColor: _selectedStatus == 'Approved'
                      ? Colors.green.shade700
                      : Colors.red.shade700,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(
                      color: _selectedStatus == 'Approved'
                          ? Colors.green.shade200
                          : Colors.red.shade200,
                    ),
                  ),
                ),
              ),
            ),

          const SizedBox(height: 8), // Consistent spacing
          // History List
          Expanded(
            child: _filteredHistory.isEmpty
                ? Center(
                    child: Text(
                      'No history found.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ), // Match padding
                    itemCount: _filteredHistory.length,
                    itemBuilder: (context, index) {
                      final item = _filteredHistory[index];
                      final isApproved = item['status'] == 'Approved';

                      return Card(
                        margin: const EdgeInsets.only(
                          bottom: 12,
                        ), // Match StaffHistory margin
                        elevation: 2,
                        color: Colors.white, // Match Style guide
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            12,
                          ), // Match Style guide
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(
                            16,
                          ), // Match StaffHistory padding
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    item['room']!,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16, // Match Style guide
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ), // Match StaffHistory padding
                                    decoration: BoxDecoration(
                                      color: isApproved
                                          ? Colors.green.shade50
                                          : Colors
                                                .red
                                                .shade50, // Match StaffHistory color
                                      borderRadius: BorderRadius.circular(
                                        8,
                                      ), // Match StaffHistory radius
                                      border: Border.all(
                                        // Match StaffHistory border
                                        color: isApproved
                                            ? Colors.green.shade200
                                            : Colors.red.shade200,
                                      ),
                                    ),
                                    child: Text(
                                      item['status']!,
                                      style: TextStyle(
                                        // Match StaffHistory style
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
                              const SizedBox(
                                height: 12,
                              ), // Match StaffHistory spacing
                              _buildInfoRow(
                                Icons.calendar_today,
                                'Date',
                                _prettyDate(item['date']!),
                              ),
                              const SizedBox(
                                height: 6,
                              ), // Match StaffHistory spacing
                              _buildInfoRow(
                                Icons.access_time,
                                'Time',
                                item['time']!,
                              ),
                              const SizedBox(
                                height: 6,
                              ), // Match StaffHistory spacing
                              _buildInfoRow(
                                Icons.person_outline,
                                'Student',
                                item['student']!,
                              ),
                              if (!isApproved && item['note']!.isNotEmpty) ...[
                                const SizedBox(
                                  height: 6,
                                ), // Match StaffHistory spacing
                                _buildInfoRow(
                                  Icons.notes,
                                  'Note',
                                  item['note']!,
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

  // Use the styled _buildInfoRow from StaffHistory
  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    bool isNote = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Color(0xFF587A7A)), // Use accent color
        const SizedBox(width: 10), // Match StaffHistory spacing
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 14,
              ), // Match Style guide
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ), // Match StaffHistory weight
                ),
                TextSpan(
                  text: value,
                  style: TextStyle(
                    // Match StaffHistory style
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
