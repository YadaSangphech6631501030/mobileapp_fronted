// lib/student_history.dart

import 'package:flutter/material.dart';

class StudentHistory extends StatefulWidget {
  const StudentHistory({super.key});

  @override
  State<StudentHistory> createState() => _StudentHistoryState();
}

class _StudentHistoryState extends State<StudentHistory> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchText = '';
  String? _filterDateStr;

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

  String _yyyyMMdd(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _historyList.where((item) {
      final okSearch = item['approver']!.toLowerCase().contains(
        _searchText.toLowerCase(),
      );
      final okDate = _filterDateStr == null || item['date'] == _filterDateStr;
      return okSearch && okDate;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        elevation: 0,
        title: const Text(
          'History',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 22,
          ),
        ),
      ),
      body: Container(
        color: Colors.teal.shade50,
        child: Padding(
          padding: const EdgeInsets.all(10), // <-- CHANGED
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _searchText = v),
                      decoration: InputDecoration(
                        hintText: 'Search by approver name',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, // <-- CHANGED
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            12,
                          ), // <-- CHANGED
                          borderSide: BorderSide.none, // <-- CHANGED
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // --- WIDGET REPLACED ---
                  // Replaced Material/InkWell with IconButton
                  // to match the style of student_browse_room_lists.dart
                  IconButton(
                    icon: const Icon(Icons.filter_alt, color: Colors.grey),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2024),
                        lastDate: DateTime(2026),
                        helpText: 'Select date for filter',
                      );
                      if (picked != null) {
                        setState(() => _filterDateStr = _yyyyMMdd(picked));
                      }
                    },
                  ),
                  // --- END OF CHANGE ---
                ],
              ),

              const SizedBox(height: 10), // <-- CHANGED

              Expanded(
                child: ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final it = filtered[i];
                    final isApproved = it['status'] == 'Approved';

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              it['room']!,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 5),
                            _textLine('Date', _prettyDate(it['date']!)),
                            _textLine('Time', it['time']!),
                            Row(
                              children: [
                                const Text(
                                  'Status: ',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black54,
                                  ),
                                ),
                                Text(
                                  it['status']!,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: isApproved
                                        ? Colors.green[700]
                                        : Colors.red[700],
                                  ),
                                ),
                              ],
                            ),
                            _textLine('Approver', it['approver']!),
                            if (!isApproved && it['note']!.isNotEmpty)
                              _textLine('Note', it['note']!),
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

  Widget _textLine(String title, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Text(
        '$title: $text',
        style: const TextStyle(fontSize: 14, color: Colors.black54),
      ),
    );
  }
}
