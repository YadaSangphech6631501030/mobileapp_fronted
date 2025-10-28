//Use ListView
//Show request booking status (Show only Pending status request)

import 'package:flutter/material.dart';

class RequestStatus extends StatelessWidget {
  const RequestStatus({super.key});

  final List<Map<String, String>> requests = const [
    {
      'room': 'Room 101',
      'date': '28 Oct 2025',
      'time': '09:00 - 10:00',
      'status': 'Pending',
    },
    {
      'room': 'Room 102',
      'date': '28 Oct 2025',
      'time': '10:00 - 11:00',
      'status': 'Approved',
    },
    {
      'room': 'Room 103',
      'date': '29 Oct 2025',
      'time': '13:00 - 14:00',
      'status': 'Pending',
    },
    {
      'room': 'Room 104',
      'date': '30 Oct 2025',
      'time': '15:00 - 16:00',
      'status': 'Rejected',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final pendingRequests = requests
        .where((request) => request['status'] == 'Pending')
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          'Request Status',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF95C6C9),
      ),
      body: pendingRequests.isEmpty
          ? const Center(
              child: Text(
                'No pending requests.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: pendingRequests.length,
              itemBuilder: (context, index) {
                final request = pendingRequests[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  elevation: 3,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    title: Text(
                      request['room'] ?? '',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Date: ${request['date'] ?? ''}'),
                        Text('Time: ${request['time'] ?? ''}'),
                        Text(
                          'Status: ${request['status'] ?? ''}',
                          style: const TextStyle(color: Colors.orange),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
