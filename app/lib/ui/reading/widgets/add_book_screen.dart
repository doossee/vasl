import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/reading_book.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../../core/widgets/vasl_backdrop.dart';
import '../../core/widgets/vasl_card.dart';
import '../view_models/reading_journal_view_model.dart';
import 'reading_book_labels.dart';

class AddBookScreen extends ConsumerStatefulWidget {
  const AddBookScreen({super.key});

  @override
  ConsumerState<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends ConsumerState<AddBookScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _pages = TextEditingController();
  ReadingCategory _category = ReadingCategory.general;
  bool _saving = false;
  bool _failed = false;
  bool _tried = false;

  @override
  void dispose() {
    _title.dispose();
    _pages.dispose();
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
    try {
      await ref
          .read(readingJournalProvider.notifier)
          .addBook(
            ReadingBookDraft(
              title: _title.text.trim(),
              totalPages: int.parse(_pages.text.trim()),
              category: _category,
            ),
          );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = VaslColors.of(context);

    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.readingAddBook)),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: VaslBackdrop(
                  style: VaslBackdropStyle.horizon,
                  child: Form(
                    key: _form,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(VaslSpace.screenEdge),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Labeled(
                            label: l10n.readingBookTitle,
                            child: TextFormField(
                              key: const Key('book-title'),
                              controller: _title,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                hintText: _tried
                                    ? null
                                    : l10n.readingTitleRequired,
                              ),
                              validator: (value) => (value ?? '').trim().isEmpty
                                  ? l10n.readingTitleRequired
                                  : null,
                            ),
                          ),
                          const SizedBox(height: VaslSpace.s24),
                          _Labeled(
                            label: l10n.readingTotalPages,
                            child: TextFormField(
                              key: const Key('book-pages'),
                              controller: _pages,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.done,
                              decoration: InputDecoration(
                                hintText: _tried
                                    ? null
                                    : l10n.readingPagesInvalid,
                              ),
                              validator: (value) {
                                final pages = int.tryParse(
                                  (value ?? '').trim(),
                                );
                                return pages == null || pages < 1
                                    ? l10n.readingPagesInvalid
                                    : null;
                              },
                              onFieldSubmitted: (_) => unawaited(_save()),
                            ),
                          ),
                          const SizedBox(height: VaslSpace.s24),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  l10n.readingCategory,
                                  style: text.titleMedium,
                                ),
                              ),
                              const SizedBox(height: VaslSpace.s8),
                              VaslCard(
                                child: Column(
                                  children: [
                                    for (final (index, category)
                                        in ReadingCategory.values.indexed) ...[
                                      if (index > 0)
                                        const Divider(
                                          height: VaslSize.hairline,
                                          indent: VaslSpace.s16,
                                          endIndent: VaslSpace.s16,
                                        ),
                                      _CategoryChoice(
                                        choiceKey: Key(
                                          'book-category-${category.name}',
                                        ),
                                        label: readingCategoryLabel(
                                          l10n,
                                          category,
                                        ),
                                        selected: _category == category,
                                        onTap: _saving
                                            ? null
                                            : () => setState(
                                                () => _category = category,
                                              ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (_failed) ...[
                            const SizedBox(height: VaslSpace.s24),
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                l10n.readingSaveFailed,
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
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('book-cancel'),
                        onPressed: _saving
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: Text(l10n.cancel),
                      ),
                    ),
                    const SizedBox(width: VaslSpace.s12),
                    Expanded(
                      child: FilledButton(
                        key: const Key('book-save'),
                        onPressed: _saving ? null : () => unawaited(_save()),
                        child: Text(l10n.save),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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

class _CategoryChoice extends StatelessWidget {
  const _CategoryChoice({
    required this.choiceKey,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Key choiceKey;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = VaslColors.of(context);
    return Semantics(
      key: choiceKey,
      container: true,
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: VaslSpace.s16),
        selected: selected,
        selectedColor: colors.text,
        selectedTileColor: colors.accent.withValues(alpha: VaslTint.selected),
        title: Text(label),
        trailing: ExcludeSemantics(
          child: Icon(
            selected
                ? Icons.check_circle_outlined
                : Icons.radio_button_unchecked_outlined,
            color: selected ? colors.accent : colors.muted,
            size: VaslSize.icon,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
