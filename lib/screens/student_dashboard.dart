import 'package:flutter/material.dart';
import '../models/absence.dart';
import '../services/storage_service.dart';
import 'package:intl/intl.dart';
import 'login_page.dart';

class StudentDashboard extends StatefulWidget {
  final String studentName;
  final String studentId;

  const StudentDashboard({super.key, required this.studentName, required this.studentId});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  List<Absence> _myAbsences = [];
  Map<String, Map<String, int>> _unjustifiedCounts = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final allAbsences = await StorageService.getAbsencesForStudent(widget.studentId);
    
    // Structure: { "Matière": { "TD": count, "TP": count } }
    Map<String, Map<String, int>> counts = {};
    
    for (var a in allAbsences) {
      if (!a.estJustifiee) {
        counts.putIfAbsent(a.matiere, () => {"TD": 0, "TP": 0});
        
        if (a.typeSeance == 'TD') {
          counts[a.matiere]!['TD'] = (counts[a.matiere]!['TD'] ?? 0) + 1;
        } else if (a.typeSeance == 'TP') {
          counts[a.matiere]!['TP'] = (counts[a.matiere]!['TP'] ?? 0) + 1;
        }
        // Cours n'est pas comptabilisé pour l'élimination
      }
    }

    setState(() {
      _myAbsences = allAbsences.reversed.toList();
      _unjustifiedCounts = counts;
    });
  }

  void _logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Étudiant: ${widget.studentName}'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      body: Column(
        children: [
          // Section Statut d'Élimination
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Card(
              color: Theme.of(context).colorScheme.surface,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Statut d\'élimination par matière :', 
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0D47A1))
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      '(Éliminé si >= 4 TD ou >= 4 TP non justifiés)', 
                      style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic)
                    ),
                    const Divider(),
                    ..._unjustifiedCounts.entries.map((entry) {
                      int tdCount = entry.value['TD'] ?? 0;
                      int tpCount = entry.value['TP'] ?? 0;
                      
                      bool isEliminated = tdCount >= 4 || tpCount >= 4;
                      
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w600))),
                            Text('TD: $tdCount, TP: $tpCount  ', style: const TextStyle(fontSize: 12)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: isEliminated ? Colors.red : Colors.green,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                isEliminated ? 'Éliminé' : 'En règle',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    if (_unjustifiedCounts.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 8.0),
                        child: Text("Aucune absence non justifiée en TD/TP.", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text('Historique de vos Absences', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0D47A1))),
          ),
          // Section Historique
          Expanded(
            child: _myAbsences.isEmpty
                ? const Center(child: Text("Vous n'avez aucune absence enregistrée."))
                : ListView.builder(
                    itemCount: _myAbsences.length,
                    itemBuilder: (context, index) {
                      final absence = _myAbsences[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFE3F2FD),
                            child: Icon(Icons.menu_book, color: Color(0xFF1565C0)),
                          ),
                          title: Text(absence.matiere, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${absence.typeSeance} - ${DateFormat('dd/MM/yyyy').format(absence.date)}'),
                          trailing: Text(
                            absence.estJustifiee ? "Justifiée" : "Non Justifiée",
                            style: TextStyle(
                              color: absence.estJustifiee ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
