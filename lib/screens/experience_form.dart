import 'package:flutter/material.dart';
import 'package:pbp_flutter/models/experience.dart';
import 'package:pbp_flutter/services/api_client.dart';
import 'package:pbp_flutter/services/auth_state.dart';
import 'package:pbp_flutter/widgets/auth_guard.dart';
import 'package:pbp_flutter/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String _description = '';
  String _category = 'full-time';
  String _thumbnail = '';
  String _startedAt = '';
  String _endedAt = '';
  bool _isSubmitting = false;

  final List<Map<String, String>> _categories = const [
    {'value': 'internship', 'label': 'Internship'},
    {'value': 'research', 'label': 'Research'},
    {'value': 'volunteer', 'label': 'Volunteer'},
    {'value': 'part-time', 'label': 'Part-Time'},
    {'value': 'full-time', 'label': 'Full-Time'},
    {'value': 'freelance', 'label': 'Freelance'},
  ];

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final allowed = await ensureLoggedIn(context);
    if (!allowed || !mounted) return;

    final authState = context.read<AuthState>();
    final token = authState.token;
    if (token == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Anda belum login.')));
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final newExp = Experience(
      title: _title.trim(),
      description: _description.trim(),
      category: _category,
      thumbnail: _thumbnail.trim(),
      startedAt: _startedAt.trim(),
      endedAt: _endedAt.trim(),
    );

    try {
      final created = await context.read<ApiClient>().createExperience(
        newExp,
        token: token,
      );

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Pengalaman berhasil ditambahkan!'),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Judul: ${created.title}'),
                  const SizedBox(height: 4),
                  Text('Kategori: ${created.category}'),
                  const SizedBox(height: 4),
                  Text('Deskripsi: ${created.description}'),
                  if (created.startedAt.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Periode: ${created.startedAt} - ${created.endedAt.isNotEmpty ? created.endedAt : "Sekarang"}',
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                child: const Text('OK'),
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _formKey.currentState?.reset();
                  Navigator.pop(context, true);
                },
              ),
            ],
          );
        },
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await authState.logout();
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Sesi telah berakhir. Silakan login kembali.'),
            ),
          );
        await ensureLoggedIn(context);
      } else {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Gagal menambahkan pengalaman (${e.statusCode}): ${e.message}',
              ),
            ),
          );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Experience Form'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title
              TextFormField(
                decoration: InputDecoration(
                  hintText: 'Judul Pengalaman / Posisi',
                  labelText: 'Judul Posisi',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                ),
                onChanged: (value) => _title = value,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Judul posisi tidak boleh kosong!';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Category dropdown
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Kategori Pengalaman',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                ),
                value: _category,
                items: _categories.map((c) {
                  return DropdownMenuItem<String>(
                    value: c['value'],
                    child: Text(c['label']!),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _category = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Deskripsi tanggung jawab atau pencapaian',
                  labelText: 'Deskripsi',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                ),
                onChanged: (value) => _description = value,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Deskripsi tidak boleh kosong!';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Thumbnail URL (Optional)
              TextFormField(
                decoration: InputDecoration(
                  hintText: 'https://example.com/logo.png (Opsional)',
                  labelText: 'Thumbnail URL (Opsional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                ),
                onChanged: (value) => _thumbnail = value,
              ),
              const SizedBox(height: 16),

              // Started At
              TextFormField(
                decoration: InputDecoration(
                  hintText: 'YYYY-MM-DD atau Tahun (misal: 2023)',
                  labelText: 'Tanggal Mulai',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                ),
                onChanged: (value) => _startedAt = value,
              ),
              const SizedBox(height: 16),

              // Ended At
              TextFormField(
                decoration: InputDecoration(
                  hintText: 'YYYY-MM-DD (Kosongkan jika masih berlangsung)',
                  labelText: 'Tanggal Selesai (Opsional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                ),
                onChanged: (value) => _endedAt = value,
              ),
              const SizedBox(height: 24),

              // Submit button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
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
                    : const Text(
                        'Save',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
