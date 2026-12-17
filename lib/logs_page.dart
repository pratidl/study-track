import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'log_repository.dart';

class LogsPage extends StatefulWidget {
  const LogsPage({super.key});

  @override
  State<LogsPage> createState() => _LogsPageState();
}

class _LogsPageState extends State<LogsPage> {
  final repo = LogRepository();
  final form = GlobalKey<FormState>();

  final materi = TextEditingController();
  final sumber = TextEditingController();
  final durasi = TextEditingController();
  final tanggal = TextEditingController();

  late Future<List<StudyLog>> logs;

  int? editingId;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    tanggal.text = DateTime.now().toIso8601String().split('T')[0];
    logs = repo.list();
  }

  @override
  void dispose() {
    materi.dispose();
    sumber.dispose();
    durasi.dispose();
    tanggal.dispose();
    super.dispose();
  }

  void refresh() {
    setState(() {
      logs = repo.list();
    });
  }

  void resetForm() {
    form.currentState?.reset();

    materi.clear();
    sumber.clear();
    durasi.clear();

    tanggal.text = DateTime.now().toIso8601String().split('T')[0];

    editingId = null;
  }

  void startEdit(StudyLog log) {
    setState(() {
      form.currentState?.reset();

      editingId = log['id'] as int;
      materi.text = log['materi'] as String;
      sumber.text = log['sumber_belajar'] as String;
      durasi.text = log['durasi_menit'].toString();
      tanggal.text = log['tanggal'] as String;
    });
  }

  Future<void> runAction(
    Future<void> Function() action,
  ) async {
    if (busy) return;

    setState(() => busy = true);

    try {
      await action();
    } catch (error) {
      if (!mounted) return;

      final text = switch (error) {
        PostgrestException e => e.message,
        AuthException e => e.message,
        StateError e => e.message.toString(),
        _ => 'Permintaan gagal. Periksa koneksi dan coba lagi.',
      };

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(text)),
      );
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  String? requiredText(String? value) =>
      (value ?? '').trim().isEmpty ? 'Wajib diisi' : null;

  Future<void> save() async {
    if (busy || !form.currentState!.validate()) return;

    final id = editingId;
    final m = materi.text.trim();
    final s = sumber.text.trim();
    final d = int.tryParse(durasi.text.trim());
    final t = tanggal.text.trim();

    if (d == null || d <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Durasi harus lebih dari 0.'),
        ),
      );
      return;
    }

    if (DateTime.tryParse(t) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Format tanggal harus YYYY-MM-DD.'),
        ),
      );
      return;
    }

    await runAction(() async {
      if (id == null) {
        await repo.add(m, s, d, t);
      } else {
        await repo.edit(id, m, s, d, t);
      }

      if (!mounted) return;

      resetForm();
      refresh();
    });
  }

  Future<void> confirmDelete(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Hapus log belajar ini?'),
        content: const Text(
          'Data yang dihapus tidak dapat dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    await runAction(() async {
      await repo.remove(id);

      if (!mounted) return;

      if (editingId == id) {
        resetForm();
      }

      refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('StudyTrack SDG4 - 116'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
            onPressed: busy ? null : refresh,
          ),
          TextButton(
            onPressed: busy
                ? null
                : () => runAction(
                      () => Supabase.instance.client.auth.signOut(),
                    ),
            child: const Text('Keluar'),
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Form(
            key: form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  editingId == null
                      ? 'Tambah Log Belajar'
                      : 'Edit Log Belajar',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: materi,
                  enabled: !busy,
                  validator: requiredText,
                  decoration: const InputDecoration(
                    labelText: 'Materi yang Dipelajari',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                TextFormField(
                  controller: sumber,
                  enabled: !busy,
                  validator: requiredText,
                  decoration: const InputDecoration(
                    labelText: 'Sumber Belajar',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                TextFormField(
                  controller: durasi,
                  enabled: !busy,
                  keyboardType: TextInputType.number,
                  validator: requiredText,
                  decoration: const InputDecoration(
                    labelText: 'Durasi (menit)',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                TextFormField(
                  controller: tanggal,
                  enabled: !busy,
                  validator: (value) {
                    if (requiredText(value) != null) {
                      return 'Wajib diisi';
                    }

                    if (DateTime.tryParse(value!.trim()) == null) {
                      return 'Gunakan format YYYY-MM-DD';
                    }

                    return null;
                  },
                  decoration: const InputDecoration(
                    labelText: 'Tanggal (YYYY-MM-DD)',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                FilledButton(
                  onPressed: busy ? null : save,
                  child: Text(
                    busy ? 'Memproses...' : 'Simpan',
                  ),
                ),

                if (editingId != null)
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => setState(resetForm),
                    child: const Text('Batal Edit'),
                  ),
              ],
            ),
          ),

          const Divider(height: 36),

          const Text(
            'Riwayat Belajar',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          FutureBuilder<List<StudyLog>>(
            future: logs,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snap.hasError) {
                return const Text(
                  'Gagal memuat data. Tekan ikon Muat ulang.',
                );
              }

              final rows = snap.data ?? <StudyLog>[];

              if (rows.isEmpty) {
                return const Text('Belum ada log belajar.');
              }

              return Column(
                children: rows.map((log) {
                  final id = log['id'] as int;

                  return Card(
                    child: ExpansionTile(
                      title: Text(log['materi'] as String),
                      subtitle: Text(
                        '${log['tanggal']} • ${log['durasi_menit']} menit',
                      ),
                      children: [
                        ListTile(
                          title: const Text('Sumber Belajar'),
                          subtitle: Text(
                            log['sumber_belajar'] as String,
                          ),
                        ),

                        Wrap(
                          children: [
                            TextButton(
                              onPressed: busy
                                  ? null
                                  : () => startEdit(log),
                              child: const Text('Edit'),
                            ),

                            TextButton(
                              onPressed: busy
                                  ? null
                                  : () => confirmDelete(id),
                              child: const Text('Hapus'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
