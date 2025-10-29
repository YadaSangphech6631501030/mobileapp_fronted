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

  // ฟังก์ชันสำหรับอนุมัติคำขอ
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

  // กำหนดสีตามสถานะ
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
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Booking request lists'),
        backgroundColor: const Color(0xFF95C6C9),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: requests.length,
        itemBuilder: (context, index) {
          final request = requests[index];
          // ตรวจสอบสถานะว่า 'Pending' หรือไม่ เพื่อให้ปุ่มใช้งานได้
          final isPending = request['status'] == 'Pending';

          return Card(
            color: Colors.white,
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              // ใช้ Row เป็นหลักในการแบ่งสองคอลัมน์
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // คอลัมน์ที่ 1: รายละเอียด (ใช้ Expanded เพื่อให้ขยายเต็มพื้นที่ที่เหลือ)
                  Expanded(
                    flex: 3, // กำหนดสัดส่วน 3 ส่วน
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
                        Row(
                          children: [
                            const Icon(Icons.calendar_today,
                                size: 18, color: Colors.teal),
                            const SizedBox(width: 6),
                            const Text(
                              'Date: ',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Expanded(child: Text(request['date'])),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              getStatusIcon(request['status']),
                              size: 18,
                              color: getStatusColor(request['status']),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Status: ',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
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
                        Row(
                          children: [
                            const Icon(Icons.person,
                                size: 18, color: Colors.blueGrey),
                            const SizedBox(width: 6),
                            const Text(
                              'By: ',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(request['student']),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // คอลัมน์ที่ 2: ปุ่ม (ใช้ Expanded เพื่อให้ขยายเต็มพื้นที่ที่เหลือ)
                  Expanded(
                    flex: 1, // กำหนดสัดส่วน 1 ส่วน (ทำให้ส่วนรายละเอียดกว้างกว่า)
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisAlignment: MainAxisAlignment.center, // จัดให้อยู่ตรงกลางตามแนวตั้ง
                      children: [
                        ElevatedButton(
                          onPressed: isPending ? () => approveRequest(index) : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8), // ลด padding
                            minimumSize: Size(0, 35), // กำหนดความสูงขั้นต่ำ
                          ),
                          child: const Text(
                            'Approve',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: isPending ? () => rejectRequest(index) : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8), // ลด padding
                            minimumSize: Size(0, 35), // กำหนดความสูงขั้นต่ำ
                          ),
                          child: const Text(
                            'Reject',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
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

