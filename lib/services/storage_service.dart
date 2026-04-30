import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/absence.dart';

class StorageService {
  static const String _absencesKey = 'absences_data';

  // Enregistrer une nouvelle absence
  static Future<void> addAbsence(Absence absence) async {
    final prefs = await SharedPreferences.getInstance();
    List<Absence> absences = await getAbsences();
    absences.add(absence);

    List<String> jsonList = absences.map((a) => jsonEncode(a.toJson())).toList();
    await prefs.setStringList(_absencesKey, jsonList);
  }

  // Récupérer toutes les absences
  static Future<List<Absence>> getAbsences() async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? jsonList = prefs.getStringList(_absencesKey);
    
    if (jsonList == null) return [];

    return jsonList.map((jsonStr) => Absence.fromJson(jsonDecode(jsonStr))).toList();
  }

  // Récupérer les absences pour un étudiant spécifique
  static Future<List<Absence>> getAbsencesForStudent(String studentId) async {
    List<Absence> allAbsences = await getAbsences();
    return allAbsences.where((a) => a.studentId == studentId).toList();
  }

  // Supprimer une absence
  static Future<void> deleteAbsence(String id) async {
    final prefs = await SharedPreferences.getInstance();
    List<Absence> absences = await getAbsences();
    absences.removeWhere((a) => a.id == id);
    
    List<String> jsonList = absences.map((a) => jsonEncode(a.toJson())).toList();
    await prefs.setStringList(_absencesKey, jsonList);
  }

  // Mettre à jour une absence
  static Future<void> updateAbsence(Absence updatedAbsence) async {
    final prefs = await SharedPreferences.getInstance();
    List<Absence> absences = await getAbsences();
    int index = absences.indexWhere((a) => a.id == updatedAbsence.id);
    if (index != -1) {
      absences[index] = updatedAbsence;
      List<String> jsonList = absences.map((a) => jsonEncode(a.toJson())).toList();
      await prefs.setStringList(_absencesKey, jsonList);
    }
  }

  // Optionnel : effacer toutes les données
  static Future<void> clearData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_absencesKey);
  }
}
