// lib/models/booking_model.dart

import 'dart:convert';

// Helper function to parse a list of bookings
List<Booking> bookingFromJson(String str) =>
    List<Booking>.from(json.decode(str).map((x) => Booking.fromJson(x)));

class Booking {
  final int historyId;
  final String roomName;
  final String bookingDate;
  final String timePeriod;
  final String status;
  final String? rejectReason;
  final String? approverName;

  Booking({
    required this.historyId,
    required this.roomName,
    required this.bookingDate,
    required this.timePeriod,
    required this.status,
    this.rejectReason,
    this.approverName,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    // The 'booking_date' field from the DB is a DATE or DATETIME.
    // We'll just take the first part (the date) if it's a full timestamp.
    String date = json["booking_date"] ?? '';
    if (date.contains('T')) {
      date = date.split('T')[0];
    }

    return Booking(
      historyId: json["history_id"],
      roomName: json["room_name"],
      bookingDate: date, // Use the cleaned-up date
      timePeriod: json["time_period"],
      status: json["status"],
      rejectReason: json["reject_reason"],
      approverName: json["approver_name"],
    );
  }
}
