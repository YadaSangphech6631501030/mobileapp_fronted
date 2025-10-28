// Use ListView for generate List of student request
// Each ListView contain request detail and Aprrove and Reject button
// If lecturer Reject request system will alert dialog that lecturer have to input reason why they reject request
// If lecturer Approve update request status
// Request detail must contain Room name, time slot, status and student name

import 'package:flutter/material.dart';

class CheckRequest extends StatefulWidget {
  const CheckRequest({super.key});

  @override
  State<CheckRequest> createState() => _CheckRequestState();
}

class _CheckRequestState extends State<CheckRequest> {
  final List<Map<String, String>> requests = [
    {
      'room': 'Room 101',
      'date': '20 Oct 2025, 10:00',
      'status': 'Pending',
      'student': 'AzenKa',
    },
    {
      'room': 'Room 102',
      'date': '20 Oct 2025, 12:00',
      'status': 'Pending',
      'student': 'Florentino',
    },
    {
      'room': 'Room 103',
      'date': '20 Oct 2025, 15:00',
      'status': 'Pending',
      'student': 'John Smith',
    },
  ];

  void _approveRequest(int index) {
    setState(() {
      requests[index]['status'] = 'Approved';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Request approved successfully!')),
    );
  }

  void _rejectRequest(int index) {
    final TextEditingController reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Please provide a reason for rejection:'),
            const SizedBox(height: 10),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                hintText: 'Enter reason',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                requests[index]['status'] = 'Rejected';
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Request rejected!')),
              );
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking request lists'),
        backgroundColor: Colors.teal[200],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.builder(
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final req = requests[index];
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8.0),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(req['room']!,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Date: ${req['date']}'),
                    Text('Status: ${req['status']}'),
                    Text('By: ${req['student']}'),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green),
                          onPressed: () => _approveRequest(index),
                          child: const Text('Approve'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red),
                          onPressed: () => _rejectRequest(index),
                          child: const Text('Reject'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

