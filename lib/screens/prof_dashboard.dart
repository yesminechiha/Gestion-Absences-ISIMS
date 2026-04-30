import 'package:flutter/material.dart';
import '../models/absence.dart';
import '../services/storage_service.dart';
import 'package:intl/intl.dart';
import 'add_absence_page.dart';
import 'login_page.dart';

class ProfDashboard extends StatefulWidget {
  final String profName;
  final String profId;

  const ProfDashboard({super.key, required this.profName, required this.profId});

  @override
  State<ProfDashboard> createState() => _ProfDashboardState();
}

class _ProfDashboardState extends State<ProfDashboard> {
  List<Absence> _absences = [];
  Map<String, Map<String, Map<String, int>>> _studentAbsenceCounts = {};

  @override
  void initState() {
    super.initState();
    _loadAbsences();
  }

  Future<void> _loadAbsences() async {
    final data = await StorageService.getAbsences();
    
    Map<String, Map<String, Map<String, int>>> counts = {};
    for (var a in data) {
      if (!a.estJustifiee) {
        counts.putIfAbsent(a.studentId, () => {});
        counts[a.studentId]!.putIfAbsent(a.matiere, () => {"TD": 0, "TP": 0});
        
        if (a.typeSeance == 'TD') {
          counts[a.studentId]![a.matiere]!['TD'] = (counts[a.studentId]![a.matiere]!['TD'] ?? 0) + 1;
        } else if (a.typeSeance == 'TP') {
          counts[a.studentId]![a.matiere]!['TP'] = (counts[a.studentId]![a.matiere]!['TP'] ?? 0) + 1;
        }
      }
    }

    setState(() {
      _absences = data.reversed.toList();
      _studentAbsenceCounts = counts;
    });
  }

  void _logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  void _deleteAbsence(String id) async {
    await StorageService.deleteAbsence(id);
    _loadAbsences();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Absence supprimée')));
    }
  }

  void _toggleJustify(Absence absence) async {
    final updated = Absence(
      id: absence.id,
      studentId: absence.studentId,
      studentName: absence.studentName,
      matiere: absence.matiere,
      typeSeance: absence.typeSeance,
      date: absence.date,
      estJustifiee: !absence.estJustifiee, // Toggle status
    );
    await StorageService.updateAbsence(updated);
    _loadAbsences();
  }

  void _showOptions(Absence absence) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(absence.estJustifiee ? Icons.close : Icons.check, color: absence.estJustifiee ? Colors.orange : Colors.green),
                title: Text(absence.estJustifiee ? 'Marquer comme non justifiée' : 'Marquer comme justifiée'),
                onTap: () {
                  Navigator.pop(context);
                  _toggleJustify(absence);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Supprimer cette absence', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _deleteAbsence(absence.id);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Prof: ${widget.profName}'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      body: _absences.isEmpty
          ? const Center(child: Text("Aucune absence enregistrée."))
          : ListView.builder(
              itemCount: _absences.length,
              itemBuilder: (context, index) {
                final absence = _absences[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      child: const Icon(Icons.person, color: Colors.blueAccent),
                    ),
                    title: Row(
                      children: [
                        Expanded(child: Text('${absence.studentName} - ${absence.studentId}', style: const TextStyle(fontWeight: FontWeight.bold))),
                        if ((_studentAbsenceCounts[absence.studentId]?[absence.matiere]?['TD'] ?? 0) >= 4 ||
                            (_studentAbsenceCounts[absence.studentId]?[absence.matiere]?['TP'] ?? 0) >= 4)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)),
                            child: const Text('Éliminé', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${absence.matiere} (${absence.typeSeance})'),
                        Text(DateFormat('dd/MM/yyyy').format(absence.date), style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: absence.estJustifiee ? Colors.green.shade100 : Colors.red.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            absence.estJustifiee ? "Justifiée" : "Non Justifiée",
                            style: TextStyle(
                              color: absence.estJustifiee ? Colors.green.shade800 : Colors.red.shade800,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.more_vert),
                          onPressed: () => _showOptions(absence),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddAbsencePage()),
          );
          _loadAbsences();
        },
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
