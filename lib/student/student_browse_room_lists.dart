// lib/student/student_browse_room_lists.dart

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // For API calls
import 'dart:io'; // For SocketException

import 'booking_page.dart'; // Your booking page
// Ensure this import points correctly to your Room model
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
  String? _statusFilter; // null means 'All', 'Available', 'Disable'

  late final String _baseUrl;

  List<Room> _allRooms = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _setBaseUrl();
    _fetchRooms();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _setBaseUrl() {
    String? hostIp = dotenv.env['HOST_IP'];
    _baseUrl = 'http://$hostIp:3000/api';
  }

  Future<void> _fetchRooms() async {
    try {
      // Set loading state only if list isn't already populated
      // This allows the "Try Again" button to show a spinner,
      // while pull-to-refresh uses its own indicator.
      if (_allRooms.isEmpty) {
        setState(() {
          _isLoading = true;
        });
      }
      // Always clear previous error on a new fetch
      setState(() {
        _errorMessage = null;
      });

      final response = await http.get(Uri.parse('$_baseUrl/rooms'));

      if (response.statusCode == 200) {
        // Use the roomFromJson helper from the MODELS file
        final List<Room> loadedRooms = roomFromJson(response.body);
        setState(() {
          _allRooms = loadedRooms;
        });
      } else {
        setState(() {
          _errorMessage =
              'Failed to load rooms (Status Code: ${response.statusCode})';
        });
      }
    } on SocketException {
      setState(() {
        _errorMessage =
            'Network error. Please check your connection and the IP address.';
      });
    } catch (e) {
      // Catch FormatException specifically if JSON parsing fails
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
      // Always set loading to false when fetch completes or fails
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<Room> _getFilteredRooms() {
    return _allRooms.where((room) {
      final matchesSearch =
          _searchQuery.isEmpty ||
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
            ), // Corrected value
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
          ? Icon(Icons.check, color: primaryColor, size: 20)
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
    // --- MODIFICATION 1: Removed the _isLoading check from here ---
    // It is now handled in the main build method to allow RefreshIndicator
    // to work correctly.

    if (_errorMessage != null) {
      // --- MODIFICATION 2: Wrap error message in a ListView ---
      // This makes the error screen pull-to-refreshable.
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Container(
            height: MediaQuery.of(context).size.height * 0.5, // Give it space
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
                  onPressed: _fetchRooms, // "Try Again" still works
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
      // --- MODIFICATION 3: Wrap empty message in a ListView ---
      // This makes the "No rooms" screen pull-to-refreshable.
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Container(
            height: MediaQuery.of(context).size.height * 0.5, // Give it space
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

    // This is the standard list view when data is available
    return ListView.builder(
      itemCount: filteredRooms.length,
      itemBuilder: (context, index) {
        final room =
            filteredRooms[index]; // This 'room' is now correctly from models/room_model.dart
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
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasDescription)
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0, bottom: 4.0),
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
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isAvailable
                        ? const Color(0xFF587A7A)
                        : Colors.grey,
                  ),
                  // The error occurred here because 'room' was the wrong type
                  onPressed: isAvailable
                      ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookingPage(
                              room: room,
                              userId: widget.userId,
                            ), // This should now work
                          ),
                        )
                      : null,
                  child: const Text(
                    'Book',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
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
            // Search + Filter Bar
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(fontSize: 15),
                    decoration: InputDecoration(
                      hintText: 'Search room',
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF587A7A),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFE0F2F1),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFF587A7A),
                          width: 1.5,
                        ),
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
                    icon: const Icon(
                      Icons.filter_list,
                      color: Color(0xFF587A7A),
                    ),
                    tooltip: 'Filter by status',
                  ),
                ),
              ],
            ),

            // Active Status Filter Chip
            if (_statusFilter != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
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
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _statusFilter == 'Available'
                          ? Colors.green.shade800
                          : Colors.red.shade800,
                    ),
                    onDeleted: _clearStatusFilter,
                    deleteIconColor: _statusFilter == 'Available'
                        ? Colors.green.shade700
                        : Colors.red.shade700,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: _statusFilter == 'Available'
                            ? Colors.green.shade200
                            : Colors.red.shade200,
                      ),
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 8),

            // --- MODIFICATION 4: Added RefreshIndicator logic ---
            Expanded(
              child: (_isLoading && _allRooms.isEmpty)
                  ? const Center(
                      child: CircularProgressIndicator(),
                    ) // Initial load
                  : RefreshIndicator(
                      onRefresh: _fetchRooms, // Handle pull-to-refresh
                      child: _buildBody(), // Build the list/error/empty content
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
