import '../../../domain/models/reading_book.dart';
import '../../../l10n/app_localizations.dart';

String readingCategoryLabel(AppLocalizations l10n, ReadingCategory category) =>
    switch (category) {
      ReadingCategory.islamic => l10n.readingCategoryIslamic,
      ReadingCategory.general => l10n.readingCategoryGeneral,
      ReadingCategory.fiction => l10n.readingCategoryFiction,
    };
