// In booking page use ListView to create every element
// First item show current date and current time
// Contain 4 time slot 08:00-10:00, 10:00-12:00, 13:00-15:00, 15:00-17:00
// Student can book only 1 room per day
// Students cannot book past time slots, they can only book from the current time slot onwards.
// After select time slot student have to click confirm button after confirm show alert message Booking successful and bring user to request_status page

import 'package:flutter/material.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
