import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key, this.experience});

  /// Kalau diisi, form berjalan dalam mode edit (PUT) untuk experience ini.
  final Experience? experience;

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _endedAtController = TextEditingController();

  String _title = "";
  String _description = "";
  String _category = "full-time"; // default di model Django
  String _thumbnail = "";
  DateTime? _endedAt;
  bool _isSubmitting = false;

  // Batas panjang mengikuti model Experience di Django
  static const int _maxTitleLength = 255;
  static const int _maxThumbnailLength = 200; // default max_length URLField

  bool get _isEdit => widget.experience != null;

  @override
  void initState() {
    super.initState();
    final experience = widget.experience;
    if (experience != null) {
      _title = experience.title;
      _description = experience.description;
      _category = Experience.categories.containsKey(experience.category)
          ? experience.category
          : _category;
      _thumbnail = experience.thumbnail ?? '';
      final ended = experience.endedAt?.toLocal();
      if (ended != null) {
        _endedAt = ended;
        _endedAtController.text = _formatDateTime(ended);
      }
    }
  }

  @override
  void dispose() {
    _endedAtController.dispose();
    super.dispose();
  }

  bool _isValidUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  String _formatDateTime(DateTime value) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(value.day)}/${two(value.month)}/${value.year} '
        '${two(value.hour)}:${two(value.minute)}';
  }

  // ended_at di Django berupa DateTimeField, jadi pilih tanggal lalu jam.
  Future<void> _pickEndedAt() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _endedAt ?? now,
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year + 10),
      helpText: 'Pilih Tanggal Selesai',
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_endedAt ?? now),
    );
    if (time == null) return;

    final picked = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      _endedAt = picked;
      _endedAtController.text = _formatDateTime(picked);
    });
  }

  void _clearEndedAt() {
    setState(() {
      _endedAt = null;
      _endedAtController.clear();
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    final auth = context.read<AuthState>();
    final token = auth.token;
    if (token == null) return;

    final thumbnail = _thumbnail.trim();
    final newExperience = Experience(
      title: _title.trim(),
      description: _description.trim(),
      category: _category,
      thumbnail: thumbnail.isEmpty ? null : thumbnail,
      // Kirim dalam UTC supaya tidak jadi naive datetime di Django
      endedAt: _endedAt?.toUtc(),
    );

    setState(() {
      _isSubmitting = true;
    });

    try {
      final api = context.read<ApiClient>();
      final editing = widget.experience;
      if (editing != null) {
        final updated = await api.updateExperience(
          editing.id!,
          newExperience,
          token: token,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Experience berhasil diperbarui.')),
        );
        Navigator.pop(context, updated);
        return;
      }

      final created = await api.createExperience(
        newExperience,
        token: token,
      );
      if (!mounted) return;

      final ended = created.endedAt;
      showDialog(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Experience berhasil ditambahkan'),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Judul: ${created.title}'),
                  Text('Deskripsi: ${created.description}'),
                  Text(
                    'Kategori: ${Experience.categories[created.category] ?? created.category}',
                  ),
                  if (created.thumbnail != null)
                    Text('URL Thumbnail: ${created.thumbnail}'),
                  Text(
                    'Selesai: ${ended == null ? "Masih berlangsung" : _formatDateTime(ended.toLocal())}',
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                child: const Text('OK'),
                onPressed: () {
                  Navigator.pop(dialogContext);
                  // Ke daftar experience supaya entri baru langsung kelihatan
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ExperienceListScreen(),
                    ),
                  );
                },
              ),
            ],
          );
        },
      );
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

  InputDecoration _decoration(String label, {String? hint, Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      suffixIcon: suffix,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(5.0)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Edit Experience' : 'Tambah Experience',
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
              // === Judul ===
              TextFormField(
                maxLength: _maxTitleLength,
                decoration: _decoration("Judul", hint: "Mentor - DDP0 2026"),
                initialValue: _title,
                onChanged: (value) => _title = value,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Judul tidak boleh kosong!";
                  }
                  if (value.trim().length > _maxTitleLength) {
                    return "Judul maksimal $_maxTitleLength karakter!";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),

              // === Deskripsi ===
              TextFormField(
                maxLines: 3,
                decoration: _decoration(
                  "Deskripsi",
                  hint: "Ceritakan pengalamanmu",
                ),
                initialValue: _description,
                onChanged: (value) => _description = value,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Deskripsi tidak boleh kosong!";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // === Kategori ===
              DropdownButtonFormField<String>(
                decoration: _decoration("Kategori"),
                initialValue: _category,
                items: Experience.categories.entries
                    .map(
                      (e) =>
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                    )
                    .toList(),
                onChanged: (value) => setState(() {
                  _category = value!;
                }),
              ),
              const SizedBox(height: 16),

              // === URL Thumbnail (opsional) ===
              TextFormField(
                keyboardType: TextInputType.url,
                maxLength: _maxThumbnailLength,
                decoration: _decoration(
                  "URL Thumbnail (opsional)",
                  hint: "https://...",
                ),
                initialValue: _thumbnail,
                onChanged: (value) => _thumbnail = value,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return null;
                  if (!_isValidUrl(value)) {
                    return "Format URL tidak valid (harus diawali http:// atau https://)";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),

              // === Tanggal Selesai (opsional) ===
              TextFormField(
                controller: _endedAtController,
                readOnly: true,
                decoration: _decoration(
                  "Tanggal Selesai (kosongkan jika masih berlangsung)",
                  hint: "dd/mm/yyyy hh:mm",
                  suffix: _endedAt == null
                      ? const Icon(Icons.calendar_today)
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          tooltip: 'Kosongkan',
                          onPressed: _clearEndedAt,
                        ),
                ),
                onTap: _pickEndedAt,
              ),
              const SizedBox(height: 24),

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
