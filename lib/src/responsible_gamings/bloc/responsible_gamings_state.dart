part of 'responsible_gamings_bloc.dart';

enum ResponsibleGamingsStatus { initial, loading, loaded, failure }

class ResponsibleGamingsState extends Equatable {
  const ResponsibleGamingsState({
    this.status = ResponsibleGamingsStatus.initial,
    this.gamingsInfo,
    this.message = '',
  });

  final ResponsibleGamingsStatus status;
  final ResponsibleGamingsModel? gamingsInfo;
  final String message;

  static const initial = ResponsibleGamingsState();

  ResponsibleGamingsState copyWith({
    ResponsibleGamingsStatus Function()? status,
    ResponsibleGamingsModel? Function()? gamingsInfo,
    String Function()? message,
  }) {
    return ResponsibleGamingsState(
      status: status != null ? status() : this.status,
      gamingsInfo: gamingsInfo != null ? gamingsInfo() : this.gamingsInfo,
      message: message != null ? message() : this.message,
    );
  }

  @override
  List<Object?> get props => [status, gamingsInfo, message];
}
