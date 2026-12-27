import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/load_status.dart';

/// Состояние одного блока «Сегодня»: свой скелетон, своя ошибка (MOB-7.2).
class TodayBlockState<T> extends Equatable {
  const TodayBlockState({
    this.status = LoadStatus.loading,
    this.data,
    this.failure,
  });

  final LoadStatus status;

  /// Последние загруженные данные; при обновлении остаются до ответа.
  final T? data;
  final Exception? failure;

  /// Скелетон — только при первой загрузке и «Повторить»: обновление уже
  /// загруженного блока идёт молча, даже если показывать в нём нечего.
  TodayBlockState<T> loading() => status == LoadStatus.loaded
      ? this
      : TodayBlockState<T>(status: LoadStatus.loading, data: data);

  TodayBlockState<T> loaded(T value) =>
      TodayBlockState<T>(status: LoadStatus.loaded, data: value);

  TodayBlockState<T> failed(Exception error) =>
      TodayBlockState<T>(status: LoadStatus.failure, data: data, failure: error);

  @override
  List<Object?> get props => [status, data, failure];
}
