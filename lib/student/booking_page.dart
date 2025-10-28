// In booking page use ListView to create every element
// First item show current date and current time
// Contain 4 time slot 08:00-10:00, 10:00-12:00, 13:00-15:00, 15:00-17:00
// Student can book only 1 room per day
// Students cannot book past time slots, they can only book from the current time slot onwards.
// After select time slot student have to click confirm button after confirm show alert message Booking successful and bring user to request_status page

// lib/booking_page.dart

import 'package:flutter/material.dart';
import '../models/room_model.dart'; // <-- ADD THIS LINE

class BookingPage extends StatelessWidget {
  final Room room; // This line will now be valid

  const BookingPage({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    // ... rest of your booking page code
    return Scaffold(
      appBar: AppBar(
        title: Text('Book: ${room.roomName}'),
        //...
      ),
      //...
    );
  }
}
