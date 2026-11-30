import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key, this.education});

  /// Kalau diisi, form berjalan dalam mode edit (PUT) untuk data ini.
  final Education? education;

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();

  // Controller untuk menampilkan tanggal yang dipilih lewat showDatePicker().
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();

  String _institution = "";
  String _level = "S1"; // default
  String _major = "";
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isOngoing = false;
  String _gpa = "";
  String _activities = "";
  bool _isSubmitting = false;

  // Batas panjang mengikuti model Education di Django
  static const int _maxNameLength = 100;
  static const int _maxActivitiesLength = 500;

  final List<String> _levels = Education.levels;

  bool get _isEdit => widget.education != null;

  @override
  void initState() {
    super.initState();
    final education = widget.education;
    if (education != null) {
      _institution = education.institution;
      _level = _levels.contains(education.level) ? education.level : _level;
      _major = education.major;
      _startDate = education.startDate;
      _startDateController.text = _formatDate(education.startDate);
      _endDate = education.endDate;
      _isOngoing = education.endDate == null;
      if (education.endDate != null) {
        _endDateController.text = _formatDate(education.endDate!);
      }
      _gpa = education.gpa;
      _activities = education.activities;
    }
  }

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  // Mengubah DateTime menjadi format dd/mm/yyyy.
  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  // Membuka date picker untuk tanggal mulai atau tanggal selesai.
  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final initialDate = isStart
        ? (_startDate ?? now)
        : (_endDate ?? _startDate ?? now);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year + 10),
      helpText: isStart ? 'Pilih Tanggal Mulai' : 'Pilih Tanggal Selesai',
    );
    if (picked == null) return;

    setState(() {
      if (isStart) {
        _startDate = picked;
        _startDateController.text = _formatDate(picked);
      } else {
        _endDate = picked;
        _endDateController.text = _formatDate(picked);
      }
    });
  }

  // Validator teks wajib: tidak boleh kosong/hanya spasi dan ada batas panjang.
  String? _validateRequiredText(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return "$fieldName tidak boleh kosong!";
    }
    if (value.trim().length > _maxNameLength) {
      return "$fieldName maksimal $_maxNameLength karakter!";
    }
    return null;
  }

  // IPK wajib diisi angka 0.00 - 4.00, atau "-" jika tidak ingin dicantumkan.
  String? _validateGpa(String? value) {
    final gpa = value?.trim() ?? "";
    if (gpa.isEmpty) {
      return 'IPK tidak boleh kosong! Isi "-" jika tidak ingin dicantumkan';
    }
    if (gpa == "-") return null;
    if (!RegExp(r'^\d+([.,]\d{1,2})?$').hasMatch(gpa)) {
      return 'IPK harus berupa angka (contoh: 3.75) atau "-"';
    }
    final number = double.parse(gpa.replaceAll(',', '.'));
    if (number < 0 || number > 4) {
      return "IPK harus di antara 0.00 dan 4.00!";
    }
    return null;
  }

  InputDecoration _decoration(String label, {String? hint, Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      suffixIcon: suffix,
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

    final newEducation = Education(
      institution: _institution.trim(),
      level: _level,
      major: _major.trim(),
      startDate: _startDate!,
      endDate: _isOngoing ? null : _endDate,
      // Django menyimpan IPK dengan titik, mis. "3.75"
      gpa: _gpa.trim().replaceAll(',', '.'),
      activities: _activities.trim(),
    );

    setState(() {
      _isSubmitting = true;
    });

    try {
      final api = context.read<ApiClient>();
      final editing = widget.education;
      if (editing != null) {
        final updated = await api.updateEducation(
          editing.id!,
          newEducation,
          token: token,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data pendidikan berhasil diperbarui.')),
        );
        Navigator.pop(context, updated);
        return;
      }

      final created = await api.createEducation(
        newEducation,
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

  void _showSummaryDialog(Education created) {
    final end = created.endDate;
    final period =
        '${_formatDate(created.startDate)} - ${end == null ? "Sekarang" : _formatDate(end)}';
    final activities = created.activities.isEmpty ? "-" : created.activities;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Data pendidikan berhasil disimpan'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Institusi: ${created.institution}'),
                Text('Jenjang: ${created.level}'),
                Text('Jurusan/Program Studi: ${created.major}'),
                Text('Periode: $period'),
                Text('IPK: ${created.gpa}'),
                Text('Kegiatan & Prestasi: $activities'),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.pop(dialogContext);
                // Ke daftar education supaya entri baru langsung kelihatan
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EducationListScreen(),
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Edit Pendidikan' : 'Tambah Pendidikan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: _isEdit ? null : const LeftDrawer(),
      body: Form(
        key: _formKey,
        // SingleChildScrollView agar semua input dan tombol Simpan tetap bisa
        // dijangkau pada layar sempit atau saat papan ketik tampil.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // === Nama Institusi ===
              TextFormField(
                decoration: _decoration(
                  "Nama Institusi",
                  hint: "Contoh: Universitas Indonesia",
                ),
                initialValue: _institution,
                onChanged: (String value) {
                  setState(() {
                    _institution = value;
                  });
                },
                validator: (value) =>
                    _validateRequiredText(value, "Nama institusi"),
              ),
              const SizedBox(height: 16),

              // === Jenjang ===
              DropdownButtonFormField<String>(
                decoration: _decoration("Jenjang"),
                initialValue: _level,
                items: _levels
                    .map(
                      (level) =>
                          DropdownMenuItem(value: level, child: Text(level)),
                    )
                    .toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _level = newValue!;
                  });
                },
              ),
              const SizedBox(height: 16),

              // === Jurusan / Program Studi ===
              TextFormField(
                decoration: _decoration(
                  "Jurusan/Program Studi",
                  hint: "Contoh: Ilmu Komputer",
                ),
                initialValue: _major,
                onChanged: (String value) {
                  setState(() {
                    _major = value;
                  });
                },
                validator: (value) =>
                    _validateRequiredText(value, "Jurusan/Program studi"),
              ),
              const SizedBox(height: 16),

              // === Tanggal Mulai ===
              TextFormField(
                controller: _startDateController,
                readOnly: true,
                decoration: _decoration(
                  "Tanggal Mulai",
                  hint: "dd/mm/yyyy",
                  suffix: const Icon(Icons.calendar_today),
                ),
                onTap: () => _pickDate(isStart: true),
                validator: (_) {
                  if (_startDate == null) {
                    return "Tanggal mulai harus diisi!";
                  }
                  return null;
                },
              ),

              // === Masih Berlangsung ===
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text("Masih berlangsung"),
                value: _isOngoing,
                onChanged: (bool? value) {
                  setState(() {
                    _isOngoing = value ?? false;
                    if (_isOngoing) {
                      _endDate = null;
                      _endDateController.clear();
                    }
                  });
                },
              ),

              // === Tanggal Selesai (disembunyikan jika masih berlangsung) ===
              if (!_isOngoing) ...[
                TextFormField(
                  controller: _endDateController,
                  readOnly: true,
                  decoration: _decoration(
                    "Tanggal Selesai",
                    hint: "dd/mm/yyyy",
                    suffix: const Icon(Icons.calendar_today),
                  ),
                  onTap: () => _pickDate(isStart: false),
                  validator: (_) {
                    if (_endDate == null) {
                      return "Tanggal selesai harus diisi!";
                    }
                    if (_startDate != null && _endDate!.isBefore(_startDate!)) {
                      return "Tanggal selesai tidak boleh sebelum tanggal mulai!";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
              ],

              // === IPK ===
              TextFormField(
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: _decoration(
                  "IPK",
                  hint: 'Contoh: 3.75, atau "-" jika tidak dicantumkan',
                ),
                initialValue: _gpa,
                onChanged: (String value) {
                  setState(() {
                    _gpa = value;
                  });
                },
                validator: _validateGpa,
              ),
              const SizedBox(height: 16),

              // === Kegiatan & Prestasi ===
              TextFormField(
                maxLines: 5,
                maxLength: _maxActivitiesLength,
                decoration: _decoration(
                  "Kegiatan & Prestasi (opsional)",
                  hint:
                      "Contoh: Juara 1 Lomba Competitive Programming, "
                      "Ketua BEM, Asisten Dosen",
                ),
                initialValue: _activities,
                onChanged: (String value) {
                  setState(() {
                    _activities = value;
                  });
                },
                validator: (String? value) {
                  if (value != null &&
                      value.trim().length > _maxActivitiesLength) {
                    return "Kegiatan & prestasi maksimal "
                        "$_maxActivitiesLength karakter!";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),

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
                    : const Text("Simpan"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
