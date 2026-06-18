import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/permissions/permission_service.dart';
import '../../domain/entities/captured_photo_entity.dart';
import '../models/captured_photo_model.dart';

abstract class CameraDataSource {
  Future<CapturedPhotoModel> takePhoto();

  Future<CapturedPhotoModel> pickFromGallery();

  Future<bool> checkPermission();

  Future<bool> requestPermission();
}

class CameraDataSourceImpl implements CameraDataSource {
  final ImagePicker picker;
  final PermissionService permissionService;

  static const _maxWidth = 1080.0;
  static const _maxHeight = 1080.0;
  static const _quality = 85;

  const CameraDataSourceImpl({
    required this.picker,
    required this.permissionService,
  });

  @override
  Future<bool> checkPermission() async {
    final status = await permissionService.checkCamera();
    return status.canUsePermission;
  }

  @override
  Future<bool> requestPermission() async {
    final current = await permissionService.checkCamera();
    if (current.canUsePermission) return true;

    if (current == AppPermissionStatus.permanentlyDenied) {
      await permissionService.openSettings();
      return false;
    }

    final result = await permissionService.requestCamera();
    if (result == AppPermissionStatus.permanentlyDenied) {
      await permissionService.openSettings();
    }
    return result.canUsePermission;
  }

  @override
  Future<CapturedPhotoModel> takePhoto() async {
    final granted = await requestPermission();
    if (!granted) {
      throw const CameraException('permission', 'Permiso de camara denegado');
    }

    final file = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: _maxWidth,
      maxHeight: _maxHeight,
      imageQuality: _quality,
      preferredCameraDevice: CameraDevice.rear,
    );

    if (file == null) {
      throw const CameraException('cancelled', 'Usuario cancelo la captura');
    }

    return _persistPickedFile(file, PhotoSource.camera);
  }

  @override
  Future<CapturedPhotoModel> pickFromGallery() async {
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: _maxWidth,
      maxHeight: _maxHeight,
      imageQuality: _quality,
    );

    if (file == null) {
      throw const CameraException('cancelled', 'Usuario cancelo la seleccion');
    }

    return _persistPickedFile(file, PhotoSource.gallery);
  }

  Future<CapturedPhotoModel> _persistPickedFile(
    XFile file,
    PhotoSource source,
  ) async {
    final documents = await getApplicationDocumentsDirectory();
    final photosDir = Directory(p.join(documents.path, 'captured_photos'));
    if (!photosDir.existsSync()) {
      photosDir.createSync(recursive: true);
    }

    final extension = p.extension(file.path).isEmpty
        ? '.jpg'
        : p.extension(file.path);
    final fileName =
        '${source.name}_${DateTime.now().millisecondsSinceEpoch}$extension';
    final savedFile = await File(file.path).copy(
      p.join(photosDir.path, fileName),
    );

    return CapturedPhotoModel(
      localPath: savedFile.path,
      fileSizeBytes: await savedFile.length(),
      capturedAt: DateTime.now(),
      source: source,
    );
  }
}
