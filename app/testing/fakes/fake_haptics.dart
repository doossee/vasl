import 'package:vasl/data/services/haptics.dart';
import 'package:vasl/domain/models/zikr.dart';

class FakeHaptics implements ZikrHaptics {
  final events = <ZikrTapEvent>[];

  @override
  void tap() => events.add(ZikrTapEvent.counted);

  @override
  void stageDone() => events.add(ZikrTapEvent.stageDone);

  @override
  void sequenceDone() => events.add(ZikrTapEvent.sequenceDone);
}
