import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/skill.dart';
import 'package:myportofolio_mobile/screens/skill_list_screen.dart';
import 'package:myportofolio_mobile/services/local_store.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class SkillFormPage extends StatefulWidget {
  const SkillFormPage({super.key});

  @override
  State<SkillFormPage> createState() => _SkillFormPageState();
}

class _SkillFormPageState extends State<SkillFormPage> {
  final _formKey = GlobalKey<FormState>();

  String _name = "";
  double _proficiency = 50; // default proficiency di model Django
  String _category = "language";

  static const int _maxNameLength = 255;

  // Sama persis dengan Skills.SKILL_CHOICE di Django (value -> label)
  final Map<String, String> _categories = Skill.categories;

  InputDecoration _decoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(5.0)),
    );
  }

  void _showSummaryDialog() {
    // Simpan ke penyimpanan lokal supaya muncul di halaman Lihat Skills
    context.read<LocalStore>().addSkill(
      Skill(
        name: _name.trim(),
        category: _category,
        proficiency: _proficiency.round(),
      ),
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Skill berhasil disimpan'),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Nama Skill: ${_name.trim()}'),
              Text('Kategori: ${_categories[_category]}'),
              Text('Proficiency: ${_proficiency.round()}%'),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SkillListScreen(),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tambah Skill',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: Theme.of(context).colorScheme.primary,
          iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // === Nama Skill ===
              TextFormField(
                decoration: _decoration(
                  "Nama Skill",
                  hint: "Contoh: Flutter, Python, Public Speaking",
                ),
                onChanged: (String value){
                  setState(() {
                    _name = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Nama skill tidak boleh kosong!";
                  }
                  if (value.trim().length > _maxNameLength) {
                    return "Nama skill maksimal $_maxNameLength karakter!";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // === Kategori ===
              DropdownButtonFormField<String>(
                decoration: _decoration("Kategori"),
                initialValue: _category,
                items: _categories.entries.map(
                  (e) => DropdownMenuItem(
                    value: e.key,
                    child: Text(e.value),
                  ),
                ).toList(),
                onChanged: (value) => setState(() {
                  _category = value!;
                }),
              ),
              const SizedBox(height: 16),

              // === Proficiency (IntegerField, 0-100) ===
              Text(
                'Proficiency: ${_proficiency.round()}%',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Slider(
                value: _proficiency,
                min: 0,
                max: 100,
                divisions: 100,
                label: '${_proficiency.round()}%',
                onChanged: (value) => setState(() {
                  _proficiency = value;
                }),
              ),
              const SizedBox(height: 16),

              // === Tombol Simpan ===
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _showSummaryDialog();
                  }
                },
                child: const Text("Save"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
