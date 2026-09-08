import '../../domain/entities/classroom_info.dart';

abstract class CampusLocalDataSource {
  ClassroomInfo getClassroomInfo(String rawRoom);
  Map<String, ClassroomInfo> getAllClassrooms();
}

class CampusLocalDataSourceImpl implements CampusLocalDataSource {
  static const Map<String, ClassroomInfo> classrooms = {
    "3-411": ClassroomInfo(
      code: "Aula 3-411 (Lab)",
      building: "Edificio 3 (FISC / Aulas)",
      floor: "Piso 4",
      type: "Laboratorio Especializado de Informática",
      description: "Equipado con estaciones de trabajo Linux/Windows, proyector y red cableada UTP.",
      landmarks: [
        "Frente a las escaleras del ala oeste",
        "Al lado del laboratorio de redes 3-412",
        "Baños ubicados a 20 metros a la derecha del pasillo",
      ],
      directions: "Sube por las escaleras o elevador del Edificio 3 hasta el piso 4. Gira hacia el ala izquierda del pasillo principal.",
    ),
    "3-301": ClassroomInfo(
      code: "Aula 3-301",
      building: "Edificio 3 (FISC / Aulas)",
      floor: "Piso 3",
      type: "Aula Teórica Magistral",
      description: "Aula con capacidad para 45 estudiantes, aire acondicionado central y pizarra acrílica doble.",
      landmarks: [
        "Cerca de la coordinación de TIGE",
        "Frente a la fuente de agua del 3er piso",
      ],
      directions: "Sube al tercer piso del Edificio 3. Es la primera aula saliendo de las escaleras centrales.",
    ),
    "3-205": ClassroomInfo(
      code: "Aula 3-205",
      building: "Edificio 3 (FISC / Aulas)",
      floor: "Piso 2",
      type: "Aula Multimedia",
      description: "Aula equipada con proyector interactivo para exposiciones y clases teóricas.",
      landmarks: [
        "Frente a las oficinas de decanato de FISC",
        "Junto a la sala de profesores",
      ],
      directions: "Segundo piso del Edificio 3, pasillo este hacia el decanato.",
    ),
  };

  @override
  Map<String, ClassroomInfo> getAllClassrooms() => classrooms;

  @override
  ClassroomInfo getClassroomInfo(String rawRoom) {
    for (final entry in classrooms.entries) {
      if (rawRoom.contains(entry.key)) {
        return entry.value;
      }
    }
    return ClassroomInfo(
      code: rawRoom,
      building: "Campus Víctor Levi Sasso",
      floor: rawRoom.contains("4") ? "Piso 4" : rawRoom.contains("3") ? "Piso 3" : "Piso 2",
      type: rawRoom.toLowerCase().contains("lab") ? "Laboratorio" : "Aula de Clases",
      description: "Instalaciones académicas de la Facultad de Ingeniería de Sistemas Computacionales.",
      landmarks: const ["Edificio 3 de Aulas", "Campus Central"],
      directions: "Accede por la entrada principal del Edificio 3 y toma las escaleras al piso correspondiente.",
    );
  }
}
