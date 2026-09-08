class ClassroomInfo {
  final String code;
  final String building;
  final String floor;
  final String type;
  final String description;
  final List<String> landmarks;
  final String directions;

  const ClassroomInfo({
    required this.code,
    required this.building,
    required this.floor,
    required this.type,
    required this.description,
    required this.landmarks,
    required this.directions,
  });
}
