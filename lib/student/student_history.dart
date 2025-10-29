import 'package:flutter/material.dart';

class StudentHistory extends StatefulWidget {
  const StudentHistory({super.key});

  @override
  State<StudentHistory> createState() => _StudentHistoryState();
}

class _StudentHistoryState extends State<StudentHistory> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchText = '';
  String? _filterDateStr; // yyyy-MM-dd

  final List<Map<String, String>> _historyList = [
    {
      'room': 'Room 101',
      'date': '2025-10-02',
      'time': '10:00 - 12:00',
      'status': 'Approved',
      'note': '',
      'approver': 'Sittichai',
    },
    {
      'room': 'Room 102',
      'date': '2025-10-02',
      'time': '13:00 - 15:00',
      'status': 'Approved',
      'note': '',
      'approver': 'Surapong',
    },
    {
      'room': 'Room 103',
      'date': '2025-10-03',
      'time': '09:00 - 11:00',
      'status': 'Reject',
      'note': 'Time conflict with another booking.',
      'approver': 'Sittichai',
    },
    {
      'room': 'Room 104',
      'date': '2025-10-04',
      'time': '10:00 - 12:00',
      'status': 'Reject',
      'note': 'Room under maintenance.',
      'approver': 'Surapong',
    },
  ];

  @override
  void initState() {
    super.initState();
    // This listener updates the search text state whenever the user types
    _searchCtrl.addListener(() {
      setState(() {
        _searchText = _searchCtrl.text;
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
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
    // Apply filters directly in build
    final filtered = _historyList.where((item) {
      // Search logic checks if approver name contains the search text
      final okSearch =
          _searchText.isEmpty ||
          item['approver']!.toLowerCase().contains(_searchText.toLowerCase());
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
                      hintText: 'Search by approver name',
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF587A7A),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFE0F2F1),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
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
                // Filter Button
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
                      Icons.filter_list,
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
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      'No history found for selected filters.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final it = filtered[i];
                      final isApproved = it['status'] == 'Approved';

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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    it['room']!,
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
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: isApproved
                                            ? Colors.green.shade200
                                            : Colors.red.shade200,
                                      ),
                                    ),
                                    child: Text(
                                      it['status']!,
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
                                _prettyDate(it['date']!),
                              ),
                              const SizedBox(height: 6),
                              _buildInfoRow(
                                Icons.access_time,
                                'Time',
                                it['time']!,
                              ),
                              const SizedBox(height: 6),
                              _buildInfoRow(
                                Icons.person,
                                'Approver',
                                it['approver']!,
                              ),
                              if (!isApproved && it['note']!.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                _buildInfoRow(
                                  Icons.notes,
                                  'Note',
                                  it['note']!,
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

  // Styled Info Row
  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    bool isNote = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Color(0xFF587A7A)),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(color: Colors.black87, fontSize: 14),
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
