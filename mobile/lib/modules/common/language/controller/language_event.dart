part of 'language_bloc.dart';

abstract class LanguageEvent extends Equatable {
  const LanguageEvent();
  @override
  List<Object?> get props => [];
}

class LanguageSelected extends LanguageEvent {
  const LanguageSelected(this.code);
  final String code;
  @override
  List<Object?> get props => [code];
}
