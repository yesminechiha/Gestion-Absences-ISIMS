class Absence {
  final String id;
  final String studentId;
  final String studentName;
  final String matiere;
  final String typeSeance;
  final bool estJustifiee;
  final DateTime date;

  Absence({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.matiere,
    required this.typeSeance,
    required this.estJustifiee,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'matiere': matiere,
      'typeSeance': typeSeance,
      'estJustifiee': estJustifiee,
      'date': date.toIso8601String(),
    };
  }

  factory Absence.fromJson(Map<String, dynamic> json) {
    return Absence(
      id: json['id'],
      studentId: json['studentId'],
      studentName: json['studentName'],
      matiere: json['matiere'],
      typeSeance: json['typeSeance'],
      estJustifiee: json['estJustifiee'],
      date: DateTime.parse(json['date']),
    );
  }
}
