// lib/models/room_model.dart

import 'dart:convert';

// -----------------------------------------------------------------
// ADD THIS HELPER FUNCTION
// This was the missing piece. It takes the raw JSON string
// and turns it into a List<Room>.
List<Room> roomFromJson(String str) =>
    List<Room>.from(json.decode(str).map((x) => Room.fromJson(x)));
// -----------------------------------------------------------------

class Room {
  final int roomId;
  final String roomName;
  final String? roomDescription;
  final String? createdBy;
  final String status;

  Room({
    required this.roomId,
    required this.roomName,
    this.roomDescription,
    this.createdBy,
    required this.status,
  });

  // Your existing .fromJson factory is perfect.
  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      roomId: json['room_id'] as int,
      roomName: json['room_name'] as String,
      roomDescription: json['room_description'] as String?,
      createdBy: json['created_by']?.toString(), // This is good
      status: json['status'] as String,
    );
  }
}
