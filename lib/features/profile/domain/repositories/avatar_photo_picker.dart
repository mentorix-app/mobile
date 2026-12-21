import 'dart:typed_data';

import 'package:mentorix_app/features/profile/domain/entities/avatar_source.dart';

abstract interface class AvatarPhotoPicker {
  Future<Uint8List?> pick(AvatarSource source, {required String cropTitle});
}
