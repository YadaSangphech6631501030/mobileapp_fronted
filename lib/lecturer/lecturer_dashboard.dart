import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

const String _fontFamily = 'Roboto';

// ---------------- TIME SLOT MODEL ----------------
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
    // รองรับทั้ง key status (จาก all-slots-today เดิม) และ time_slot_status (จาก /rooms/:id/slots)
    final rawStatus =
        (json['status'] ?? json['time_slot_status'] ?? 'Free') as String;

    return TimeSlot(
      slotId: json['slot_id'] as int,
      timePeriod: json['time_period'] as String,
      status: rawStatus,
    );
  }
}

// ---------------- ROOM MODEL ----------------
class Room {
  final int roomId;
  final String roomName;
  final String status; // Available / Disable
  final List<TimeSlot> timeSlots;

  Room({
    required this.roomId,
    required this.roomName,
    required this.status,
    required this.timeSlots,
  });
}

class LecturerDashboard extends StatefulWidget {
  const LecturerDashboard({super.key});

  @override
  State<LecturerDashboard> createState() => _LecturerDashboardState();
}

class _LecturerDashboardState extends State<LecturerDashboard> {
  late final String _baseUrl;

  List<Room> _rooms = [];
  bool _isLoading = true;
  String? _error;
  Timer? _pollingTimer;

  // Search & filter
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _statusFilter;

  @override
  void initState() {
    super.initState();

    final hostIp = dotenv.env['HOST_IP'];
    debugPrint('LecturerDashboard.initState() HOST_IP=${hostIp ?? "null"}');
    _baseUrl = 'http://${hostIp ?? "10.0.2.2"}:3000/api';

    _fetchRooms();
    _startPolling();

    _searchController.addListener(() {
      if (!mounted) return;
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (!_isLoading) {
        _fetchRooms(showLoadingSpinner: false);
      }
    });
  }

  // ---------------- FETCH ROOMS + SLOTS ----------------
  Future<void> _fetchRooms({bool showLoadingSpinner = true}) async {
    if (showLoadingSpinner) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      // 1) ดึงรายชื่อห้องจาก /rooms (PUBLIC)
      final roomsRes = await http
          .get(Uri.parse('$_baseUrl/rooms'))
          .timeout(const Duration(seconds: 10));

      if (roomsRes.statusCode != 200) {
        throw Exception(
            'Failed to load rooms (Status code: ${roomsRes.statusCode})');
      }

      final List<dynamic> roomsJson = json.decode(roomsRes.body);

      // 2) สำหรับแต่ละห้อง ไปดึง time slots จาก /rooms/:roomId/slots (PUBLIC)
      final List<Room> loadedRooms = [];
      for (final roomJson in roomsJson) {
        final int roomId = roomJson['room_id'] as int;
        final String roomName = roomJson['room_name'] as String;
        final String status = roomJson['status'] as String;

        List<TimeSlot> slots = [];
        try {
          final slotsRes = await http
              .get(Uri.parse('$_baseUrl/rooms/$roomId/slots'))
              .timeout(const Duration(seconds: 10));

          if (slotsRes.statusCode == 200) {
            final List<dynamic> slotsJson = json.decode(slotsRes.body);
            slots = slotsJson
                .map((s) => TimeSlot.fromJson(s as Map<String, dynamic>))
                .toList();
          } else {
            debugPrint(
                'Failed to load slots for room $roomId: ${slotsRes.statusCode}');
          }
        } catch (e) {
          debugPrint('Error loading slots for room $roomId: $e');
        }

        loadedRooms.add(
          Room(
            roomId: roomId,
            roomName: roomName,
            status: status,
            timeSlots: slots,
          ),
        );
      }

      if (!mounted) return;
      setState(() {
        _rooms = loadedRooms;
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        if (showLoadingSpinner) {
          _isLoading = false;
          _error = 'Failed to fetch rooms: $e';
        }
      });
    }
  }
  // ---------------- SEARCH & FILTER ----------------
  List<Room> _getFilteredRooms() {
    return _rooms.where((room) {
      final matchesSearch = _searchQuery.isEmpty ||
          room.roomName.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesStatus = _statusFilter == null ||
          room.timeSlots.any((slot) {
            if (_statusFilter == 'Free') {
              return slot.status == 'Free' || slot.status == 'Available';
            }
            return slot.status == _statusFilter;
          });

      return matchesSearch && matchesStatus;
    }).toList();
  }

  void _showStatusFilter() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Filter by Status',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              _buildFilterOption('All', Icons.clear_all, null, null),
              _buildFilterOption(
                  'Free', Icons.check_circle, Colors.green, 'Free'),
              _buildFilterOption('Reserved', Icons.event_busy, Colors.orange,
                  'Reserved'),
              _buildFilterOption('Pending', Icons.pending_actions, Colors.blue,
                  'Pending'),
              _buildFilterOption(
                  'Disabled', Icons.block, Colors.red, 'Disable'),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterOption(
    String title,
    IconData icon,
    Color? color,
    String? value,
  ) {
    final isSelected = _statusFilter == value;
    const primaryColor = Color(0xFF587A7A);

    return ListTile(
      leading: Icon(icon, color: color ?? Colors.grey.shade700),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? primaryColor : Colors.black87,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check, color: primaryColor, size: 20)
          : null,
      onTap: () {
        setState(() {
          _statusFilter = value;
        });
        Navigator.pop(context);
      },
    );
  }

  void _clearStatusFilter() {
    setState(() {
      _statusFilter = null;
    });
  }

  // ---------------- STATUS COUNT ----------------
  Map<String, int> _calculateStatusCounts(List<Room> rooms) {
    int free = 0;
    int reserved = 0;
    int pending = 0;
    int disable = 0;

    for (var room in rooms) {
      for (var slot in room.timeSlots) {
        switch (slot.status) {
          case 'Free':
          case 'Available':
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
  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme =
        Theme.of(context).textTheme.apply(fontFamily: _fontFamily);

    final filteredRooms = _getFilteredRooms();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Dashboard',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: const Color(0xFF95C6C9),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: const Color(0xFFF5F5F5),
      body: RefreshIndicator(
        onRefresh: () => _fetchRooms(), // ⬅️ ต้องห่อเป็น lambda
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                const SizedBox(height: 12),
                _buildBodyContent(filteredRooms, textTheme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBodyContent(List<Room> filteredRooms, TextTheme textTheme) {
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

    String emptyRoomMessage = '';
    if (filteredRooms.isEmpty) {
      emptyRoomMessage = 'No rooms found';
    }

    final counts = _calculateStatusCounts(_rooms);

    return _buildDashboardBody(
      filteredRooms,
      counts,
      textTheme,
      emptyRoomMessage,
    );
  }

  Widget _buildDashboardBody(
    List<Room> rooms,
    Map<String, int> counts,
    TextTheme textTheme,
    String emptyRoomMessage,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _buildStatusCard(Icons.groups_outlined, 'Free', counts['free']!,
                Colors.green.shade400, textTheme),
            _buildStatusCard(
                Icons.calendar_month_outlined,
                'Reserved',
                counts['reserved']!,
                const Color(0xFFEFAE20),
                textTheme),
            _buildStatusCard(
                Icons.pending_actions_outlined,
                'Pending',
                counts['pending']!,
                const Color(0xFF44D0FF),
                textTheme),
            _buildStatusCard(Icons.block, 'Disabled', counts['disable']!,
                Colors.red.shade400, textTheme),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Room',
          style: textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search room',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF587A7A),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFE0F2F1),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.teal.shade200),
              ),
              child: IconButton(
                onPressed: _showStatusFilter,
                icon: const Icon(Icons.filter_list, color: Color(0xFF587A7A)),
              ),
            ),
          ],
        ),
        if (_statusFilter != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                label: Text(_statusFilter!),
                avatar: Icon(
                  _statusFilter == 'Free'
                      ? Icons.check_circle
                      : _statusFilter == 'Pending'
                          ? Icons.pending_actions
                          : _statusFilter == 'Reserved'
                              ? Icons.event_busy
                              : Icons.block,
                  size: 16,
                  color: _getStatusColor(_statusFilter!),
                ),
                backgroundColor:
                    _getStatusColor(_statusFilter!).withOpacity(0.15),
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _getStatusColor(_statusFilter!),
                ),
                onDeleted: _clearStatusFilter,
                deleteIconColor: _getStatusColor(_statusFilter!),
              ),
            ),
          ),
        if (emptyRoomMessage.isNotEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                emptyRoomMessage,
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          ),
        const SizedBox(height: 12),
        ListView.builder(
          itemCount: rooms.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            return _buildRoomCardWithSlots(rooms[index], textTheme);
          },
        ),
      ],
    );
  }

  Widget _buildRoomCardWithSlots(Room room, TextTheme textTheme) {
    List<TimeSlot> displayedSlots = _statusFilter == null
        ? room.timeSlots
        : room.timeSlots.where((slot) {
            if (_statusFilter == 'Free') {
              return slot.status == 'Free' || slot.status == 'Available';
            }
            return slot.status == _statusFilter;
          }).toList();

    if (displayedSlots.isEmpty) return const SizedBox();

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
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: roomHeaderColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Text(
              room.roomName,
              style: textTheme.titleSmall!.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: displayedSlots.length,
            itemBuilder: (context, index) {
              return _buildTimeSlotRow(displayedSlots[index], textTheme);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSlotRow(TimeSlot slot, TextTheme textTheme) {
    final String displayStatus = slot.status;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            slot.timePeriod,
            style: textTheme.bodyMedium!.copyWith(
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
          Row(
            children: [
              Text(
                'Status: ',
                style: textTheme.bodySmall!.copyWith(color: Colors.black54),
              ),
              Text(
                displayStatus,
                style: textTheme.bodySmall!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: _getStatusColor(displayStatus),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(
    IconData icon,
    String title,
    int count,
    Color color,
    TextTheme textTheme,
  ) {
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
