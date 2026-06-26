part of 'responsible_gamings_bloc.dart';

abstract class ResponsibleGamingsEvent extends Equatable {
  const ResponsibleGamingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadResponsibleGamings extends ResponsibleGamingsEvent {
  const LoadResponsibleGamings();
}
