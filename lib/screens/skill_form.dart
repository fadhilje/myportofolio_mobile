import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/skill.dart';
import 'package:myportofolio_mobile/screens/skill_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class SkillFormPage extends StatefulWidget {
  const SkillFormPage({super.key, this.skill});

  /// Kalau diisi, form berjalan dalam mode edit (PUT) untuk skill ini.
  final Skill? skill;

  @override
  State<SkillFormPage> createState() => _SkillFormPageState();
}

class _SkillFormPageState extends State<SkillFormPage> {
  final _formKey = GlobalKey<FormState>();

  String _name = "";
  double _proficiency = 50; // default proficiency di model Django
  String _category = "language";
  bool _isSubmitting = false;

  static const int _maxNameLength = 255;

  // Sama persis dengan Skills.SKILL_CHOICE di Django (value -> label)
  final Map<String, String> _categories = Skill.categories;

  bool get _isEdit => widget.skill != null;

  @override
  void initState() {
    super.initState();
    final skill = widget.skill;
    if (skill != null) {
      _name = skill.name;
      _proficiency = skill.proficiency.clamp(0, 100).toDouble();
      _category = _categories.containsKey(skill.category)
          ? skill.category
          : _category;
    }
  }

  InputDecoration _decoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(5.0)),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    final auth = context.read<AuthState>();
    final token = auth.token;
    if (token == null) return;

    final newSkill = Skill(
      name: _name.trim(),
      category: _category,
      proficiency: _proficiency.round(),
    );

    setState(() {
      _isSubmitting = true;
    });

    try {
      final api = context.read<ApiClient>();
      final editing = widget.skill;
      if (editing != null) {
        final updated = await api.updateSkill(
          editing.id!,
          newSkill,
          token: token,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Skill berhasil diperbarui.')),
        );
        Navigator.pop(context, updated);
        return;
      }

      final created = await api.createSkill(
        newSkill,
        token: token,
      );
      if (!mounted) return;
      _showSummaryDialog(created);
    } on ApiException catch (e) {
      if (!mounted) return;

      if (e.statusCode == 401) {
        await auth.logout();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sesi habis, silakan login ulang.')),
        );
      } else if (e.statusCode == 403) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Hanya superuser yang bisa mengubah data ini.'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan (${e.statusCode}): ${e.message}'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tidak bisa terhubung ke server: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showSummaryDialog(Skill created) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Skill berhasil disimpan'),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Nama Skill: ${created.name}'),
              Text('Kategori: ${created.categoryLabel}'),
              Text('Proficiency: ${created.proficiency}%'),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.pop(dialogContext);
                // Ke daftar skill supaya entri baru langsung kelihatan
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
        title: Text(
          _isEdit ? 'Edit Skill' : 'Tambah Skill',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: Theme.of(context).colorScheme.primary,
          iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: _isEdit ? null : const LeftDrawer(),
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
                initialValue: _name,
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
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text("Save"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
