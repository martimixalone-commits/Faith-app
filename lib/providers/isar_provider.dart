import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/song_model.dart';
import '../services/isar_service.dart';

final isarServiceProvider = Provider<IsarService>((ref) => IsarService());

final songsProvider = FutureProvider.family<List<Song>, String>((ref, language) async {
  final service = ref.read(isarServiceProvider);
  return service.getSongs(language: language == 'all' ? null : language);
});

final songSearchProvider = FutureProvider.family<List<Song>, String>((ref, query) async {
  if (query.isEmpty) return [];
  final service = ref.read(isarServiceProvider);
  return service.searchSongs(query);
});

final savedVersesProvider = FutureProvider((ref) async {
  final service = ref.read(isarServiceProvider);
  return service.getSavedVerses();
});

final notesProvider = FutureProvider((ref) async {
  final service = ref.read(isarServiceProvider);
  return service.getNotes();
});

final noteSearchProvider = FutureProvider.family<List<dynamic>, String>((ref, query) async {
  if (query.isEmpty) return [];
  final service = ref.read(isarServiceProvider);
  return service.searchNotes(query);
});
