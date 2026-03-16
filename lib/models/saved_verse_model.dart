import 'package:isar/isar.dart';

part 'saved_verse_model.g.dart';

@collection
class SavedVerse {
  Id id = Isar.autoIncrement;

  late String reference;
  late String text;
  late String language;
  String? highlightColor;
  late DateTime savedAt;
}
