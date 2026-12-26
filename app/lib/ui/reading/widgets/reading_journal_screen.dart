import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/reading_book.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../../core/widgets/vasl_backdrop.dart';
import '../view_models/reading_journal_view_model.dart';
import 'add_book_screen.dart';
import 'book_progress_screen.dart';
import 'reading_book_labels.dart';

class ReadingJournalScreen extends ConsumerWidget {
  const ReadingJournalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final books = ref.watch(readingJournalProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.readingJournalTitle)),
      body: SafeArea(
        child: VaslBackdrop(
          style: VaslBackdropStyle.horizon,
          child: books.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => _LoadError(
              onRetry: () => ref.invalidate(readingJournalProvider),
            ),
            data: (items) => items.isEmpty
                ? _EmptyJournal(onAdd: () => _openForm(context))
                : _BookList(books: items, onAdd: () => _openForm(context)),
          ),
        ),
      ),
    );
  }

  Future<void> _openForm(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const AddBookScreen()));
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
        Semantics(liveRegion: true, child: Text(l10n.readingLoadError)),
        const SizedBox(height: VaslSpace.s8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton(
            key: const Key('reading-retry'),
            onPressed: onRetry,
            child: Text(l10n.habitCalendarRetry),
          ),
        ),
      ],
    );
  }
}

class _EmptyJournal extends StatelessWidget {
  const _EmptyJournal({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.all(VaslSpace.screenEdge),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.maxHeight - VaslSpace.screenEdge * 2,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.readingEmptyTitle,
                style: theme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: VaslSpace.s12),
              Text(
                l10n.readingEmptyBody,
                style: theme.bodyLarge?.copyWith(
                  color: VaslColors.of(context).muted,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: VaslSpace.s24),
              FilledButton.icon(
                key: const Key('reading-add-book'),
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: Text(l10n.readingAddBook, textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookList extends StatelessWidget {
  const _BookList({required this.books, required this.onAdd});

  final List<ReadingBook> books;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final colors = VaslColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(
              vertical: VaslSpace.s16,
              horizontal: VaslSpace.screenEdge,
            ),
            itemCount: books.length,
            separatorBuilder: (_, _) =>
                const Divider(height: VaslSize.hairline),
            itemBuilder: (context, index) {
              final book = books[index];
              return ListTile(
                key: Key('reading-book-${book.id}'),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: VaslSpace.s8,
                ),
                leading: const Icon(Icons.menu_book_outlined),
                trailing: const Icon(Icons.chevron_right),
                title: Text(book.draft.title, style: theme.titleMedium),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      readingCategoryLabel(l10n, book.draft.category),
                      style: theme.bodyMedium,
                    ),
                    Text(
                      l10n.readingPagesValue(book.draft.totalPages),
                      style: theme.bodyMedium?.copyWith(color: colors.muted),
                    ),
                    Text(
                      book.isComplete
                          ? l10n.readingCompleted
                          : l10n.readingPageOfTotal(
                              book.currentPage,
                              book.draft.totalPages,
                            ),
                      style: theme.bodyMedium?.copyWith(color: colors.muted),
                    ),
                  ],
                ),
                onTap: () => unawaited(
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BookProgressScreen(bookId: book.id),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: VaslSpace.screenEdge,
            vertical: VaslSpace.s16,
          ),
          child: FilledButton.icon(
            key: const Key('reading-add-book'),
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: Text(l10n.readingAddBook, textAlign: TextAlign.center),
          ),
        ),
      ],
    );
  }
}
