part of 'suggestion_bloc.dart';

enum SuggestionStatus { initial, loading, success, failure }

class SuggestionState extends Equatable {
  const SuggestionState({
    this.status = SuggestionStatus.initial,
    this.suggestionResult,
    this.message = '',
  });

  final SuggestionStatus status;
  final SuggestionModel? suggestionResult;
  final String message;

  static const initial = SuggestionState();

  SuggestionState copyWith({
    SuggestionStatus Function()? status,
    SuggestionModel? Function()? suggestionResult,
    String Function()? message,
  }) {
    return SuggestionState(
      status: status != null ? status() : this.status,
      suggestionResult: suggestionResult != null
          ? suggestionResult()
          : this.suggestionResult,
      message: message != null ? message() : this.message,
    );
  }

  @override
  List<Object?> get props => [status, suggestionResult, message];
}
