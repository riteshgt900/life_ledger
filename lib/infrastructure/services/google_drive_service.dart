import 'dart:convert';
import 'dart:io';
import 'package:google_sign_in/google_sign_in.dart' as gsi;
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:path_provider/path_provider.dart';

class GoogleDriveService {
  final gsi.GoogleSignIn _googleSignIn = gsi.GoogleSignIn(
    scopes: [drive.DriveApi.driveFileScope],
  );

  gsi.GoogleSignInAccount? _currentUser;
  drive.DriveApi? _driveApi;

  gsi.GoogleSignInAccount? get currentUser => _currentUser;

  Future<gsi.GoogleSignInAccount?> signIn() async {
    try {
      _currentUser = await _googleSignIn.signIn();
      if (_currentUser != null) {
        final httpClient = await _googleSignIn.authenticatedClient();
        if (httpClient != null) {
          _driveApi = drive.DriveApi(httpClient);
        }
      }
      return _currentUser;
    } catch (e) {
      print('Error signing in: $e');
      return null;
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    _currentUser = null;
    _driveApi = null;
  }

  Future<bool> uploadBackup(String jsonContent) async {
    if (_driveApi == null) return false;

    try {
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
      final fileName = 'life_ledger_backup_$timestamp.json';

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsString(jsonContent);

      final media = drive.Media(file.openRead(), file.lengthSync());
      final driveFile = drive.File()
        ..name = fileName
        ..mimeType = 'application/json'
        ..description = 'Life Ledger Backup';

      await _driveApi!.files.create(driveFile, uploadMedia: media);
      return true;
    } catch (e) {
      print('Error uploading backup: $e');
      return false;
    }
  }

  Future<List<drive.File>> listBackups() async {
    if (_driveApi == null) return [];

    try {
      final fileList = await _driveApi!.files.list(
        q: "name contains 'life_ledger_backup_' and trashed = false",
        orderBy: 'createdTime desc',
        $fields: 'files(id, name, createdTime, size)',
      );
      return fileList.files ?? [];
    } catch (e) {
      print('Error listing backups: $e');
      return [];
    }
  }

  Future<String?> downloadBackup(String fileId) async {
    if (_driveApi == null) return null;

    try {
      final media = await _driveApi!.files.get(
        fileId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      ) as drive.Media;

      final List<int> dataStore = [];
      await for (final data in media.stream) {
        dataStore.addAll(data);
      }
      return utf8.decode(dataStore);
    } catch (e) {
      print('Error downloading backup: $e');
      return null;
    }
  }
}
