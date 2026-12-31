import 'package:agri_hire/core/services/indian_location_directory.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundles every state, with localities for every district', () async {
    final directory = IndianLocationDirectory();
    final states = await directory.fetchStates();
    expect(states, hasLength(36));

    var districtCount = 0;
    for (final state in states) {
      final districts = await directory.fetchDistricts(state.code);
      expect(districts, isNotEmpty, reason: state.name);
      for (final district in districts) {
        districtCount++;
        expect(
          await directory.fetchLocalities(
            stateCode: state.code,
            districtCode: district.code,
          ),
          isNotEmpty,
          reason: '${district.name}, ${state.name}',
        );
      }
    }
    expect(districtCount, greaterThanOrEqualTo(780));

    final kerala = states.firstWhere((state) => state.name == 'Kerala');
    final ernakulam = (await directory.fetchDistricts(kerala.code))
        .firstWhere((district) => district.name == 'Ernakulam');
    final localities = await directory.fetchLocalities(
      stateCode: kerala.code,
      districtCode: ernakulam.code,
    );
    expect(localities.first.type, LocalityType.city);
    expect(localities.map((option) => option.name), contains('Kochi'));
    expect(localities.last.type, LocalityType.hamlet);
  });
}
