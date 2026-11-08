import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/auth/domain/failures/auth_failure.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/name_state.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';

/// Ввод и изменение имени (`PATCH /auth/me`). Один экран для обоих случаев: после
/// входа с пустым именем и «Имя» в профиле.
class NameCubit extends Cubit<NameState> {
  NameCubit(this._session) : super(const NameInitial());

  /// Сервер принимает до 100 символов (`MePatchRequest.name.maxLength`).
  static const maxLength = 100;

  final SessionCubit _session;

  /// Пустое после обрезки имя не отправляется: поле обязательное, а пустая
  /// строка на сервере стирает имя.
  Future<void> save(String input) async {
    if (state is NameSaving) return;

    final name = input.trim();
    if (name.isEmpty) return;

    emit(const NameSaving());

    try {
      await _session.updateName(name);
      if (isClosed) return;
      emit(const NameSaved());
    } on AuthFailure catch (failure) {
      if (isClosed) return;
      emit(NameFailed(failure));
    }
  }
}
