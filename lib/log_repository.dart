import 'package:supabase_flutter/supabase_flutter.dart';

typedef StudyLog = Map<String, dynamic>;

class LogRepository {
  final _db = Supabase.instance.client;

  Future<List<StudyLog>> list() async {
    return await _db
        .from('log_belajar')
        .select(
          'id, materi, sumber_belajar, durasi_menit, tanggal',
        )
        .order('created_at', ascending: false)
        .order('id', ascending: false);
  }

  Future<void> add(
    String materi,
    String sumber,
    int durasi,
    String tanggal,
  ) async {
    await _db.from('log_belajar').insert({
      'materi': materi,
      'sumber_belajar': sumber,
      'durasi_menit': durasi,
      'tanggal': tanggal,
    });
  }

  Future<void> edit(
    int id,
    String materi,
    String sumber,
    int durasi,
    String tanggal,
  ) async {
    final result = await _db
        .from('log_belajar')
        .update({
          'materi': materi,
          'sumber_belajar': sumber,
          'durasi_menit': durasi,
          'tanggal': tanggal,
        })
        .eq('id', id)
        .select('id')
        .maybeSingle();

    if (result == null) {
      throw StateError('Data tidak dapat diubah.');
    }
  }

  Future<void> remove(int id) async {
    final result = await _db
        .from('log_belajar')
        .delete()
        .eq('id', id)
        .select('id')
        .maybeSingle();

    if (result == null) {
      throw StateError('Data tidak dapat dihapus.');
    }
  }
}
