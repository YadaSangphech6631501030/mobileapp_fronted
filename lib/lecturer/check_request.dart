// Use ListView for generate List of student request
// Each ListView contain request detail and Aprrove and Reject button
// If lecturer Reject request system will alert dialog that lecturer have to input reason why they reject request
// If lecturer Approve update request status
// Request detail must contain Room name, time slot, status and student name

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking request lists'),
        backgroundColor: const Color(0xFF87CECB), // ฟ้าอ่อนเหมือนในภาพ
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ListView.builder(
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final request = requests[index];
            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request['room'],
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text('Date: ${request['date']}'),
                    const SizedBox(height: 2),
                    Text(
                      'Status: ${request['status']}',
                      style: TextStyle(
                        color: request['status'] == 'Pending'
                            ? Colors.orange
                            : (request['status'] == 'Approved' ? Colors.green : Colors.red),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text('By: ${request['student']}'),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton(
                          onPressed: request['status'] == 'Pending'
                              ? () => approveRequest(index)
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            minimumSize: const Size(70, 30),
                          ),
                          child: const Text('Approve', style: TextStyle(fontSize: 12)),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: request['status'] == 'Pending'
                              ? () => rejectRequest(index)
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            minimumSize: const Size(70, 30),
                          ),
                          child: const Text('Reject', style: TextStyle(fontSize: 12)),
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
