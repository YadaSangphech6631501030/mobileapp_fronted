import 'package:flutter/material.dart';

class LecturerHistory extends StatefulWidget {
  const LecturerHistory({super.key});

  @override
  State<LecturerHistory> createState() => _LecturerHistoryState();
}

class _LecturerHistoryState extends State<LecturerHistory> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchText = '';
  String? _filterDateStr; // yyyy-MM-dd

  /// Mock data:
  /// - Approved => ไม่มี note
  /// - Reject   => มี note
  final List<Map<String, String>> _historyList = [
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

  String _yyyyMMdd(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final filtered = _historyList.where((item) {
      final okSearch = item['student']!.toLowerCase().contains(
        _searchText.toLowerCase(),
      );
      final okDate = _filterDateStr == null || item['date'] == _filterDateStr;
      return okSearch && okDate;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF95C6C9),
        elevation: 0,
        title: const Text(
          'History',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 24,
          ),
        ),
      ),
      body: Container(
        color: Colors.teal.shade50,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Search + Filter
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _searchText = v),
                      decoration: InputDecoration(
                        hintText: 'Search by student name',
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
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: const BorderSide(color: Colors.black12),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () async {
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
                      child: const SizedBox(
                        height: 42,
                        width: 42,
                        child: Icon(Icons.filter_alt_rounded),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // List
              Expanded(
                child: ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final it = filtered[i];
                    final approved = it['status'] == 'Approved';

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
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            _line('Date', _prettyDate(it['date']!)),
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
      ),
    );
  }

  // pretty date 'yyyy-MM-dd' -> 'd Mon yyyy' (no extra packages)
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
