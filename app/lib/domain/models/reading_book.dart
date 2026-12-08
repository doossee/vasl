enum ReadingCategory { islamic, general, fiction }

enum ReadingIncrement {
  one(1),
  five(5),
  ten(10);

  const ReadingIncrement(this.pages);

  final int pages;
}

class ReadingBookDraft {
  const ReadingBookDraft({
    required this.title,
    required this.totalPages,
    required this.category,
  });

  final String title;
  final int totalPages;
  final ReadingCategory category;

  void validate() {
    if (title.trim().isEmpty) {
      throw ArgumentError.value(title, 'title', 'A title is required');
    }
    if (totalPages < 1) {
      throw ArgumentError.value(totalPages, 'totalPages', 'Must be positive');
    }
  }

  ReadingBookDraft withCategory(ReadingCategory category) => ReadingBookDraft(
    title: title,
    totalPages: totalPages,
    category: category,
  );
}

class ReadingBook {
  const ReadingBook({
    required this.id,
    required this.draft,
    required this.currentPage,
  });

  final int id;
  final ReadingBookDraft draft;
  final int currentPage;

  double get progressPercentage => currentPage / draft.totalPages * 100;
  bool get isComplete => currentPage == draft.totalPages;

  int pageAfter(ReadingIncrement increment) {
    final remaining = draft.totalPages - currentPage;
    return increment.pages >= remaining
        ? draft.totalPages
        : currentPage + increment.pages;
  }

  void validatePage(int page) {
    RangeError.checkValueInInterval(page, 0, draft.totalPages, 'page');
  }
}
