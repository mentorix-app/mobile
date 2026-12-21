import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/auth/domain/failures/auth_failure.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_state.dart';
import 'package:mentorix_app/features/profile/domain/entities/avatar_source.dart';
import 'package:mentorix_app/features/profile/domain/repositories/avatar_photo_picker.dart';

sealed class AvatarState {
  const AvatarState();
}

final class AvatarIdle extends AvatarState {
  const AvatarIdle();
}

final class AvatarBusy extends AvatarState {
  const AvatarBusy();
}

final class AvatarFailed extends AvatarState {
  const AvatarFailed(this.failure);
  final AuthFailure failure;
}

class AvatarCubit extends Cubit<AvatarState> {
  AvatarCubit(this._picker, this._session) : super(const AvatarIdle());

  final AvatarPhotoPicker _picker;
  final SessionCubit _session;

  Future<void> choose(AvatarSource source, {required String cropTitle}) async {
    if (state is AvatarBusy) return;
    final current = _session.state;
    if (current is! SessionAuthenticated) return;
    emit(const AvatarBusy());
    try {
      final jpeg = await _picker.pick(source, cropTitle: cropTitle);
      if (isClosed) return;
      final latest = _session.state;
      if (jpeg != null &&
          latest is SessionAuthenticated &&
          latest.profile.userId == current.profile.userId) {
        await _session.updateAvatar(jpeg);
      }
      if (isClosed) return;
      emit(const AvatarIdle());
    } on AuthFailure catch (failure) {
      if (isClosed) return;
      emit(AvatarFailed(failure));
    }
  }

  Future<void> remove() async {
    if (state is AvatarBusy) return;
    emit(const AvatarBusy());
    try {
      await _session.updateAvatar(null);
      if (isClosed) return;
      emit(const AvatarIdle());
    } on AuthFailure catch (failure) {
      if (isClosed) return;
      emit(AvatarFailed(failure));
    }
  }
}
