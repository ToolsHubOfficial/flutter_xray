import 'dart:async';
import 'dart:collection';

/// FIFO semaphore for asynchronous work. With one permit it is a mutex.
class AsyncSemaphore {
  AsyncSemaphore(this._free) : assert(_free > 0);

  int _free;
  final Queue<Completer<void>> _waiters = Queue();

  Future<T> run<T>(Future<T> Function() action) async {
    if (_free > 0) {
      _free--;
    } else {
      final waiter = Completer<void>();
      _waiters.add(waiter);
      await waiter.future;
    }
    try {
      return await action();
    } finally {
      // Hand the permit directly to the next waiter so nobody can jump ahead.
      if (_waiters.isEmpty) {
        _free++;
      } else {
        _waiters.removeFirst().complete();
      }
    }
  }
}
