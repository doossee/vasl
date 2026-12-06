import '../../../testing/fakes/fake_prayer_location_repository.dart';
import 'prayer_location_repository_contract.dart';

void main() {
  runPrayerLocationRepositoryContract(({required access, deviceAt}) async {
    return FakePrayerLocationRepository(
      cities: [tashkent, samarkand],
      access: access,
      devicePosition: deviceAt == null
          ? null
          : (latitude: deviceAt.latitude, longitude: deviceAt.longitude),
    );
  });
}
