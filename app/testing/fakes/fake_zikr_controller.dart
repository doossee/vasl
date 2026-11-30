import 'package:vasl/domain/models/zikr.dart';
import 'package:vasl/domain/models/zikr_progress.dart';
import 'package:vasl/ui/zikr/view_models/zikr_controller.dart';

class FakeZikrController extends ZikrController {
  FakeZikrController({this.initialState = const ZikrState()});

  final ZikrState initialState;

  @override
  ZikrState build() => initialState;

  @override
  Future<void> restore() async {
    state = initialState;
  }

  @override
  Future<void> start(ZikrSequence s) async {
    if (state.sequence == s && state.progress?.isComplete == false) return;
    state = ZikrState(sequence: s, progress: progressFor(s.targets, 0));
  }

  @override
  void tap(ZikrSource source) {
    final sequence = state.sequence;
    final progress = state.progress;
    if (sequence == null || progress == null) return;
    final total = progress.isComplete ? 1 : progress.total + 1;
    state = ZikrState(
      sequence: sequence,
      progress: progressFor(sequence.targets, total),
      source: source,
    );
  }

  @override
  Future<void> undo() async {
    final sequence = state.sequence;
    final progress = state.progress;
    if (sequence == null || progress == null || progress.total == 0) return;
    state = ZikrState(
      sequence: sequence,
      progress: progressFor(sequence.targets, progress.total - 1),
      source: state.source,
    );
  }

  @override
  Future<void> finish() async {
    state = const ZikrState();
  }

  @override
  Future<void> idle() async {}
}
