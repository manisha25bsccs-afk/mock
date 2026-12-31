import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/features/profile/controllers/addresses_controller.dart';
import 'package:groom_go/models/saved_address.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('AddressesController supports add, edit, setDefault, remove & JSON', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(addressesProvider.notifier);
    expect(container.read(addressesProvider).length, 2);

    final created = controller.addAddress(
      label: 'Office',
      street: 'MG Road Tech Park, Floor 4',
      city: 'Bengaluru',
      pincode: '560001',
      makeDefault: true,
    );

    expect(controller.defaultAddress?.id, created.id);

    final restored = SavedAddress.fromJson(created.toJson());
    expect(restored, created);

    controller.updateAddress(created.copyWith(label: 'Work HQ'));
    expect(
      container
          .read(addressesProvider)
          .firstWhere((a) => a.id == created.id)
          .label,
      'Work HQ',
    );

    controller.removeAddress(created.id);
    expect(
      container.read(addressesProvider).any((a) => a.id == created.id),
      isFalse,
    );
    expect(
      container.read(addressesProvider).any((a) => a.isDefault),
      isTrue,
    );
  });
}
