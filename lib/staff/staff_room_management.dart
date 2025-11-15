import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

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
  // ✅ 1. Added userId to accept it from the navigation page
  final int userId;

  const StaffRoomManagement({super.key, required this.userId});

  @override
  State<StaffRoomManagement> createState() => _StaffRoomManagementState();
}

class _StaffRoomManagementState extends State<StaffRoomManagement> {
  late String _baseUrl; // will be set dynamically

  List<Room> _allRooms = []; // Renamed for clarity
  String _searchQuery = ''; // State for search query
  bool _isLoading = true;
  String? _error;

  Timer? _autoRefreshTimer; // 👈 ใช้สำหรับ auto refresh

  @override
  void initState() {
    super.initState();
    _setBaseUrl();
    _fetchRooms();

    // 👇 เริ่ม auto refresh: ให้โหลดห้องใหม่ทุก 15 วินาที
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      // ถ้ากำลังโหลดอยู่แล้ว ไม่ต้องยิงซ้ำ
      if (!mounted || _isLoading) return;
      _fetchRooms(); // จะไม่โชว์ full loading เพราะเราคุมใน _fetchRooms อีกทีได้ถ้าต้องการ
    });
  }

  @override
  void dispose() {
    // 👇 ยกเลิก timer กัน memory leak
    _autoRefreshTimer?.cancel();
    super.dispose();
  }

  // --- Detect Correct Base URL ---
  void _setBaseUrl() {
    // --- USE YOUR COMPUTER'S WI-FI IP HERE ---
    String? hostIp = dotenv.env['HOST_IP']; // <-- Your IP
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
          _allRooms = data.map((json) => Room.fromJson(json)).toList();
          _isLoading = false;
        });
      } else {
        throw HttpException('Server returned status ${response.statusCode}');
      }
    } on SocketException {
      setState(() {
        _isLoading = false;
        _error =
            'Network error. Please check your connection and the IP address.';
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
              // ✅ 2. Send the staff's userId (received from the widget)
              'created_by': widget.userId,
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
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  void _showSuccessSnackbar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  // --- Status Color Helper ---
  Color _getStatusColor(String status) {
    return status.toLowerCase() == 'available'
        ? Colors.green
        : Colors.redAccent;
  }

  // --- UI ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: _buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          children: [
            _buildSearchAndAddRow(),
            const SizedBox(height: 10),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetchRooms,
                child: _buildRoomList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFF95C6C9),
      elevation: 0,
      title: const Text(
        'Room Management',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      iconTheme: const IconThemeData(color: Colors.white),
    );
  }

  Widget _buildSearchAndAddRow() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            decoration: InputDecoration(
              hintText: "Search room",
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            onChanged: (value) {
              setState(() => _searchQuery = value);
            },
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF587A7A),
            minimumSize: const Size(48, 48), // Make it squarish
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () => _showAddEditRoomDialog(),
          child: const Icon(Icons.add, color: Colors.white, size: 28),
        ),
      ],
    );
  }

  Widget _buildRoomList() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _error!,
                style: const TextStyle(color: Colors.red, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchRooms,
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    // --- Apply search filter ---
    final filteredRooms = _allRooms.where((room) {
      return room.roomName.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    if (filteredRooms.isEmpty) {
      return const Center(
        child: Text(
          'No rooms found.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      itemCount: filteredRooms.length,
      itemBuilder: (context, index) {
        final room = filteredRooms[index];
        final hasDescription =
            room.roomDescription != null && room.roomDescription!.isNotEmpty;

        return Card(
          elevation: 3,
          margin: const EdgeInsets.symmetric(vertical: 6),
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
                  "Status: ${room.status}",
                  style: TextStyle(
                    color: _getStatusColor(room.status),
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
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

  // --- DIALOGS ---

  // Helper for dialog text fields
  InputDecoration _dialogTextFieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: const Color(0xFFF5F5F5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: Text(isEditing ? "Edit Room" : "Add Room"),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: _dialogTextFieldDecoration("Room Name"),
                        validator: (value) => value == null || value.isEmpty
                            ? 'Please enter a room name'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: selectedStatus,
                        decoration: _dialogTextFieldDecoration("Status"),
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
                        decoration: _dialogTextFieldDecoration(
                          "Room Description (Optional)",
                        ),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: Colors.grey),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF587A7A),
                    foregroundColor: Colors.white,
                  ),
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: const Text("Confirm Delete"),
          content: Text(
            "Are you sure you want to delete '${room.roomName}'? This cannot be undone.",
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.grey),
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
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
