import 'package:bloc/bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tesys21_demo/app/observer/observer.dart';

class _CounterCubit extends Cubit<int> {
  _CounterCubit() : super(0);

  void increment() => emit(state + 1);

  void fail(Object error, StackTrace stackTrace) => addError(error, stackTrace);
}

sealed class _CounterEvent {}

final class _Incremented extends _CounterEvent {}

class _CounterBloc extends Bloc<_CounterEvent, int> {
  _CounterBloc() : super(0) {
    on<_Incremented>((event, emit) => emit(state + 1));
  }
}

void main() {
  group('AppBlocObserver', () {
    late BlocObserver previousObserver;

    setUp(() {
      previousObserver = Bloc.observer;
      Bloc.observer = const AppBlocObserver();
    });

    tearDown(() => Bloc.observer = previousObserver);

    test('observes a cubit through its whole lifecycle', () {
      final cubit = _CounterCubit();

      expect(cubit.increment, returnsNormally);
      expect(cubit.state, 1);
      expect(cubit.close, returnsNormally);
    });

    test('observes a bloc transition', () async {
      final bloc = _CounterBloc()..add(_Incremented());

      await expectLater(bloc.stream, emits(1));
      await bloc.close();
    });

    test('reports errors added by a cubit without rethrowing', () {
      final cubit = _CounterCubit();
      addTearDown(cubit.close);

      expect(
        () => cubit.fail(Exception('boom'), StackTrace.current),
        returnsNormally,
      );
    });

    test('is const-constructible so it can be a compile-time singleton', () {
      expect(const AppBlocObserver(), same(const AppBlocObserver()));
    });
  });
}
