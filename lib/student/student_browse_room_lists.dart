// Student main page
// Use ListView for create room list each room contain room name, status and Book button
// If room status is Disable Book button will disable
// Search bar student can search room by room name
// Filter student can use filter to shown just only Diable or Available room
// After click Book button bring student to booking_page

import 'package:flutter/material.dart';
import 'booking_page.dart';


class StudentBrowseRoomLists extends StatefulWidget {
 const StudentBrowseRoomLists({super.key});


 @override
 State<StudentBrowseRoomLists> createState() => _StudentBrowseRoomListsState();
}


class _StudentBrowseRoomListsState extends State<StudentBrowseRoomLists> {
 String searchQuery = '';
 String? statusFilter;


 // Room Lists
 final List roomLists = [
   {'name': 'Room 101', 'status': 'Disabled'},
   {'name': 'Room 102', 'status': 'Disabled'},
   {'name': 'Room 103', 'status': 'Available'},
   {'name': 'Room 104', 'status': 'Available'},
 ];


 @override
 Widget build(BuildContext context) {
   final filteredRooms = roomLists.where((room) {
     final matchesSearch =
         room['name']!.toLowerCase().contains(searchQuery.toLowerCase());
     final matchesStatus =
         statusFilter == null ? true : room['status'] == statusFilter;
     return matchesSearch && matchesStatus;
   }).toList();


   return Scaffold(
     backgroundColor: const Color(0xFFF5F5F5),
     appBar: AppBar(
       title: const Text(
         'Browse Room Lists',
         style: TextStyle(
           color: Colors.white,
           fontWeight: FontWeight.bold,
         ),
       ),
       backgroundColor: const Color(0xFF95C6C9),
     ),
     body: Padding(
       padding: const EdgeInsets.all(10),
       child: Column(
         children: [
           // Search Bar + Filter
           Row(
             children: [
               Expanded(
                 child: TextField(
                   decoration: InputDecoration(
                     hintText: 'Search room',
                     prefixIcon: const Icon(Icons.search),
                     filled: true,
                     fillColor: Colors.white,
                     border: OutlineInputBorder(
                       borderRadius: BorderRadius.circular(12),
                       borderSide: BorderSide.none,
                     ),
                     contentPadding:
                         const EdgeInsets.symmetric(horizontal: 12),
                   ),
                   onChanged: (value) {
                     setState(() => searchQuery = value);
                   },
                 ),
               ),
               const SizedBox(width: 8),
               PopupMenuButton<String>(
                 color: Colors.white,
                 icon: const Icon(Icons.filter_alt, color: Colors.grey),
                 onSelected: (value) {
                   setState(() {
                     statusFilter = value == 'Show All' ? null : value;
                   });
                 },
                 itemBuilder: (context) => [
                   const PopupMenuItem(
                     value: 'Available',
                     child: Text('Available',
                         style: TextStyle(color: Colors.green)),
                   ),
                   const PopupMenuItem(
                     value: 'Disabled',
                     child: Text('Disabled',
                         style: TextStyle(color: Colors.red)),
                   ),
                   const PopupMenuItem(
                     value: 'Show All',
                     child: Text('Show All',
                         style: TextStyle(color: Colors.black)),
                   ),
                 ],
               ),
             ],
           ),
           const SizedBox(height: 10),


           // Room List
           Expanded(
             child: filteredRooms.isEmpty
                 ? const Center(
                     child: Text(
                       'No rooms found.',
                       style: TextStyle(fontSize: 16, color: Colors.grey),
                     ),
                   )
                 : ListView.builder(
                     itemCount: filteredRooms.length,
                     itemBuilder: (context, index) {
                       final room = filteredRooms[index];
                       final isAvailable = room['status'] == 'Available';


                       return Card(
                         margin: const EdgeInsets.symmetric(vertical: 6),
                         elevation: 3,
                         color: Colors.white,
                         shape: RoundedRectangleBorder(
                           borderRadius: BorderRadius.circular(12),
                         ),
                         child: ListTile(
                           title: Text(
                             room['name']!,
                             style: const TextStyle(
                                 fontWeight: FontWeight.bold, fontSize: 16),
                           ),
                           subtitle: Text(
                             'Status: ${room['status']}',
                             style: TextStyle(
                               color: isAvailable
                                   ? Colors.green
                                   : Colors.redAccent,
                             ),
                           ),
                           trailing: ElevatedButton(
                             style: ElevatedButton.styleFrom(
                               backgroundColor: isAvailable
                                   ? const Color(0xFF5E8B8E)
                                   : Colors.grey,
                             ),
                             onPressed: isAvailable
                                 ? () {
                                     Navigator.push(
                                       context,
                                       MaterialPageRoute(
                                         builder: (_) => BookingPage(
                                          
                                         ),
                                       ),
                                     );
                                   }
                                 : null,
                             child: const Text(
                               'Book',
                               style: TextStyle(color: Colors.white),
                             ),
                           ),
                         ),
                       );
                     },
                   ),
           ),
         ],
       ),
     ),
   );
 }
}


