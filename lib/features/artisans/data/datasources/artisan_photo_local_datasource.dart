import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

abstract class ArtisanPhotoLocalDataSource {
  Future<Map<int, String>> loadPhotoPaths();

  Future<void> savePhotoPath(int artisanId, String photoPath);
}

class ArtisanPhotoLocalDataSourceImpl implements ArtisanPhotoLocalDataSource {
  const ArtisanPhotoLocalDataSourceImpl();

  @override
  Future<Map<int, String>> loadPhotoPaths() async {
    final file = await _storageFile();
    if (!file.existsSync()) return {};

    final raw = await file.readAsString();
    if (raw.trim().isEmpty) return {};

    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (key, value) => MapEntry(int.parse(key), value.toString()),
    );
  }

  @override
  Future<void> savePhotoPath(int artisanId, String photoPath) async {
    final current = await loadPhotoPaths();
    current[artisanId] = photoPath;

    final file = await _storageFile();
    await file.writeAsString(
      jsonEncode(current.map((key, value) => MapEntry('$key', value))),
    );
  }

  Future<File> _storageFile() async {
    final documents = await getApplicationDocumentsDirectory();
    return File(p.join(documents.path, 'artisan_photo_paths.json'));
  }
}
