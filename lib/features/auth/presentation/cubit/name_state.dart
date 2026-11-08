import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/auth/domain/failures/auth_failure.dart';

sealed class NameState extends Equatable {
  const NameState();

  @override
  List<Object?> get props => [];
}

class NameInitial extends NameState {
  const NameInitial();
}

class NameSaving extends NameState {
  const NameSaving();
}

/// Имя записано на сервере, профиль в сессии обновлён.
class NameSaved extends NameState {
  const NameSaved();
}

class NameFailed extends NameState {
  const NameFailed(this.failure);

  final AuthFailure failure;

  @override
  List<Object?> get props => [failure];
}
