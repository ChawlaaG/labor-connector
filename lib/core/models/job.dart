import 'package:flutter/material.dart';

class Job {
  final String id;
  final String companyName;
  final String role;
  final double wage;
  final String location;
  final String hours;
  final IconData icon;
  final String description;

  Job({
    required this.id,
    required this.companyName,
    required this.role,
    required this.wage,
    required this.location,
    required this.hours,
    required this.icon,
    required this.description,
  });
}
