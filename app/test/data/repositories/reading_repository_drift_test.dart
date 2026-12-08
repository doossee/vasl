import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/database/app_database.dart';
import 'package:vasl/data/repositories/reading_repository.dart';
import 'package:vasl/domain/models/reading_book.dart';

import 'reading_repository_contract.dart';

void main() {
  late File file;
  AppDatabase? database;
  ProviderContainer? container;

  ReadingRepository openRepository() {
    final opened = AppDatabase(NativeDatabase(file));
    database = opened;
    final providers = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(opened)],
    );
    container = providers;
    return providers.read(readingRepositoryProvider);
  }

  Future<void> closeRepository() async {
    container?.dispose();
    container = null;
    await database?.close();
    database = null;
  }

  setUp(() async {
    final folder = await Directory.systemTemp.createTemp('vasl_reading_');
    addTearDown(() async {
      await closeRepository();
      await folder.delete(recursive: true);
    });
    file = File.fromUri(folder.uri.resolve('reading.sqlite'));
  });

  readingRepositoryContract(openRepository);

  test('reopen retains the same fiction book corrected to page 96', () async {
    final first = openRepository();
    final created = await first.create(example);
    await first.setCategory(created.id, ReadingCategory.fiction);
    await first.correctPage(created.id, 100);
    await first.correctPage(created.id, 96);
    await closeRepository();

    final reopened = openRepository();
    final saved = (await reopened.listBooks()).single;

    expect(saved.id, created.id);
    expect(saved.draft.title, 'Example');
    expect(saved.draft.totalPages, 100);
    expect(saved.draft.category, ReadingCategory.fiction);
    expect(saved.currentPage, 96);
    expect(saved.isComplete, isFalse);
  });
}
