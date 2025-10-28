// lib/models/request_model.dart
class BookingRequest {
  final String id;
  final String roomName;
  final String dateTime;
  final String status;
  final String studentName;

  BookingRequest({
    required this.id,
    required this.roomName,
    required this.dateTime,
    required this.status,
    required this.studentName,
  });

  factory BookingRequest.fromJson(Map<String, dynamic> json) {
    return BookingRequest(
      id: json['_id'] ?? json['id'],
      roomName: json['roomName'] ?? json['room'],
      dateTime: json['dateTime'] ?? json['date'],
      status: json['status'],
      studentName: json['studentName'] ?? json['student'],
    );
  }
}