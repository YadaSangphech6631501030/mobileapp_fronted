// Use ListView for generate List of student request
// Each ListView contain request detail and Aprrove and Reject button
// If lecturer Reject request system will alert dialog that lecturer have to input reason why they reject request
// If lecturer Approve update request status
// Request detail must contain Room name, time slot, status and student name

// lib/staff/check_request.dart
// lib/staff/check_request.dart
import 'package:flutter/material.dart';

class CheckRequest extends StatefulWidget {
  const CheckRequest({super.key});

  @override
  State<CheckRequest> createState() => _CheckRequestState();
}

class _CheckRequestState extends State<CheckRequest> {
  List<Map<String, dynamic>> requests = [
    {
      'room': 'Room 101',
      'date': '20 Oct 2025, 10:00',
      'status': 'Pending',
      'student': 'Azzen’ka'
    },
    {
      'room': 'Room 102',
      'date': '20 Oct 2025, 12:00',
      'status': 'Pending',
      'student': 'Florentino'
    },
    {
      'room': 'Room 103',
      'date': '20 Oct 2025, 15:00',
      'status': 'Pending',
      'student': 'John Smith'
    },
  ];

  void approveRequest(int index) {
    setState(() {
      requests[index]['status'] = 'Approved';
    });
  }

  void rejectRequest(int index) {
    TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Request'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(
            hintText: 'Enter reason for rejection',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                requests[index]['status'] = 'Rejected';
                requests[index]['reason'] = reasonController.text;
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'Approved':
        return Colors.green;
      case 'Rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking request lists'),
        backgroundColor: Colors.teal,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: requests.length,
        itemBuilder: (context, index) {
          final request = requests[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    request['room'],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // 🔹 Date with icon
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(request['date']),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // 🔹 Status with icon
                  Row(
                    children: [
                      const Icon(Icons.info, size: 18, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(
                        request['status'],
                        style: TextStyle(
                          color: getStatusColor(request['status']),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // 🔹 Student name with icon
                  Row(
                    children: [
                      const Icon(Icons.person, size: 18, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(request['student']),
                    ],
                  ),

                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton(
                        onPressed: request['status'] == 'Pending'
                            ? () => approveRequest(index)
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                        child: const Text('Approve'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: request['status'] == 'Pending'
                            ? () => rejectRequest(index)
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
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
    );
  }
}

