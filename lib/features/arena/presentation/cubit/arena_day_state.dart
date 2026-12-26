import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard.dart';

/// Комплекс Арены на экране дня (S-11) и в отметке дня (S-14).
sealed class ArenaDayState extends Equatable {
  const ArenaDayState();

  @override
  List<Object?> get props => [];
}

class ArenaDayLoading extends ArenaDayState {
  const ArenaDayLoading();
}

class ArenaDayLoaded extends ArenaDayState {
  const ArenaDayLoaded(this.leaderboard);

  final Leaderboard leaderboard;

  @override
  List<Object?> get props => [leaderboard];
}

/// Рейтинг не получен. Тренировке это не мешает: статуса просто нет, внести
/// результат можно.
class ArenaDayUnavailable extends ArenaDayState {
  const ArenaDayUnavailable();
}
