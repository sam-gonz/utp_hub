import '../../domain/entities/academic_entities.dart';

class AssignmentModel extends AssignmentTask {
  const AssignmentModel({
    required super.id,
    required super.title,
    required super.course,
    required super.deadline,
    required super.remainingTime,
    required super.isSubmitted,
    required super.platform,
    super.score,
    super.url,
    super.dueDate,
  });

  factory AssignmentModel.fromJson(Map<String, dynamic> json) {
    return AssignmentModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      course: json['course'] ?? '',
      deadline: json['deadline'] ?? '',
      remainingTime: json['remainingTime'] ?? '',
      isSubmitted: json['isSubmitted'] == true,
      platform: json['platform'] ?? 'Moodle',
      score: json['score'],
      url: json['url'],
      dueDate: json['dueDate'] != null ? DateTime.tryParse(json['dueDate']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'course': course,
      'deadline': deadline,
      'remainingTime': remainingTime,
      'isSubmitted': isSubmitted,
      'platform': platform,
      'score': score,
      'url': url,
      'dueDate': dueDate?.toIso8601String(),
    };
  }

  factory AssignmentModel.fromEntity(AssignmentTask task) {
    return AssignmentModel(
      id: task.id,
      title: task.title,
      course: task.course,
      deadline: task.deadline,
      remainingTime: task.remainingTime,
      isSubmitted: task.isSubmitted,
      platform: task.platform,
      score: task.score,
      url: task.url,
      dueDate: task.dueDate,
    );
  }
}

class AnnouncementModel extends CampusAnnouncement {
  const AnnouncementModel({
    required super.id,
    required super.author,
    required super.course,
    required super.date,
    required super.snippet,
    super.attachments = const [],
    super.url,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['id']?.toString() ?? '',
      author: json['author'] ?? '',
      course: json['course'] ?? '',
      date: json['date'] ?? '',
      snippet: json['snippet'] ?? '',
      attachments: (json['attachments'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      url: json['url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'author': author,
      'course': course,
      'date': date,
      'snippet': snippet,
      'attachments': attachments,
      'url': url,
    };
  }

  factory AnnouncementModel.fromEntity(CampusAnnouncement a) {
    return AnnouncementModel(
      id: a.id,
      author: a.author,
      course: a.course,
      date: a.date,
      snippet: a.snippet,
      attachments: a.attachments,
      url: a.url,
    );
  }
}
