// lib/models/room_model.dart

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

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      // --- FIX IS HERE ---
      // We explicitly cast fields to their expected types.
      // For any field that might be an 'int' but needs to be a 'String',
      // we check for null and then use .toString() to convert it.
      roomId: json['room_id'] as int,
      roomName: json['room_name'] as String,
      roomDescription: json['room_description'] as String?,

      // This is the most likely fix.
      // If 'created_by' is null, it stays null.
      // If it's a number (like 101) or a string ("admin"),
      // .toString() will safely convert it to a String.
      createdBy: json['created_by']?.toString(),

      status: json['status'] as String,
    );
  }
}
