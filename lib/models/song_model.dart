import 'package:isar/isar.dart';

part 'song_model.g.dart';

@collection
class Song {
  Id id = Isar.autoIncrement;

  late String title;
  late String lyrics;
  late String language;
  late String source; // 'manual' or 'pasted'
  late DateTime createdAt;
}
