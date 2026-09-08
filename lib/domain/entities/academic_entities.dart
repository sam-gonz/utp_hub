import 'package:flutter/material.dart';

class StudentProfile {
  final String name;
  final String cedula;
  final String career;
  final String faculty;
  final String semester;
  final double currentIndex;
  final int totalCredits;
  final double pendingBalance;

  const StudentProfile({
    required this.name,
    required this.cedula,
    required this.career,
    required this.faculty,
    required this.semester,
    required this.currentIndex,
    required this.totalCredits,
    required this.pendingBalance,
  });
}

class ClassSession {
  final String day;
  final String time;
  final String subject;
  final String code;
  final String room;
  final bool isLab;
  final Color accentColor;

  const ClassSession({
    required this.day,
    required this.time,
    required this.subject,
    required this.code,
    required this.room,
    this.isLab = false,
    this.accentColor = const Color(0xFF3B4252),
  });
}

class AssignmentTask {
  final String id;
  final String title;
  final String course;
  final String deadline;
  final String remainingTime;
  final bool isSubmitted;
  final String platform;
  final String? score;
  final String? url;
  final DateTime? dueDate;

  const AssignmentTask({
    required this.id,
    required this.title,
    required this.course,
    required this.deadline,
    required this.remainingTime,
    required this.isSubmitted,
    required this.platform,
    this.score,
    this.url,
    this.dueDate,
  });
}

class CampusAnnouncement {
  final String id;
  final String author;
  final String course;
  final String date;
  final String snippet;
  final List<String> attachments;
  final String? url;

  const CampusAnnouncement({
    required this.id,
    required this.author,
    required this.course,
    required this.date,
    required this.snippet,
    this.attachments = const [],
    this.url,
  });
}

class GpaPoint {
  final String semester;
  final double index;
  final int credits;
  final int points;

  const GpaPoint({
    required this.semester,
    required this.index,
    required this.credits,
    required this.points,
  });
}
