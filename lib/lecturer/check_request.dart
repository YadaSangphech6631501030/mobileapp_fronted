// lib/staff/check_request.dart
import 'package:flutter/material.dart';

class CheckRequest extends StatefulWidget {
  const CheckRequest({super.key});

  @override
  State<CheckRequest> createState() => _CheckRequestState();
}

class _CheckRequestState extends State<CheckRequest> {
  // Using _ for private state variable
  final List<Map<String, dynamic>> _requests = [
    {
      'room': 'Room 101',
      'date': '20 Oct 2025, 10:00',
      'status': 'Pending',
      'student': 'Azzen’ka',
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
      'status': 'Approved', // Added for visual variety
      'student': 'John Smith',
    },
    {
      'room': 'Room 201',
      'date': '21 Oct 2025, 09:00',
      'status': 'Rejected', // Added for visual variety
      'student': 'Jane Doe',
      'reason': 'Room is under maintenance.',
    },
  ];

  void _approveRequest(int index) {
    setState(() {
      _requests[index]['status'] = 'Approved';
    });
    // In a real app, you would also send this update to your API
  }

  void _rejectRequest(int index) {
    TextEditingController reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        // Style: Apply rounded border
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          'Reason for Rejection',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: reasonController,
          decoration: InputDecoration(
            hintText: 'Enter reason...',
            // Style: Match search bar (filled, rounded, no border)
            filled: true,
            fillColor: const Color(0xFFF5F5F5), // Light grey background
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            // Style: Muted cancel text
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              if (reasonController.text.isNotEmpty) {
                setState(() {
                  _requests[index]['status'] = 'Rejected';
                  _requests[index]['reason'] = reasonController.text;
                });
                Navigator.pop(context);
                // In a real app, you would send this update to your API
              }
              // Optional: Show a small error if the reason is empty
            },
            // Style: Use red for destructive action
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Reject',
              style: TextStyle(color: Colors.white), // Style: White text
            ),
          ),
        ],
      ),
    );
  }

  // Style: Renamed to _getStatusColor and colors matched to style guide
  Color _getStatusColor(String status) {
    switch (status) {
      case 'Approved':
        return Colors.green; // Style: Green for success
      case 'Rejected':
        return Colors.redAccent; // Style: Red for error/rejection
      default: // Pending
        return Colors.orange.shade700; // A distinct "pending" color
    }
  }

  // กำหนดไอคอนตามสถานะ
  IconData getStatusIcon(String status) {
    switch (status) {
      case 'Approved':
        return Icons.check_circle;
      case 'Rejected':
        return Icons.cancel;
      default:
        return Icons.hourglass_bottom;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Style: Main background color
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        // Style: AppBar color
        backgroundColor: const Color(0xFF95C6C9),
        // Style: AppBar title
        title: const Text(
          'Check Requests',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        // Style: AppBar icon color
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _requests.isEmpty
          ? const Center(
              // Style: Empty state text
              child: Text(
                'No requests found.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              // Style: Main padding
              padding: const EdgeInsets.all(10),
              // FIX: Use _requests.length
              itemCount: _requests.length,
              itemBuilder: (context, index) {
                // FIX: Use _requests[index]
                final request = _requests[index];
                final status = request['status'] as String;
                final isPending = status == 'Pending';

                return Card(
                  // Style: Card properties
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  elevation: 3,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    // Style: Internal card padding
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request['room'],
                          style: const TextStyle(
                            // Style: Title size
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Student: ${request['student']}',
                          // Style: Subtitle size
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black54,
                          ),
                        ),
                        Text(
                          'Time: ${request['date']}',
                          // Style: Subtitle size
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Status: $status',
                          style: TextStyle(
                            // Style: Subtitle size
                            fontSize: 14,
                            color: _getStatusColor(status),
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        // Style: Added 'Reason' display if rejected
                        if (status == 'Rejected' && request['reason'] != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              'Reason: ${request['reason']}',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.red.shade700,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),

                        // Style: Only show buttons if pending
                        if (isPending) const Divider(height: 20),
                        if (isPending)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              // Reject Button
                              ElevatedButton(
                                // FIX: Call _rejectRequest
                                onPressed: () => _rejectRequest(index),
                                // Style: Destructive action color
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.redAccent,
                                ),
                                child: const Text(
                                  'Reject',
                                  // Style: White text
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Approve Button
                              ElevatedButton(
                                // FIX: Call _approveRequest
                                onPressed: () => _approveRequest(index),
                                // Style: Primary button color
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF587A7A),
                                ),
                                child: const Text(
                                  'Approve',
                                  // Style: White text
                                  style: TextStyle(color: Colors.white),
                                ),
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
