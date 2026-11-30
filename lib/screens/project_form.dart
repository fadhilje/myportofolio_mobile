import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ProjectFormPage extends StatefulWidget {
  const ProjectFormPage({super.key, this.project});

  /// Kalau diisi, form berjalan dalam mode edit (PUT) untuk proyek ini.
  final Project? project;

  @override
  State<ProjectFormPage> createState() => _ProjectFormPageState();
}

class _ProjectFormPageState extends State<ProjectFormPage> {
  final _formKey = GlobalKey<FormState>();

  String _title = "";
  String _description = "";
  String _techStack = "";
  String _projectUrl = "";
  String _projectImageUrl = "";
  bool _isSubmitting = false;

  bool get _isEdit => widget.project != null;

  @override
  void initState() {
    super.initState();
    final project = widget.project;
    if (project != null) {
      _title = project.title;
      _description = project.description;
      _techStack = project.techStack;
      _projectUrl = project.projectUrl;
      _projectImageUrl = project.projectImageUrl;
    }
  }

  // Batas panjang mengikuti model Project di Django
  static const int _maxTitleLength = 255;
  static const int _maxTechStackLength = 255;
  static const int _maxImageUrlLength = 500;

  // Cek format URL: harus http/https dan punya host
  bool _isValidUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  Future<void> _submit() async {
    // 1. Validasi form
    if (!_formKey.currentState!.validate()) return;

    // 2. Pastikan sudah login
    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    final auth = context.read<AuthState>();
    final token = auth.token;
    if (token == null) return;

    final newProject = Project(
      title: _title.trim(),
      description: _description.trim(),
      techStack: _techStack.trim(),
      projectUrl: _projectUrl.trim(),
      projectImageUrl: _projectImageUrl.trim(),
    );

    setState(() {
      _isSubmitting = true;
    });

    try {
      final api = context.read<ApiClient>();
      final editing = widget.project;
      if (editing != null) {
        final updated = await api.updateProject(
          editing.id!,
          newProject,
          token: token,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Proyek berhasil diperbarui.')),
        );
        Navigator.pop(context, updated);
        return;
      }

      // 3. Kirim ke Django
      final created = await api.createProject(
        newProject,
        token: token,
      );
      if (!mounted) return;

      // 4. 201 Created -> tampilkan AlertDialog
      showDialog(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Proyek berhasil ditambahkan'),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Nama Proyek: ${created.title}'),
                  Text('Deskripsi: ${created.description}'),
                  Text('Teknologi: ${created.techStack}'),
                  if (created.projectUrl.isNotEmpty)
                    Text('URL Proyek: ${created.projectUrl}'),
                  if (created.projectImageUrl.isNotEmpty)
                    Text('URL Gambar: ${created.projectImageUrl}'),
                ],
              ),
            ),
            actions: [
              TextButton(
                child: const Text('OK'),
                onPressed: () {
                  Navigator.pop(dialogContext);
                  // Ke daftar proyek supaya entri baru langsung kelihatan
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProjectListScreen(),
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
        // Token tidak valid / kadaluarsa -> logout & minta login ulang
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
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  InputDecoration _decoration(String label, {String? hint}) {
    return InputDecoration(
      hintText: hint ?? label,
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(5.0)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Center(
          child: Text(_isEdit ? 'Edit Project' : 'Add Project Form'),
        ),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      // Mode edit pakai tombol back, bukan drawer
      drawer: _isEdit ? null : const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // === Title ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  maxLength: _maxTitleLength,
                  decoration: _decoration(
                    "Nama Proyek",
                    hint: "Portfolio Website",
                  ),
                  initialValue: _title,
                  onChanged: (value) => _title = value,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Nama proyek tidak boleh kosong!";
                    }
                    if (value.trim().length > _maxTitleLength) {
                      return "Nama proyek maksimal $_maxTitleLength karakter!";
                    }
                    return null;
                  },
                ),
              ),

              // === Description ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  maxLines: 3,
                  decoration: _decoration(
                    "Deskripsi Proyek",
                    hint: "Ceritakan Proyekmu",
                  ),
                  initialValue: _description,
                  onChanged: (value) => _description = value,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Deskripsi proyek tidak boleh kosong!";
                    }
                    return null;
                  },
                ),
              ),

              // === Tech Stack ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  maxLength: _maxTechStackLength,
                  decoration: _decoration(
                    "Teknologi yang Digunakan",
                    hint: "Django, Python, HTML, CSS",
                  ),
                  initialValue: _techStack,
                  onChanged: (value) => _techStack = value,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Teknologi tidak boleh kosong!";
                    }
                    if (value.trim().length > _maxTechStackLength) {
                      return "Teknologi maksimal $_maxTechStackLength karakter!";
                    }
                    return null;
                  },
                ),
              ),

              // === Project URL (opsional, blank=True di Django) ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  keyboardType: TextInputType.url,
                  decoration: _decoration(
                    "URL Proyek (opsional)",
                    hint: "https://github.com/username/repo",
                  ),
                  initialValue: _projectUrl,
                  onChanged: (value) => _projectUrl = value,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return null;
                    if (!_isValidUrl(value)) {
                      return "Format URL tidak valid (harus diawali http:// atau https://)";
                    }
                    return null;
                  },
                ),
              ),

              // === Project Image URL (opsional, max 500 di Django) ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  keyboardType: TextInputType.url,
                  maxLength: _maxImageUrlLength,
                  decoration: _decoration(
                    "URL Gambar Proyek (opsional)",
                    hint: "https://drive.google.com/thumbnail?id=...&sz=w1000",
                  ),
                  initialValue: _projectImageUrl,
                  onChanged: (value) => _projectImageUrl = value,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return null;
                    if (value.trim().length > _maxImageUrlLength) {
                      return "URL gambar maksimal $_maxImageUrlLength karakter!";
                    }
                    if (!_isValidUrl(value)) {
                      return "Format URL tidak valid";
                    }
                    return null;
                  },
                ),
              ),

              // === Tombol Simpan ===
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(Colors.indigo),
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
                        : const Text(
                            "Save",
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
