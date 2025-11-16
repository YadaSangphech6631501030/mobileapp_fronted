// lib/student/student_browse_room_lists.dart

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'dart:async'; // ใช้ Timer auto refresh

import 'booking_page.dart';
import '../models/room_model.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class StudentBrowseRoomLists extends StatefulWidget {
  final int userId;

  const StudentBrowseRoomLists({super.key, required this.userId});

  @override
  State<StudentBrowseRoomLists> createState() => _StudentBrowseRoomListsState();
}

class _StudentBrowseRoomListsState extends State<StudentBrowseRoomLists> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _statusFilter;

  late final String _baseUrl;

  List<Room> _allRooms = [];
  bool _isLoading = true;
  String? _errorMessage;

  Timer? _autoRefreshTimer; // timer auto refresh

  @override
  void initState() {
    super.initState();
    _setBaseUrl();
    _fetchRooms(); // โหลดรอบแรก

    // Auto refresh ทุก 10 วินาที (แบบไม่โชว์โหลดเต็มจอ)
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (!mounted) return;
      _fetchRooms(showFullLoading: false);
    });

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _autoRefreshTimer?.cancel(); // ยกเลิก timer
    super.dispose();
  }

  void _setBaseUrl() {
    String? hostIp = dotenv.env['HOST_IP'];
    if (hostIp == null || hostIp.isEmpty) {
      debugPrint("HOST_IP not found in .env, using fallback 10.0.2.2");
      hostIp = '10.0.2.2';
    }
    _baseUrl = 'http://$hostIp:3000/api';
  }

  Future<void> _fetchRooms({bool showFullLoading = true}) async {
    try {
      if (showFullLoading) {
        setState(() {
          _isLoading = true;
          _errorMessage = null;
        });
      }

      final response = await http.get(Uri.parse('$_baseUrl/rooms'));

      if (response.statusCode == 200) {
        final List<Room> loadedRooms = roomFromJson(response.body);
        if (!mounted) return;
        setState(() {
          _allRooms = loadedRooms;
          _errorMessage = null;
        });
      } else {
        final msg =
            'Failed to load rooms (Status Code: ${response.statusCode})';
        if (!mounted) return;
        setState(() {
          _errorMessage = msg;
        });
      }
    } on SocketException {
      if (!showFullLoading) return; // ถ้าเป็น auto refresh เบื้องหลังไม่ต้องฟ้อง
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Network error. Please check your connection and the IP address.';
      });
    } catch (e) {
      if (!showFullLoading) return;
      if (!mounted) return;
      if (e is FormatException) {
        setState(() {
          _errorMessage =
              'Failed to parse server response. Check server data format.';
        });
      } else {
        setState(() {
          _errorMessage = 'An unexpected error occurred: $e';
        });
      }
    } finally {
      if (!mounted) return;
      if (showFullLoading) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  List<Room> _getFilteredRooms() {
    return _allRooms.where((room) {
      final matchesSearch = _searchQuery.isEmpty ||
          room.roomName.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesStatus =
          _statusFilter == null || room.status == _statusFilter;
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
              'Available',
              Icons.check_circle,
              Colors.green,
              'Available',
            ),
            _buildFilterOption(
              'Disable',
              Icons.cancel,
              Colors.red,
              'Disable',
            ),
            const SizedBox(height: 20),
          ],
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

  Widget _buildBody() {
    if (_errorMessage != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Container(
            height: MediaQuery.of(context).size.height * 0.5,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => _fetchRooms(),
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final filteredRooms = _getFilteredRooms();

    if (filteredRooms.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Container(
            height: MediaQuery.of(context).size.height * 0.5,
            child: const Center(
              child: Text(
                'No rooms found.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      itemCount: filteredRooms.length,
      itemBuilder: (context, index) {
        final room = filteredRooms[index];
        final isAvailable = room.status == 'Available';
        final hasDescription =
            room.roomDescription != null && room.roomDescription!.isNotEmpty;

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          elevation: 3,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            isThreeLine: hasDescription,
            title: Text(
              room.roomName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasDescription)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 4),
                    child: Text(
                      room.roomDescription!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                Text(
                  'Status: ${room.status}',
                  style: TextStyle(
                    color: isAvailable ? Colors.green : Colors.redAccent,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isAvailable ? const Color(0xFF587A7A) : Colors.grey,
              ),
              onPressed: isAvailable
                  ? () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookingPage(
                            room: room,
                            userId: widget.userId,
                          ),
                        ),
                      )
                  : null,
              child: const Text(
                'Book',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          'Browse Room Lists',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF95C6C9),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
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
                    icon: const Icon(
                      Icons.filter_list,
                      color: Color(0xFF587A7A),
                    ),
                    onPressed: _showStatusFilter,
                  ),
                ),
              ],
            ),

            if (_statusFilter != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Chip(
                    label: Text(_statusFilter!),
                    avatar: Icon(
                      _statusFilter == 'Available'
                          ? Icons.check_circle
                          : Icons.cancel,
                      size: 16,
                      color: _statusFilter == 'Available'
                          ? Colors.green.shade700
                          : Colors.red.shade700,
                    ),
                    backgroundColor: _statusFilter == 'Available'
                        ? Colors.green.shade100
                        : Colors.red.shade100,
                    onDeleted: _clearStatusFilter,
                  ),
                ),
              ),

            const SizedBox(height: 8),

            Expanded(
              child: (_isLoading && _allRooms.isEmpty)
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: () => _fetchRooms(),
                      child: _buildBody(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
