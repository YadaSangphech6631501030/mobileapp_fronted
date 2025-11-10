
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

const String _fontFamily = 'Roboto'; 

//Time slot
class TimeSlot {
  final int slotId;
  final String timePeriod;
  final String status; 

  TimeSlot({
    required this.slotId,
    required this.timePeriod,
    required this.status,
  });

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      slotId: json['slot_id'] as int,
      timePeriod: json['time_period'] as String,
      status: json['status'] as String,
    );
  }
}

class Room {
  final int roomId;
  final String roomName;
  final String status; 
  final List<TimeSlot> timeSlots; 

  Room({
    required this.roomId,
    required this.roomName,
    required this.status,
    required this.timeSlots,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    var slotsFromJson = json['timeSlots'] as List;
    List<TimeSlot> slotList = slotsFromJson
        .map((slotJson) => TimeSlot.fromJson(slotJson))
        .toList();

    return Room(
      roomId: json['room_id'] as int,
      roomName: json['roomName'] as String, 
      status: json['status'] as String,
      timeSlots: slotList,
    );
  }
}

class LecturerDashboard extends StatefulWidget { 
  const LecturerDashboard({super.key});

  @override
  State<LecturerDashboard> createState() => _LecturerDashboardState();
}

class _LecturerDashboardState extends State<LecturerDashboard> {
  final String _apiUrl = "http://${dotenv.env['HOST_IP']}:3000/api/rooms/all-slots-today";

  List<Room> _rooms = [];
  bool _isLoading = true;
  String? _error;
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _fetchRooms();
    _startPolling();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  void _startPolling() {
    _pollingTimer?.cancel(); 
    _pollingTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      if (!_isLoading) {
        _fetchRooms(showLoadingSpinner: false);
      }
    });
  }

  Future<void> _fetchRooms({bool showLoadingSpinner = true}) async {
    if (showLoadingSpinner) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final response = await http
          .get(Uri.parse(_apiUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        List<dynamic> jsonList = json.decode(response.body);
        if (mounted) {
          setState(() {
            _rooms = jsonList.map((json) => Room.fromJson(json)).toList();
            _isLoading = false;
            _error = null;
          });
        }
      } else {
        throw Exception(
          'Failed to load rooms (Status code: ${response.statusCode})',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          if (showLoadingSpinner) {
            _isLoading = false;
            _error = 'Failed to fetch rooms: $e';
          }
        });
      }
    }
  }

  Map<String, int> _calculateStatusCounts(List<Room> rooms) {
    int free = 0;
    int reserved = 0;
    int pending = 0;
    int disable = 0;

    for (var room in rooms) {
      for (var slot in room.timeSlots) {
        switch (slot.status) {
          case 'Free':
            free++;
            break;
          case 'Reserved':
            reserved++;
            break;
          case 'Pending':
            pending++;
            break;
          case 'Disable':
            disable++;
            break;
        }
      }
    }

    return {
      'free': free,
      'reserved': reserved,
      'pending': pending,
      'disable': disable,
    };
  }

  
  Color _getStatusColor(String status) {
    switch (status) {
      case 'Free':
      case 'Available':
        return Colors.green.shade600;
      case 'Pending':
        return const Color(0xFF44D0FF);
      case 'Disable':
        return Colors.red.shade600;
      case 'Reserved':
        return const Color(0xFFEFAE20);
      default:
        return Colors.grey.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme.apply(fontFamily: _fontFamily);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Dashboard',
          style: textTheme.titleLarge!.copyWith( 
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: const Color(0xFF95C6C9),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: const Color(0xFFF5F5F5),
      body: RefreshIndicator(
        onRefresh: _fetchRooms,
        child: _buildBodyContent(textTheme), 
      ),
    );
  }

  Widget _buildBodyContent(TextTheme textTheme) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_error != null) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text(
                    'Error fetching data:\n$_error',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium!.copyWith(color: Colors.red),
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    if (_rooms.isEmpty) {
      return Center(child: Text('No rooms found.', style: textTheme.bodyLarge));
    }

    final counts = _calculateStatusCounts(_rooms);
    return _buildDashboardBody(_rooms, counts, textTheme);
  }

  Widget _buildDashboardBody(List<Room> rooms, Map<String, int> counts, TextTheme textTheme) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Status Grid ---
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildStatusCard(
                icon: Icons.groups_outlined,
                title: 'Free', 
                count: counts['free']!,
                color: Colors.green.shade400,
                textTheme: textTheme, 
              ),
              _buildStatusCard(
                icon: Icons.calendar_month_outlined,
                title: 'Reserved', 
                count: counts['reserved']!,
                color: const Color(0xFFEFAE20),
                textTheme: textTheme, 
              ),
              _buildStatusCard(
                icon: Icons.pending_actions_outlined,
                title: 'Pending',
                count: counts['pending']!,
                color: const Color(0xFF44D0FF),
                textTheme: textTheme, 
              ),
              
              _buildStatusCard(
                icon: Icons.block,
                title: 'Disabled', 
                count: counts['disable']!, 
                color: Colors.red.shade400,
                textTheme: textTheme, 
              ),
            ],
          ),

          const SizedBox(height: 24),

          //show Room 
          Text(
            'Room',
            style: textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),

          ListView.builder(
            itemCount: rooms.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final room = rooms[index];
              return _buildRoomCardWithSlots(room, textTheme); 
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRoomCardWithSlots(Room room, TextTheme textTheme) {
    Color roomHeaderColor = room.status == 'Disable' 
        ? Colors.red.shade50 
        : Colors.green.shade100;

    return Card(
      color: Colors.white,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
  
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: roomHeaderColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  room.roomName,
                  style: textTheme.titleSmall!.copyWith( 
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                
              ],
            ),
          ),

          // List of Time Slots
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: room.timeSlots.length,
            itemBuilder: (context, index) {
              return _buildTimeSlotRow(room.timeSlots[index], textTheme); 
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSlotRow(TimeSlot slot, TextTheme textTheme) {
    String displayStatus = slot.status; 
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Time Period
          Text(
            slot.timePeriod,
            style: textTheme.bodyMedium!.copyWith( 
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
          // Status
          Row(
            children: [
              Text(
                'Status: ',
                style: textTheme.bodySmall!.copyWith(
                  color: Colors.black54,
                ),
              ),
              Text(
                displayStatus,
                style: textTheme.bodySmall!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: _getStatusColor(slot.status),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  // Widget _buildStatusCard 
  Widget _buildStatusCard({
    required IconData icon,
    required String title,
    required int count,
    required Color color,
    required TextTheme textTheme, 
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: color,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.white),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleSmall!.copyWith( 
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              count.toString(),
              style: textTheme.headlineSmall!.copyWith( 
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}