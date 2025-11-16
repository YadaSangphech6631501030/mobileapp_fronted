import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
// ✅ 1. IMPORT SharedPreferences
import 'package:shared_preferences/shared_preferences.dart';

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
  final int userId;

  const StaffRoomManagement({super.key, required this.userId});

  @override
  State<StaffRoomManagement> createState() => _StaffRoomManagementState();
}

class _StaffRoomManagementState extends State<StaffRoomManagement> {
  late String _baseUrl;

  List<Room> _allRooms = [];
  String _searchQuery = '';
  bool _isLoading = true;
  String? _error;

  Timer? _autoRefreshTimer;

  @override
  void initState() {
    super.initState();
    _setBaseUrl();
    _fetchRooms();

    // Auto-refresh every 8 seconds (1s is too fast and causes flashing)
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 8), (timer) {
      if (!mounted || _isLoading) return;
      _fetchRooms(isBackgroundRefresh: true); // Background refresh
    });
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    super.dispose();
  }
// EIEI
  void _setBaseUrl() {
    String? hostIp = dotenv.env['HOST_IP'];
    _baseUrl = 'http://$hostIp:3000/api';
  }

  // ✅ 2. ADD HELPER FUNCTION to get auth headers
  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('token');

    if (token == null) {
      debugPrint("Auth Token not found for staff management!");
      return {};
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // --- API METHODS ---

  Future<void> _fetchRooms({bool isBackgroundRefresh = false}) async {
    // Only show full-page loading on initial load
    if (!isBackgroundRefresh) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      // This is a PUBLIC route, so no headers are needed.
      final response = await http
          .get(Uri.parse('$_baseUrl/rooms'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        if (!mounted) return;
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _allRooms = data.map((json) => Room.fromJson(json)).toList();
          _isLoading = false;
        });
      } else {
        throw HttpException('Server returned status ${response.statusCode}');
      }
    } on SocketException {
      if (isBackgroundRefresh) return; // Don't show error for background fail
      setState(() {
        _isLoading = false;
        _error =
            'Network error. Please check your connection and the IP address.';
      });
    } on TimeoutException {
      if (isBackgroundRefresh) return;
      setState(() {
        _isLoading = false;
        _error = 'Connection timed out. Try again later.';
      });
    } on FormatException {
      if (isBackgroundRefresh) return;
      setState(() {
        _isLoading = false;
        _error = 'Invalid response format from server.';
      });
    } catch (e) {
      if (isBackgroundRefresh) return;
      setState(() {
        _isLoading = false;
        _error = 'Unexpected error: $e';
      });
    }
  }

  Future<void> _addRoom(String name, String? description, String status) async {
    // ✅ 3. GET AUTH HEADERS
    final headers = await _getAuthHeaders();
    if (headers.isEmpty) {
      _showErrorSnackbar("Error 401: You are not logged in.");
      return;
    }

    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/rooms'),
            headers: headers, // ✅ 4. PASS HEADERS
            body: json.encode({
              'room_name': name,
              'room_description': description?.isNotEmpty ?? false
                  ? description
                  : null,
              'status': status,
              // ✅ 5. REMOVED 'created_by'
              // The backend gets this from the token now.
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 201) {
        _fetchRooms(isBackgroundRefresh: true);
        _showSuccessSnackbar("Room '$name' added successfully.");
      } else {
        final errorBody = json.decode(response.body);
        throw HttpException(
          'Failed to add room: ${errorBody['error'] ?? response.statusCode}',
        );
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
    // ✅ 6. GET AUTH HEADERS
    final headers = await _getAuthHeaders();
    if (headers.isEmpty) {
      _showErrorSnackbar("Error 401: You are not logged in.");
      return;
    }

    try {
      final response = await http
          .put(
            Uri.parse('$_baseUrl/rooms/$roomId'),
            headers: headers, // ✅ 7. PASS HEADERS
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
        _fetchRooms(isBackgroundRefresh: true);
        _showSuccessSnackbar("Room '$name' updated successfully.");
      } else {
        final errorBody = json.decode(response.body);
        throw HttpException(
          'Failed to update room: ${errorBody['error'] ?? response.statusCode}',
        );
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
    // ✅ 8. GET AUTH HEADERS
    final headers = await _getAuthHeaders();
    if (headers.isEmpty) {
      _showErrorSnackbar("Error 401: You are not logged in.");
      return;
    }

    try {
      final response = await http
          .delete(
            Uri.parse('$_baseUrl/rooms/$roomId'),
            headers: headers, // ✅ 9. PASS HEADERS
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        _fetchRooms(isBackgroundRefresh: true);
        _showSuccessSnackbar("Room '$roomName' deleted successfully.");
      } else {
        final errorBody = json.decode(response.body);
        throw HttpException(
          'Failed to delete room: ${errorBody['error'] ?? response.statusCode}',
        );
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
                onRefresh: () => _fetchRooms(), // Manual refresh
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
                onPressed: () => _fetchRooms(), // Pass no params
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
