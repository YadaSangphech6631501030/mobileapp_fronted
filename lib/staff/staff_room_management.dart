import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// --- Data Model ---
class Room {
  final int roomId;
  String roomName;
  String? roomDescription;
  String status;

  Room({
    required this.roomId,
    required this.roomName,
    this.roomDescription,
    required this.status,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      roomId: json['room_id'],
      roomName: json['room_name'],
      roomDescription: json['room_description'],
      status: json['status'] ?? 'Disable',
    );
  }
}

// --- Main Widget ---
class StaffRoomManagement extends StatefulWidget {
  const StaffRoomManagement({super.key});

  @override
  State<StaffRoomManagement> createState() => _StaffRoomManagementState();
}

class _StaffRoomManagementState extends State<StaffRoomManagement> {
  late String _baseUrl; // will be set dynamically

  int _selectedIndex = 1;
  List<Room> _rooms = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _setBaseUrl();
    _fetchRooms();
  }

  // --- Detect Correct Base URL ---
  void _setBaseUrl() {
    // --- USE YOUR COMPUTER'S WI-FI IP HERE ---
    const String hostIp = '192.168.1.103'; // <-- Your IP
    _baseUrl = 'http://$hostIp:3000/api';
  }

  // --- API METHODS ---

  Future<void> _fetchRooms() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/rooms'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _rooms = data.map((json) => Room.fromJson(json)).toList();
          _isLoading = false;
        });
      } else {
        throw HttpException('Server returned status ${response.statusCode}');
      }
    } on SocketException {
      setState(() {
        _isLoading = false;
        _error = 'Cannot connect to server. Check network or backend.';
      });
      _showErrorSnackbar(_error!);
    } on TimeoutException {
      setState(() {
        _isLoading = false;
        _error = 'Connection timed out. Try again later.';
      });
      _showErrorSnackbar(_error!);
    } on FormatException {
      setState(() {
        _isLoading = false;
        _error = 'Invalid response format from server.';
      });
      _showErrorSnackbar(_error!);
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Unexpected error: $e';
      });
      _showErrorSnackbar(_error!);
    }
  }

  Future<void> _addRoom(String name, String? description, String status) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/rooms'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'room_name': name,
              'room_description': description?.isNotEmpty ?? false
                  ? description
                  : null,
              'status': status,
              'created_by': null,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 201) {
        _fetchRooms();
        _showSuccessSnackbar("Room '$name' added successfully.");
      } else {
        throw HttpException('Failed to add room: ${response.statusCode}');
      }
    } on SocketException {
      _showErrorSnackbar('Cannot connect to server.');
    } on TimeoutException {
      _showErrorSnackbar('Request timed out.');
    } catch (e) {
      _showErrorSnackbar(e.toString());
    }
  }

  Future<void> _updateRoom(
    int roomId,
    String name,
    String? description,
    String status,
  ) async {
    try {
      final response = await http
          .put(
            Uri.parse('$_baseUrl/rooms/$roomId'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'room_name': name,
              'room_description': description?.isNotEmpty ?? false
                  ? description
                  : null,
              'status': status,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        _fetchRooms();
        _showSuccessSnackbar("Room '$name' updated successfully.");
      } else {
        throw HttpException('Failed to update room: ${response.statusCode}');
      }
    } on SocketException {
      _showErrorSnackbar('Cannot connect to server.');
    } on TimeoutException {
      _showErrorSnackbar('Request timed out.');
    } catch (e) {
      _showErrorSnackbar(e.toString());
    }
  }

  Future<void> _deleteRoom(int roomId, String roomName) async {
    try {
      final response = await http
          .delete(Uri.parse('$_baseUrl/rooms/$roomId'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        _fetchRooms();
        _showSuccessSnackbar("Room '$roomName' deleted successfully.");
      } else {
        throw HttpException('Failed to delete room: ${response.statusCode}');
      }
    } on SocketException {
      _showErrorSnackbar('Cannot connect to server.');
    } on TimeoutException {
      _showErrorSnackbar('Request timed out.');
    } catch (e) {
      _showErrorSnackbar(e.toString());
    }
  }

  // --- Snackbar Helpers ---
  void _showErrorSnackbar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccessSnackbar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green[600]),
    );
  }

  // --- Status Color Helper ---
  Color _getStatusColor(String status) {
    return status.toLowerCase() == 'available'
        ? Colors.green[700]!
        : Colors.red[700]!;
  }

  // --- UI ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildSearchAndAddRow(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchRooms,
              child: _buildRoomList(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFF8FBCBB),
      elevation: 0,
      title: const Text(
        "Room Management",
        style: TextStyle(
          color: Color(0xFF4A6A6A),
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSearchAndAddRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search room",
                hintStyle: TextStyle(color: Colors.grey[600]),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: BorderSide(color: Colors.grey.shade400),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: BorderSide(color: Colors.grey.shade400),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 0,
                ),
              ),
              onChanged: (value) {},
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.add, size: 36),
            color: const Color(0xFF4A6A6A),
            onPressed: () => _showAddEditRoomDialog(),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomList() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            "Error: $_error",
            style: const TextStyle(color: Colors.red),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (_rooms.isEmpty) {
      return const Center(child: Text("No rooms found."));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _rooms.length,
      itemBuilder: (context, index) {
        final room = _rooms[index];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            title: Text(
              room.roomName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  room.roomDescription ?? "No description provided",
                  style: TextStyle(color: Colors.grey[700]),
                ),
                const SizedBox(height: 4),
                Text(
                  "Status: ${room.status}",
                  style: TextStyle(
                    color: _getStatusColor(room.status),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.edit, color: Colors.blueGrey[600]),
                  onPressed: () => _showAddEditRoomDialog(room: room),
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red[400]),
                  onPressed: () => _showDeleteConfirmDialog(room),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: (index) => setState(() => _selectedIndex = index),
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xFF587A7A),
      unselectedItemColor: Colors.grey[600],
      backgroundColor: const Color(0xFF8FBCBB),
      selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.door_sliding), label: 'Rooms'),
        BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Account'),
      ],
    );
  }

  void _showAddEditRoomDialog({Room? room}) {
    final bool isEditing = room != null;
    final formKey = GlobalKey<FormState>();

    final nameController = TextEditingController(
      text: isEditing ? room.roomName : '',
    );
    final descController = TextEditingController(
      text: isEditing ? room.roomDescription : '',
    );
    String selectedStatus = isEditing ? room.status : 'Available';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEditing ? "Edit Room" : "Add Room"),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: "Room Name",
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.meeting_room),
                        ),
                        validator: (value) => value == null || value.isEmpty
                            ? 'Please enter a room name'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: selectedStatus,
                        decoration: const InputDecoration(
                          labelText: "Status",
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.toggle_on),
                        ),
                        items: ['Available', 'Disable']
                            .map(
                              (s) => DropdownMenuItem(value: s, child: Text(s)),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setDialogState(() => selectedStatus = val!),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: descController,
                        decoration: const InputDecoration(
                          labelText: "Room Description (Optional)",
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.description),
                        ),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.pop(context);
                      if (isEditing) {
                        _updateRoom(
                          room.roomId,
                          nameController.text,
                          descController.text,
                          selectedStatus,
                        );
                      } else {
                        _addRoom(
                          nameController.text,
                          descController.text,
                          selectedStatus,
                        );
                      }
                    }
                  },
                  child: Text(isEditing ? "Save" : "Add"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDeleteConfirmDialog(Room room) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Confirm Delete"),
          content: Text(
            "Are you sure you want to delete '${room.roomName}'? This cannot be undone.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                Navigator.pop(context);
                _deleteRoom(room.roomId, room.roomName);
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }
}
