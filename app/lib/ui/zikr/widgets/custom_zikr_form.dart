import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/validation.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../../core/widgets/vasl_backdrop.dart';
import '../view_models/zikr_picker_view_model.dart';

/// Pops with the saved zikr.
class CustomZikrForm extends ConsumerStatefulWidget {
  const CustomZikrForm({super.key});

  @override
  ConsumerState<CustomZikrForm> createState() => _CustomZikrFormState();
}

class _CustomZikrFormState extends ConsumerState<CustomZikrForm> {
  final _form = GlobalKey<FormState>();
  final _phrase = TextEditingController();
  final _arabic = TextEditingController();
  final _target = TextEditingController();
  bool _saving = false;
  bool _failed = false;

  /// After the first try the errors say what the hints said.
  bool _tried = false;

  @override
  void dispose() {
    _phrase.dispose();
    _arabic.dispose();
    _target.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_form.currentState!.validate()) {
      setState(() => _tried = true);
      return;
    }
    setState(() {
      _saving = true;
      _failed = false;
    });
    final saved = await ref
        .read(zikrPickerProvider.notifier)
        .save(_phrase.text, _target.text, arabic: _arabic.text);
    if (!mounted) return;
    if (saved != null) {
      Navigator.of(context).pop(saved);
      return;
    }
    setState(() {
      _saving = false;
      _failed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = VaslColors.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.customZikr)),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: VaslBackdrop(
                style: VaslBackdropStyle.ring,
                child: Form(
                  key: _form,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(VaslSpace.screenEdge),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Labeled(
                          label: l10n.phrase,
                          child: TextFormField(
                            key: const Key('custom-phrase'),
                            controller: _phrase,
                            minLines: 3,
                            maxLines: 6,
                            decoration: InputDecoration(
                              hintText: _tried ? null : l10n.phraseRequired,
                            ),
                            validator: (value) =>
                                validatePhrase(value ?? '') == null
                                ? null
                                : l10n.phraseRequired,
                          ),
                        ),
                        const SizedBox(height: VaslSpace.s24),
                        _Labeled(
                          label: l10n.arabicName,
                          child: TextFormField(
                            key: const Key('custom-arabic'),
                            controller: _arabic,
                            textDirection: TextDirection.rtl,
                            style: arabicStyle(context),
                            maxLines: 2,
                            minLines: 1,
                            textInputAction: TextInputAction.next,
                          ),
                        ),
                        const SizedBox(height: VaslSpace.s24),
                        _Labeled(
                          label: l10n.target,
                          child: TextFormField(
                            key: const Key('custom-target'),
                            controller: _target,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(
                              hintText: _tried ? null : l10n.targetRange,
                            ),
                            validator: (value) =>
                                validateTarget(value ?? '') == null
                                ? null
                                : l10n.targetRange,
                            onFieldSubmitted: (_) => unawaited(_save()),
                          ),
                        ),
                        if (_failed) ...[
                          const SizedBox(height: VaslSpace.s24),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              l10n.saveFailed,
                              style: text.bodyLarge?.copyWith(
                                color: colors.error,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: VaslSpace.screenEdge,
                vertical: VaslSpace.s16,
              ),
              child: FilledButton(
                key: const Key('custom-save'),
                onPressed: _saving ? null : () => unawaited(_save()),
                child: Text(l10n.save),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A field under its label; a screen reader reads them together.
class _Labeled extends StatelessWidget {
  const _Labeled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: VaslSpace.s8),
          child,
        ],
      ),
    );
  }
}
