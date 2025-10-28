// Use ListView for generate List of student request
// Each ListView contain request detail and Aprrove and Reject button
// If lecturer Reject request system will alert dialog that lecturer have to input reason why they reject request
// If lecturer Approve update request status
// Request detail must contain Room name, time slot, status and student name

import 'package:flutter/material.dart';

class CheckRequest extends StatefulWidget {
  const CheckRequest({super.key});

  @override
  State<CheckRequest> createState() => _CheckRequestState();
}

class _CheckRequestState extends State<CheckRequest> {
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }  
}
