import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  @override
  ZikrState build() => const ZikrState();

  Future<void> restore() async => throw UnimplementedError();

  Future<void> start(ZikrSequence s) async => throw UnimplementedError();

  void tap(ZikrSource source) => throw UnimplementedError();

  Future<void> undo() async => throw UnimplementedError();

  Future<void> finish() async => throw UnimplementedError();

  Future<void> idle() async => throw UnimplementedError();
}
