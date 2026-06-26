part of 'suggestion_bloc.dart';

abstract class SuggestionEvent extends Equatable {
  const SuggestionEvent();

  @override
  List<Object?> get props => [];
}

class SubmitSuggestion extends SuggestionEvent {
  const SubmitSuggestion({required this.suggestionText});
  final String suggestionText;

  @override
  List<Object?> get props => [suggestionText];
}
