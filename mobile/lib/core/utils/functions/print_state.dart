import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void printState(dynamic data) {
  if (kDebugMode) {
    log(data.toString());
  }
}

Future<Either<String, T>> logApi<T>(
  String name,
  Future<Either<String, T>> Function() run, {
  Object? params,
}) async {
  printState('API ▶ $name params=$params');
  try {
    final result = await run();
    result.fold(
      (err) => printState('API ◀ $name FAIL $err'),
      (ok) => printState('API ◀ $name OK $ok'),
    );
    return result;
  } catch (e, st) {
    printState('API ✖ $name $e');
    printState(st);
    return const Left('error_generic');
  }
}

Future<T?> logApiRaw<T>(
  String name,
  Future<T> Function() run, {
  Object? params,
}) async {
  printState('API ▶ $name params=$params');
  try {
    final result = await run();
    printState('API ◀ $name OK $result');
    return result;
  } catch (e, st) {
    printState('API ✖ $name $e');
    printState(st);
    return null;
  }
}

class AppBlocObserver extends BlocObserver {
  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    printState('EVENT ${bloc.runtimeType} $event');
    super.onEvent(bloc, event);
  }

  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    printState(
      'TRANSITION ${bloc.runtimeType} ${transition.event} → ${transition.nextState.runtimeType}',
    );
    super.onTransition(bloc, transition);
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    printState('BLOC ERROR ${bloc.runtimeType} $error');
    printState(stackTrace);
    super.onError(bloc, error, stackTrace);
  }
}
