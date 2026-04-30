import 'package:flutter/material.dart';
import '../models/absence.dart';
import '../services/storage_service.dart';
import 'package:intl/intl.dart';

class AddAbsencePage extends StatefulWidget {
  const AddAbsencePage({super.key});

  @override
  State<AddAbsencePage> createState() => _AddAbsencePageState();
}

class _AddAbsencePageState extends State<AddAbsencePage> {
  final _studentNameController = TextEditingController();
  final _studentIdController = TextEditingController();
  
  final List<String> _matieres = [
    'developpement web',
    'developpement mobile',
    'infographie',
    'anglais',
    'game design and level construction',
    'traitememnt d\'image',
    'intelligence artificiel'
  ];
  late String _selectedMatiere;
  
  String _selectedType = 'Cours';
  bool _estJustifiee = false;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _selectedMatiere = _matieres[0];
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _saveAbsence() async {
    if (_studentNameController.text.isEmpty || _studentIdController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir le nom et l\'ID')),
      );
      return;
    }

    final newAbsence = Absence(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      studentId: _studentIdController.text,
      studentName: _studentNameController.text,
      matiere: _selectedMatiere,
      typeSeance: _selectedType,
      estJustifiee: _estJustifiee,
      date: _selectedDate,
    );

    await StorageService.addAbsence(newAbsence);
    
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter une Absence')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _studentNameController,
                decoration: const InputDecoration(labelText: 'Nom de l\'étudiant', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _studentIdController,
                decoration: const InputDecoration(labelText: 'ID Étudiant (ex: 22551)', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _selectedMatiere,
                decoration: const InputDecoration(labelText: 'Matière', border: OutlineInputBorder()),
                items: _matieres.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedMatiere = val!;
                  });
                },
              ),
              const SizedBox(height: 20),
              
              // Sélection de Date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Date: ${DateFormat('dd/MM/yyyy').format(_selectedDate)}', style: const TextStyle(fontSize: 16)),
                  TextButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today),
                    label: const Text('Choisir la date'),
                  )
                ],
              ),
              const Divider(),

              const Text('Type de séance :', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Row(
                children: [
                  Radio<String>(value: 'Cours', groupValue: _selectedType, onChanged: (v) => setState(() => _selectedType = v!)),
                  const Text('Cours'),
                  Radio<String>(value: 'TD', groupValue: _selectedType, onChanged: (v) => setState(() => _selectedType = v!)),
                  const Text('TD'),
                  Radio<String>(value: 'TP', groupValue: _selectedType, onChanged: (v) => setState(() => _selectedType = v!)),
                  const Text('TP'),
                ],
              ),
              const SizedBox(height: 20),
              SwitchListTile(
                title: const Text('Absence justifiée ?', style: TextStyle(fontWeight: FontWeight.bold)),
                value: _estJustifiee,
                activeColor: Theme.of(context).colorScheme.primary,
                onChanged: (val) => setState(() => _estJustifiee = val),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _saveAbsence,
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                child: const Text('Enregistrer l\'absence', style: TextStyle(fontSize: 16)),
              )
            ],
          ),
        ),
      ),
    );
  }
}
