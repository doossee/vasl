import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/repositories/prayer_location_repository.dart';
import 'package:vasl/domain/models/prayer_city.dart';

const PrayerCity tashkent = (
  id: 1512569,
  name: 'Tashkent',
  countryCode: 'UZ',
  administrativeCode: '13',
  latitude: 41.26465,
  longitude: 69.21627,
  timeZoneId: 'Asia/Tashkent',
);

const PrayerCity samarkand = (
  id: 1216265,
  name: 'Samarkand',
  countryCode: 'UZ',
  administrativeCode: '10',
  latitude: 39.65456,
  longitude: 66.96445,
  timeZoneId: 'Asia/Samarkand',
);

typedef OpenPrayerLocationRepository =
    Future<PrayerLocationRepository> Function({
      required PrayerLocationAccess access,
      PrayerCity? deviceAt,
    });

void runPrayerLocationRepositoryContract(
  OpenPrayerLocationRepository openRepository,
) {
  group('Requirement: Offline city search and selection', () {
    test('manual search and selection work with denied location', () async {
      final repository = await openRepository(
        access: PrayerLocationAccess.denied,
      );

      expect(await repository.searchCities(' TASH '), contains(tashkent));
      expect(await repository.searchCities(' '), isEmpty);
      await repository.selectCity(tashkent.id);

      expect(await repository.loadSelectedCity(), tashkent);
    });

    test('lists the full bundled city list without a query', () async {
      final repository = await openRepository(
        access: PrayerLocationAccess.denied,
      );

      expect(await repository.listCities(), [samarkand, tashkent]);
    });

    test('an invalid city ID leaves the selected city intact', () async {
      final repository = await openRepository(
        access: PrayerLocationAccess.denied,
      );
      await repository.selectCity(tashkent.id);

      await expectLater(repository.selectCity(-1), throwsArgumentError);

      expect(await repository.loadSelectedCity(), tashkent);
    });
  });

  group('Requirement: Foreground location access', () {
    for (final access in [
      PrayerLocationAccess.denied,
      PrayerLocationAccess.deniedPermanently,
      PrayerLocationAccess.disabled,
    ]) {
      test('${access.name} leaves manual selection available', () async {
        final repository = await openRepository(
          access: access,
          deviceAt: samarkand,
        );
        await repository.selectCity(tashkent.id);

        expect(await repository.checkForTravel(), (
          access: access,
          suggestedCity: null,
        ));
        expect(await repository.requestForegroundPermission(), access);
        expect(await repository.searchCities('tash'), contains(tashkent));
        expect(await repository.listCities(), [samarkand, tashkent]);
        expect(await repository.loadSelectedCity(), tashkent);
      });
    }
  });

  group('Requirement: Travel suggestions require confirmation', () {
    test('checking and dismissing a suggestion does not save it', () async {
      final repository = await openRepository(
        access: PrayerLocationAccess.available,
        deviceAt: samarkand,
      );
      await repository.selectCity(tashkent.id);

      expect(await repository.checkForTravel(), (
        access: PrayerLocationAccess.available,
        suggestedCity: samarkand,
      ));

      // Dismissing a suggestion makes no write through the repository.
      expect(await repository.loadSelectedCity(), tashkent);
      await repository.selectCity(samarkand.id);
      expect(await repository.loadSelectedCity(), samarkand);
    });

    test('a first suggestion leaves the selection empty', () async {
      final repository = await openRepository(
        access: PrayerLocationAccess.available,
        deviceAt: tashkent,
      );

      expect((await repository.checkForTravel()).suggestedCity, tashkent);
      expect(await repository.loadSelectedCity(), isNull);
    });

    test('the selected city is not suggested again', () async {
      final repository = await openRepository(
        access: PrayerLocationAccess.available,
        deviceAt: samarkand,
      );
      await repository.selectCity(samarkand.id);

      expect((await repository.checkForTravel()).suggestedCity, isNull);
    });

    test('a missing current fix preserves the selected city', () async {
      final repository = await openRepository(
        access: PrayerLocationAccess.available,
      );
      await repository.selectCity(tashkent.id);

      expect((await repository.checkForTravel()).suggestedCity, isNull);
      expect(await repository.loadSelectedCity(), tashkent);
    });
  });
}
