import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mentorix_app/features/auth/domain/failures/auth_failure.dart';
import 'package:mentorix_app/features/profile/data/avatar_jpeg_encoder.dart';
import 'package:mentorix_app/features/profile/domain/entities/avatar_source.dart';
import 'package:mentorix_app/features/profile/domain/repositories/avatar_photo_picker.dart';

class AvatarPhotoPickerImpl implements AvatarPhotoPicker {
  @override
  Future<Uint8List?> pick(
    AvatarSource source, {
    required String cropTitle,
  }) async {
    try {
      final file = await ImagePicker().pickImage(
        source: source == AvatarSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        requestFullMetadata: false,
      );
      if (file == null) return null;
      final cropped = await ImageCropper().cropImage(
        sourcePath: file.path,
        maxWidth: AvatarJpegEncoder.maxSide,
        maxHeight: AvatarJpegEncoder.maxSide,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 90,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: cropTitle,
            cropStyle: CropStyle.circle,
            lockAspectRatio: true,
            hideBottomControls: true,
          ),
          IOSUiSettings(
            title: cropTitle,
            cropStyle: CropStyle.circle,
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
            aspectRatioPickerButtonHidden: true,
          ),
        ],
      );
      if (cropped == null) return null;
      final bytes = await cropped.readAsBytes();
      final jpeg = await compute(encodeAvatarJpeg, bytes);
      if (jpeg == null) throw const AvatarInvalidFailure();
      if (jpeg.length > AvatarJpegEncoder.maxBytes) {
        throw const AvatarTooLargeFailure();
      }
      return jpeg;
    } on AuthFailure {
      rethrow;
    } on PlatformException {
      throw const AvatarSelectionFailure();
    } on Exception {
      throw const AvatarInvalidFailure();
    }
  }
}
