import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/reading_book.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../../core/widgets/vasl_backdrop.dart';
import '../view_models/book_progress_view_model.dart';
import 'reading_book_labels.dart';

class BookProgressScreen extends ConsumerStatefulWidget {
  const BookProgressScreen({super.key, required this.bookId});

  final int bookId;

  @override
  ConsumerState<BookProgressScreen> createState() => _BookProgressScreenState();
}

class _BookProgressScreenState extends ConsumerState<BookProgressScreen> {
  final _form = GlobalKey<FormState>();
  final _page = TextEditingController();
  bool _saving = false;
  bool _saveFailed = false;
  bool _tried = false;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  BookProgressViewModel get _viewModel =>
      ref.read(bookProgressProvider(widget.bookId).notifier);

  Future<void> _advance(ReadingIncrement increment) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await _viewModel.advance(increment);
    } catch (_) {
      if (mounted) setState(() => _saveFailed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _correct(int totalPages) async {
    if (_saving) return;
    if (!_form.currentState!.validate()) {
      setState(() => _tried = true);
      return;
    }
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await _viewModel.correct(int.parse(_page.text.trim()));
      if (mounted) _page.clear();
    } catch (_) {
      if (mounted) setState(() => _saveFailed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(bookProgressProvider(widget.bookId));
    final book = state.asData?.value;

    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(book?.draft.title ?? l10n.readingJournalTitle),
        ),
        body: SafeArea(
          child: VaslBackdrop(
            style: VaslBackdropStyle.horizon,
            child: state.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => _LoadError(
                onRetry: () =>
                    ref.invalidate(bookProgressProvider(widget.bookId)),
              ),
              data: _buildBook,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBook(ReadingBook book) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = VaslColors.of(context);
    final total = book.draft.totalPages;
    final percent = book.progressPercentage.round();
    final complete = book.isComplete;
    final disabled = _saving || complete;

    return Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(VaslSpace.screenEdge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              readingCategoryLabel(l10n, book.draft.category),
              style: text.bodyMedium?.copyWith(color: colors.muted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: VaslSpace.s24),
            Semantics(
              key: const Key('reading-progress-summary'),
              container: true,
              label: l10n.readingProgressSpoken(
                book.currentPage,
                total,
                percent,
              ),
              excludeSemantics: true,
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      l10n.readingProgressPercent(percent),
                      style: text.displayLarge,
                    ),
                  ),
                  const SizedBox(height: VaslSpace.s8),
                  Text(
                    l10n.readingPageOfTotal(book.currentPage, total),
                    style: text.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  if (complete) ...[
                    const SizedBox(height: VaslSpace.s8),
                    Text(
                      l10n.readingCompleted,
                      style: text.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: VaslSpace.s16),
            LinearProgressIndicator(
              key: const Key('reading-progress-bar'),
              value: total == 0 ? 0 : book.currentPage / total,
            ),
            const SizedBox(height: VaslSpace.s24),
            Row(
              children: [
                for (final (index, increment)
                    in ReadingIncrement.values.indexed) ...[
                  if (index > 0) const SizedBox(width: VaslSpace.s8),
                  Expanded(
                    child: FilledButton(
                      key: Key('reading-advance-${increment.pages}'),
                      onPressed: disabled
                          ? null
                          : () => unawaited(_advance(increment)),
                      child: Text(
                        l10n.readingAdvancePages(increment.pages),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: VaslSpace.sectionGap),
            MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.readingCorrectPage, style: text.titleMedium),
                  const SizedBox(height: VaslSpace.s8),
                  TextFormField(
                    key: const Key('reading-correct-page'),
                    controller: _page,
                    enabled: !_saving,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      hintText: _tried
                          ? null
                          : l10n.readingCorrectionInvalid(total),
                    ),
                    validator: (value) {
                      final page = int.tryParse((value ?? '').trim());
                      return page == null || page < 0 || page > total
                          ? l10n.readingCorrectionInvalid(total)
                          : null;
                    },
                    onFieldSubmitted: (_) => unawaited(_correct(total)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: VaslSpace.s12),
            OutlinedButton(
              key: const Key('reading-correct-save'),
              onPressed: _saving ? null : () => unawaited(_correct(total)),
              child: Text(l10n.readingCorrectSave, textAlign: TextAlign.center),
            ),
            if (_saveFailed) ...[
              const SizedBox(height: VaslSpace.s16),
              Semantics(
                liveRegion: true,
                child: Text(
                  l10n.readingProgressSaveFailed,
                  style: text.bodyLarge?.copyWith(color: colors.error),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(VaslSpace.screenEdge),
      children: [
        Semantics(liveRegion: true, child: Text(l10n.readingProgressLoadError)),
        const SizedBox(height: VaslSpace.s8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton(
            key: const Key('reading-progress-retry'),
            onPressed: onRetry,
            child: Text(l10n.habitCalendarRetry),
          ),
        ),
      ],
    );
  }
}
