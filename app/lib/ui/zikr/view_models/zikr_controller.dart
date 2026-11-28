import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/zikr_repository.dart';
import 'package:vasl/data/services/haptics.dart';
import 'package:vasl/domain/catalog/zikr_catalog.dart';
import 'package:vasl/domain/models/zikr.dart';
import 'package:vasl/domain/models/zikr_progress.dart';

class ZikrState {
  const ZikrState({
    this.sequence,
    this.progress,
    this.source = ZikrSource.screen,
    this.saveFailed = false,
  });

  final ZikrSequence? sequence;
  final ZikrProgress? progress;
  final ZikrSource source;
  final bool saveFailed;

  @override
  bool operator ==(Object other) =>
      other is ZikrState &&
      other.sequence == sequence &&
      other.progress == progress &&
      other.source == source &&
      other.saveFailed == saveFailed;

  @override
  int get hashCode => Object.hash(sequence, progress, source, saveFailed);
}

final zikrControllerProvider = NotifierProvider<ZikrController, ZikrState>(
  ZikrController.new,
);

class ZikrController extends Notifier<ZikrState> {
  late ZikrRepository _repository;
  late ZikrHaptics _haptics;
  late DateTime Function() _clock;

  Future<void> _queue = Future<void>.value();
  int _pendingOperations = 0;
  bool _showSavedProgress = false;
  ZikrState _saved = const ZikrState();
  int? _sessionId;
  bool _ended = false;

  @override
  ZikrState build() {
    _repository = ref.read(zikrRepositoryProvider);
    _haptics = ref.read(hapticsProvider);
    _clock = ref.read(clockProvider);
    return _saved;
  }

  Future<void> restore() => _enqueue(() async {
    var row = await _repository.openSession();
    while (row != null &&
        !isSequenceVisible(row.sequence, showDrafts: showDrafts)) {
      // Closing a draft keeps its taps in history and out of the picker.
      _clear();
      await _repository.endSession(row.id, _clock());
      row = await _repository.openSession();
    }
    if (row == null) {
      _clear();
      return;
    }
    _adoptSession(row, ZikrSource.screen);
    if (_saved.progress!.isComplete) {
      // The process may have exited between writing the last tap and closing the round.
      await _endCurrent(_clock());
      _clear();
    }
  });

  Future<void> start(ZikrSequence s) {
    final now = _clock();
    return _enqueue(() async {
      if (_saved.sequence == s && _saved.progress?.isComplete == false) return;
      final initial = _progressState(s, 0, ZikrSource.screen);
      await _endCurrent(now);
      _clear();
      await _begin(initial, now);
    });
  }

  void tap(ZikrSource source) {
    final now = _clock();
    final current = state;
    final sequence = current.sequence;
    unawaited(_enqueue(() => _saveTap(now, source), isTap: true));
    if (!_showSavedProgress && sequence != null) {
      state = _progressState(sequence, _nextTotal(current.progress!), source);
    }
  }

  Future<void> undo() => _enqueue(() async {
    final progress = _saved.progress;
    final sessionId = _sessionId;
    if (sessionId == null || progress == null || progress.total == 0) return;

    if (await _repository.undoLastTap(sessionId)) {
      _ended = false;
      _saved = _progressState(
        _saved.sequence!,
        progress.total - 1,
        _saved.source,
      );
    }
  });

  Future<void> finish() {
    final now = _clock();
    return _enqueue(() async {
      await _endCurrent(now);
      _clear();
    });
  }

  Future<void> idle() async {
    while (_pendingOperations != 0) {
      await _queue;
    }
  }

  Future<void> _enqueue(
    Future<void> Function() operation, {
    bool isTap = false,
  }) {
    // Keep ordered commands and writes on one queue. A tap burst can stay
    // optimistic until an ordered command or a rollback needs saved progress.
    if (!isTap) _showSavedProgress = true;
    _pendingOperations++;
    _queue = _queue.then((_) async {
      try {
        await operation();
      } catch (_) {
        _showSavedProgress = true;
        _saved = ZikrState(
          sequence: _saved.sequence,
          progress: _saved.progress,
          source: _saved.source,
          saveFailed: true,
        );
      } finally {
        final queueDrained = --_pendingOperations == 0;
        final publishSaved = _showSavedProgress || queueDrained;
        if (queueDrained) _showSavedProgress = false;
        if (ref.mounted && publishSaved) state = _saved;
      }
    });
    return _queue;
  }

  Future<void> _saveTap(DateTime at, ZikrSource source) async {
    final sequence = _saved.sequence;
    final progress = _saved.progress;
    if (sequence == null || progress == null) return;

    final total = _nextTotal(progress);
    final event = eventForTap(sequence.targets, total);
    if (progress.isComplete) {
      await _endCurrent(at);
      final round = await _repository.startSessionWithTap(sequence, at, source);
      _adoptSession(round, source);
    } else {
      await _repository.addTap(_sessionId!, at, source);
      _saved = _progressState(sequence, total, source);
    }

    switch (event) {
      case ZikrTapEvent.counted:
        _haptics.tap();
      case ZikrTapEvent.stageDone:
        _haptics.stageDone();
      case ZikrTapEvent.sequenceDone:
        _haptics.sequenceDone();
        await _endCurrent(at);
    }
  }

  Future<void> _begin(ZikrState initial, DateTime at) async {
    final row = await _repository.startSession(initial.sequence!, at);
    _adoptSession(row, initial.source);
  }

  void _adoptSession(ZikrSessionRow row, ZikrSource source) {
    _sessionId = row.id;
    _ended = row.endedAt != null;
    _saved = _progressState(row.sequence, row.total, source);
  }

  Future<void> _endCurrent(DateTime at) async {
    final sessionId = _sessionId;
    if (sessionId == null || _ended) return;
    await _repository.endSession(sessionId, at);
    _ended = true;
  }

  void _clear() {
    _sessionId = null;
    _ended = false;
    _saved = const ZikrState();
  }

  int _nextTotal(ZikrProgress progress) =>
      progress.isComplete ? 1 : progress.total + 1;

  ZikrState _progressState(
    ZikrSequence sequence,
    int total,
    ZikrSource source,
  ) => ZikrState(
    sequence: sequence,
    progress: progressFor(sequence.targets, total),
    source: source,
  );
}
