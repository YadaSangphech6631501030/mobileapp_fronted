// In booking page use ListView to create every element
// First item show current date and current time
// Contain 4 time slot 08:00-10:00, 10:00-12:00, 13:00-15:00, 15:00-17:00
// Student can book only 1 room per day
// Students cannot book past time slots, they can only book from the current time slot onwards.
// After select time slot student have to click confirm button after confirm show alert message Booking successful and bring user to request_status page

// lib/booking_page.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/room_model.dart';

class BookingPage extends StatefulWidget {
  final Room room;
  const BookingPage({super.key, required this.room});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  int selectedSlotIndex = -1;
  int bookedSlots = 0;
  late String currentDate;
  late String currentTime;
  late Timer timer;

  final Map<String, String> timeSlotStatus = {
    '08:00 - 10:00': 'disable',
    '10:00 - 12:00': 'reserved',
    '13:00 - 15:00': 'pending',
    '15:00 - 17:00': 'free',
  };

  @override
  void initState() {
    super.initState();
    _updateDateTime();
    timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateDateTime());
  }

  void _updateDateTime() {
    final now = DateTime.now();
    setState(() {
      currentDate = DateFormat('yyyy-MM-dd').format(now);
      currentTime = DateFormat('HH:mm').format(now);
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'disable':
        return Colors.grey;
      case 'reserved':
        return const Color(0xFFEFAE20);
      case 'pending':
        return const Color(0xFFC84D24);
      case 'free':
        return Colors.green;
      default:
        return Colors.black;
    }
  }

  @override
  Widget build(BuildContext context) {
    final slotKeys = timeSlotStatus.keys.toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(
          'Book: ${widget.room.roomName}',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF95C6C9),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date + Time
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade300,
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              margin: const EdgeInsets.symmetric(vertical: 6),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text(
                        "Today: $currentDate",
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.access_time, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text(
                        "Time: $currentTime",
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Time Slots
            ...slotKeys.map((slot) {
              final status = timeSlotStatus[slot]!;
              final index = slotKeys.indexOf(slot);
              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Colors.white, width: 3),
                ),
                color: getStatusColor(status),
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  title: Text(
                    slot,
                    style: const TextStyle(
                        fontWeight: FontWeight.w500, color: Colors.white),
                  ),
                  trailing: Text(
                    status.toUpperCase(),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  onTap: status.toLowerCase() != 'free'
                      ? null
                      : () {
                          setState(() {
                            if (selectedSlotIndex == index) {
                              selectedSlotIndex = -1;
                              bookedSlots = 0;
                            } else {
                              selectedSlotIndex = index;
                              bookedSlots = 1;
                            }
                          });
                        },
                ),
              );
            }).toList(),
            const SizedBox(height: 150),
          ],
        ),
      ),

      // Confirm Booking Bottom
      bottomSheet: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 60),
        child: Card(
          color: const Color(0xFF95C6C9),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Your booking status:\n $bookedSlots / 1 slots booked today.',
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.white),
                  ),
                ),
                ElevatedButton(
                  onPressed: selectedSlotIndex == -1
                      ? null
                      : () {
                          final selectedTime = slotKeys[selectedSlotIndex];
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              title: const Text(
                                'Confirm Booking',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              content: Text(
                                'DETAILS\n'
                                'Room: ${widget.room.roomName}\n'
                                'Date: $currentDate\n'
                                'Time: $currentTime\n'
                                'Slot: $selectedTime',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.black87,
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text(
                                    'OK',
                                    style: TextStyle(
                                        color: Colors.teal,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Confirm Booking'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
