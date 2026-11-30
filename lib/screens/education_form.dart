import 'package:flutter/material.dart';
import 'package:pbp_flutter/models/education.dart';
import 'package:pbp_flutter/services/api_client.dart';
import 'package:pbp_flutter/services/auth_state.dart';
import 'package:pbp_flutter/widgets/auth_guard.dart';
import 'package:pbp_flutter/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();
  String _institution = '';
  String _program = '';
  String _field = '';
  String _startedAt = '';
  bool _isSubmitting = false;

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

    final newEducation = Education(
      institution: _institution.trim(),
      program: _program.trim(),
      field: _field.trim(),
      startedAt: _startedAt.trim(),
    );

    try {
      final created = await context.read<ApiClient>().createEducation(
        newEducation,
        token: token,
      );

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Edukasi berhasil ditambahkan!'),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Institusi: ${created.institution}'),
                  const SizedBox(height: 4),
                  Text('Program: ${created.program}'),
                  const SizedBox(height: 4),
                  Text('Bidang: ${created.field}'),
                  if (created.startedAt.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text('Mulai: ${created.startedAt}'),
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
                'Gagal menambahkan edukasi (${e.statusCode}): ${e.message}',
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
        title: const Text('Add Education Form'),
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
              // Institution
              TextFormField(
                decoration: InputDecoration(
                  hintText: 'Nama Institusi / Universitas',
                  labelText: 'Nama Institusi',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                ),
                onChanged: (value) => _institution = value,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama institusi tidak boleh kosong!';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Program (Degree / Title)
              TextFormField(
                decoration: InputDecoration(
                  hintText: 'Contoh: S1 / Sarjana Komputer',
                  labelText: 'Program / Gelar',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                ),
                onChanged: (value) => _program = value,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Program / gelar tidak boleh kosong!';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Field of study
              TextFormField(
                decoration: InputDecoration(
                  hintText: 'Contoh: Ilmu Komputer / Sistem Informasi',
                  labelText: 'Bidang Studi',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                ),
                onChanged: (value) => _field = value,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Bidang studi tidak boleh kosong!';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Started At (Year or Date)
              TextFormField(
                decoration: InputDecoration(
                  hintText: 'Tahun Mulai (misal: 2022) atau YYYY-MM-DD',
                  labelText: 'Tahun / Waktu Mulai',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                ),
                onChanged: (value) => _startedAt = value,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Waktu mulai tidak boleh kosong!';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Save button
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
