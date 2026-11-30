import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';

class ExperienceDetailScreen extends StatefulWidget {
  const ExperienceDetailScreen({super.key, required this.experience});

  final Experience experience;

  @override
  State<ExperienceDetailScreen> createState() => _ExperienceDetailScreenState();
}

class _ExperienceDetailScreenState extends State<ExperienceDetailScreen> {
  late Experience experience = widget.experience;

  Future<void> _edit() async {
    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;
    final updated = await Navigator.push<Experience>(
      context,
      MaterialPageRoute(
        builder: (context) => ExperienceFormPage(experience: experience),
      ),
    );
    if (updated != null && mounted) {
      setState(() => experience = updated);
    }
  }

  String _formatDateTime(DateTime value) {
    final local = value.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(local.day)}/${two(local.month)}/${local.year} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  Widget _section(String label, Widget content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          content,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final thumbnail = experience.thumbnail ?? '';
    final category = experience.categoryDisplay.isNotEmpty
        ? experience.categoryDisplay
        : (Experience.categories[experience.category] ?? experience.category);
    final started = experience.startedAt;
    final ended = experience.endedAt;

    return Scaffold(
      appBar: AppBar(
        title: Text(experience.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit',
            onPressed: _edit,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail cuma ditampilin kalau URL-nya ada
            if (thumbnail.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  thumbnail,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const SizedBox(
                    height: 200,
                    child: Center(child: Icon(Icons.broken_image, size: 48)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              experience.title,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _section('Kategori', Text(category)),
            _section('Deskripsi', Text(experience.description)),
            _section(
              'Mulai',
              Text(started == null ? '-' : _formatDateTime(started)),
            ),
            _section(
              'Selesai',
              Text(
                ended == null ? 'Masih berlangsung' : _formatDateTime(ended),
              ),
            ),
            _section(
              'URL Thumbnail',
              SelectableText(thumbnail.isEmpty ? '-' : thumbnail),
            ),
          ],
        ),
      ),
    );
  }
}
