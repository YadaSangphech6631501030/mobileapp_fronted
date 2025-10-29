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
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey), // Muted cancel text
            ),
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

  // Helper widget for showing status with correct colors
  Widget _buildStatus(String status) {
    Color color;
    switch (status) {
      case 'Approved':
        color = Colors.green; // Style: Green for success
        break;
      case 'Rejected':
        color = Colors.redAccent; // Style: Red for error/rejection
        break;
      default: // Pending
        color = Colors.orange.shade700; // A distinct "pending" color
    }
    return Text(
      'Status: $status',
      style: TextStyle(
        fontSize: 14, // Style: Match subtitle font size
        color: color,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Filter for pending requests to decide on empty state
    final pendingRequests = _requests
        .where((r) => r['status'] == 'Pending')
        .toList();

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
        // Optional: Add back button color if needed
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(10.0), // Style: Main padding
        child: _requests.isEmpty
            ? const Center(
                // Style: Empty state text
                child: Text(
                  'No requests found.',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              )
            : ListView.builder(
                itemCount: _requests.length,
                itemBuilder: (context, index) {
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
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Request Details
                          Text(
                            request['room'], // Room Name
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16, // Style: Title size
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Student: ${request['student']}',
                            style: const TextStyle(
                              fontSize: 14, // Style: Subtitle size
                              color: Colors.black54,
                            ),
                          ),
                          Text(
                            'Time: ${request['date']}',
                            style: const TextStyle(
                              fontSize: 14, // Style: Subtitle size
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 4),
                          _buildStatus(status), // Use helper for status
                          // Show reason if rejected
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

                          // Show buttons only if pending
                          if (isPending) const Divider(height: 20),
                          if (isPending)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                // Reject Button (TextButton for less emphasis)
                                TextButton(
                                  onPressed: () => _rejectRequest(index),
                                  child: const Text(
                                    'Reject',
                                    style: TextStyle(
                                      color: Colors.redAccent,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Approve Button
                                ElevatedButton(
                                  // Style: Primary button color
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF587A7A),
                                  ),
                                  onPressed: () => _approveRequest(index),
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
      ),
    );
  }
}
