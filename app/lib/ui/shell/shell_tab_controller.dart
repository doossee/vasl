import 'package:flutter_riverpod/flutter_riverpod.dart';

final selectedShellTabProvider = NotifierProvider<SelectedShellTab, int>(
  SelectedShellTab.new,
);

class SelectedShellTab extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) {
    if (index < 0) return;
    state = index;
  }
}
