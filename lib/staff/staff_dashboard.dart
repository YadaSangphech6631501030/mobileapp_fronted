// ------------------------------------------------------------
//  StaffDashboard.dart (FULL VERSION - FIXED)
// ------------------------------------------------------------

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

const String _fontFamily = 'Roboto';

// ------------------------------------------------------------
//  MODEL: TIME SLOT
// ------------------------------------------------------------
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
    // --- FIXED ---
    // ใช้ Logic จาก LecturerDashboard เพื่อรองรับ key ทั้ง 'status' และ 'time_slot_status'
    final rawStatus =
        (json['status'] ?? json['time_slot_status'] ?? 'Free') as String;

    return TimeSlot(
      slotId: json['slot_id'] as int,
      timePeriod: json['time_period'] as String,
      status: rawStatus, // ใช้ค่าที่ผ่านการตรวจสอบแล้ว
    );
  }
}

// ------------------------------------------------------------
//  MODEL: ROOM
// ------------------------------------------------------------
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

// ------------------------------------------------------------
//  STAFF DASHBOARD
// ------------------------------------------------------------
class StaffDashboard extends StatefulWidget {
  const StaffDashboard({super.key});

  @override
  State<StaffDashboard> createState() => _StaffDashboardState();
}

class _StaffDashboardState extends State<StaffDashboard> {
  final String _apiUrl =
      "http://${dotenv.env['HOST_IP']}:3000/api/rooms/all-slots-today";

  List<Room> _rooms = [];
  bool _isLoading = true;
  String? _error;
  Timer? _pollingTimer;

  // Search
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Filter
  String? _statusFilter;

  // ------------------------------------------------------------
  //  INIT + AUTO REFRESH + SEARCH LISTENER
  // ------------------------------------------------------------
  @override
  void initState() {
    super.initState();

    debugPrint("StaffDashboard.initState() HOST_IP = ${dotenv.env['HOST_IP']}");

    _fetchRooms();
    _startPolling();

    _searchController.addListener(() {
      if (!mounted) return;
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  // ------------------------------------------------------------
  //  DISPOSE
  // ------------------------------------------------------------
  @override
  void dispose() {
    _pollingTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  //  AUTO REFRESH (POLLING)
  // ------------------------------------------------------------
  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (!_isLoading) {
        _fetchRooms(showLoadingSpinner: false);
      }
    });
  }

  // ------------------------------------------------------------
  //  FETCH ROOMS
  // ------------------------------------------------------------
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
        throw Exception("Failed to load rooms (Status ${response.statusCode})");
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          if (showLoadingSpinner) {
            _isLoading = false;
            _error = "Failed to fetch rooms: $e";
          }
        });
      }
    }
  }

  // ------------------------------------------------------------
  //  SEARCH + FILTER
  // ------------------------------------------------------------
  List<Room> _getFilteredRooms() {
    return _rooms.where((room) {
      final matchSearch =
          _searchQuery.isEmpty ||
          room.roomName.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchStatus =
          _statusFilter == null ||
          room.timeSlots.any((slot) {
            if (_statusFilter == 'Free') {
              return slot.status == 'Free' || slot.status == 'Available';
            }
            return slot.status == _statusFilter;
          });

      return matchSearch && matchStatus;
    }).toList();
  }

  // ------------------------------------------------------------
  //  UI - MAIN BUILD
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(
      context,
    ).textTheme.apply(fontFamily: _fontFamily);

    final filteredRooms = _getFilteredRooms();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Dashboard",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: const Color(0xFF95C6C9),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: const Color(0xFFF5F5F5),
      body: RefreshIndicator(
        onRefresh: _fetchRooms,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: _buildBodyContent(filteredRooms, textTheme),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  //  UI: LOADING / ERROR / EMPTY
  // ------------------------------------------------------------
  Widget _buildBodyContent(List<Room> filteredRooms, TextTheme textTheme) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      // --- FIXED --- (เพื่อให้เลื่อนจอได้ตอน error เหมือน Lecturer)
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

    final emptyMessage = filteredRooms.isEmpty ? "No rooms found" : "";

    final counts = _calculateStatusCounts(_rooms);

    return _buildDashboardBody(filteredRooms, counts, textTheme, emptyMessage);
  }

  // ------------------------------------------------------------
  //  UI: DASHBOARD BODY
  // ------------------------------------------------------------
  Widget _buildDashboardBody(
    List<Room> rooms,
    Map<String, int> counts,
    TextTheme textTheme,
    String emptyMessage,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //----------------------------------------------------------
        // STATUS GRID
        //----------------------------------------------------------
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildStatusCard(
              Icons.groups_outlined,
              'Free',
              counts['free']!,
              Colors.green.shade400,
              textTheme,
            ),
            _buildStatusCard(
              Icons.calendar_month_outlined,
              'Reserved',
              counts['reserved']!,
              const Color(0xFFEFAE20),
              textTheme,
            ),
            _buildStatusCard(
              Icons.pending_actions_outlined,
              'Pending',
              counts['pending']!,
              const Color(0xFF44D0FF),
              textTheme,
            ),
            _buildStatusCard(
              Icons.block,
              'Disabled',
              counts['disable']!,
              Colors.red.shade400,
              textTheme,
            ),
          ],
        ),

        const SizedBox(height: 24),
        Text(
          "Room",
          style: textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),

        //----------------------------------------------------------
        // SEARCH + FILTER BUTTON
        //----------------------------------------------------------
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: "Search room",
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF587A7A),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFE0F2F1),
                  // --- FIXED --- (เพิ่ม Padding ให้ช่อง Search สูงเท่า Lecturer)
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 0,
                  ),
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
                icon: const Icon(Icons.filter_list, color: Color(0xFF587A7A)),
                onPressed: _showStatusFilter,
              ),
            ),
          ],
        ),

        //----------------------------------------------------------
        // ACTIVE FILTER CHIP
        //----------------------------------------------------------
        if (_statusFilter != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Align(
              alignment: Alignment.centerLeft,
              // --- FIXED --- (เปลี่ยน Chip ให้เหมือน Lecturer)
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
                backgroundColor: _getStatusColor(
                  _statusFilter!,
                ).withOpacity(0.15),
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _getStatusColor(_statusFilter!),
                ),
                onDeleted: () => setState(() => _statusFilter = null),
                deleteIconColor: _getStatusColor(_statusFilter!),
              ),
            ),
          ),

        //----------------------------------------------------------
        // EMPTY MESSAGE
        //----------------------------------------------------------
        if (emptyMessage.isNotEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                emptyMessage,
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          ),

        // --- FIXED --- (เพิ่มระยะห่าง Sizedbox)
        const SizedBox(height: 12),

        //----------------------------------------------------------
        // ROOM LIST
        //----------------------------------------------------------
        ListView.builder(
          itemCount: rooms.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) =>
              _buildRoomCardWithSlots(rooms[index], textTheme),
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  //  UI: ROOM CARD + TIME SLOTS
  // ------------------------------------------------------------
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

    Color headerColor = room.status == 'Disable'
        ? Colors.red.shade50
        : Colors.green.shade100;

    return Card(
      // --- FIXED --- (เพิ่มสีขาวให้ Card)
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            // --- FIXED --- (เพิ่มความกว้างเต็ม)
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: headerColor,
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
            itemBuilder: (context, i) =>
                _buildTimeSlotRow(displayedSlots[i], textTheme),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  //  UI: TIME SLOT ROW
  // ------------------------------------------------------------
  Widget _buildTimeSlotRow(TimeSlot slot, TextTheme textTheme) {
    // --- FIXED --- (ใช้ตัวแปร displayStatus เหมือน Lecturer)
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
                "Status: ",
                style: textTheme.bodySmall!.copyWith(color: Colors.black54),
              ),
              Text(
                displayStatus, // <-- ใช้ตัวแปร
                style: textTheme.bodySmall!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: _getStatusColor(displayStatus), // <-- ใช้ตัวแปร
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  //  COLOR & COUNT HELPERS
  // ------------------------------------------------------------
  Map<String, int> _calculateStatusCounts(List<Room> rooms) {
    int free = 0, reserved = 0, pending = 0, disable = 0;

    for (var room in rooms) {
      for (var slot in room.timeSlots) {
        switch (slot.status) {
          case "Free":
          case "Available":
            free++;
            break;
          case "Reserved":
            reserved++;
            break;
          case "Pending":
            pending++;
            break;
          case "Disable":
            disable++;
            break;
        }
      }
    }

    return {
      "free": free,
      "reserved": reserved,
      "pending": pending,
      "disable": disable,
    };
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case "Free":
      case "Available":
        return Colors.green.shade600;
      case "Pending":
        return const Color(0xFF44D0FF);
      case "Reserved":
        return const Color(0xFFEFAE20);
      case "Disable":
        return Colors.red.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  // ------------------------------------------------------------
  //  STATUS CARD
  // ------------------------------------------------------------
  Widget _buildStatusCard(
    IconData icon,
    String title,
    int count,
    Color color,
    TextTheme textTheme,
  ) {
    return Card(
      color: color,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.white),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center, // <-- เพิ่มจาก Lecturer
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

  // ------------------------------------------------------------
  //  FILTER BOTTOM SHEET
  // ------------------------------------------------------------
  void _showStatusFilter() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 10), // <-- ใช้ 10 เหมือน Staff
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
                "Filter by Status",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            _buildFilterOption("All", Icons.clear_all, null, null),
            _buildFilterOption(
              "Free",
              Icons.check_circle,
              Colors.green,
              "Free",
            ),
            _buildFilterOption(
              "Reserved",
              Icons.event_busy,
              Colors.orange,
              "Reserved",
            ),
            _buildFilterOption(
              "Pending",
              Icons.pending_actions,
              Colors.blue,
              "Pending",
            ),
            _buildFilterOption("Disabled", Icons.block, Colors.red, "Disable"),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterOption(
    String name,
    IconData icon,
    Color? color,
    String? value,
  ) {
    final selected = _statusFilter == value;
    const primary = Color(0xFF587A7A);

    return ListTile(
      leading: Icon(icon, color: color ?? Colors.grey.shade700),
      title: Text(
        name,
        style: TextStyle(
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          color: selected ? primary : Colors.black87,
        ),
      ),
      trailing: selected
          ? const Icon(Icons.check, color: primary, size: 20)
          : null,
      onTap: () {
        setState(() => _statusFilter = value);
        Navigator.pop(context);
      },
    );
  }
}
