part of 'language_bloc.dart';

class LanguageState extends Equatable {
  const LanguageState({this.status = RequestStatus.init, this.code = 'ar'});
  final RequestStatus status;
  final String code;
  LanguageState copyWith({RequestStatus? status, String? code}) {
    return LanguageState(status: status ?? this.status, code: code ?? this.code);
  }
  @override
  List<Object?> get props => [status, code];
}
