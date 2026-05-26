import 'package:flutter_test/flutter_test.dart';
import 'package:remote_control/core/result.dart';

void main() {
  group('Result', () {
    group('Success', () {
      test('isSuccess is true', () {
        const result = Success<int>(42);
        expect(result.isSuccess, isTrue);
        expect(result.isFailure, isFalse);
      });

      test('holds the value', () {
        const result = Success<String>('hello');
        expect(result.value, equals('hello'));
      });

      test('when() calls success branch', () {
        const result = Success<int>(10);
        final output = result.when(
          success: (v) => 'got $v',
          failure: (_) => 'fail',
        );
        expect(output, equals('got 10'));
      });
    });

    group('Failure', () {
      test('isFailure is true', () {
        const result = Failure<int>('something went wrong');
        expect(result.isFailure, isTrue);
        expect(result.isSuccess, isFalse);
      });

      test('holds the message', () {
        const result = Failure<String>('network error');
        expect(result.message, equals('network error'));
      });

      test('when() calls failure branch', () {
        const result = Failure<int>('oops');
        final output = result.when(
          success: (_) => 'ok',
          failure: (msg) => 'error: $msg',
        );
        expect(output, equals('error: oops'));
      });
    });

    group('VoidResult / voidSuccess', () {
      test('voidSuccess is a Success<void>', () {
        expect(voidSuccess, isA<Success<void>>());
        expect(voidSuccess.isSuccess, isTrue);
      });

      test('VoidResult failure carries message', () {
        const VoidResult result = Failure('disk full');
        expect(result.isFailure, isTrue);
        result.when(
          success: (_) => fail('should not reach success'),
          failure: (msg) => expect(msg, equals('disk full')),
        );
      });
    });
  });
}
