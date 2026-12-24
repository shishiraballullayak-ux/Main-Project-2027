import 'package:agri_hire/core/models/customer_account.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const customer = {
    'id': 'mongo-customer-id',
    'firebaseUid': 'firebase-user-id',
    'accountNumber': 'AGR-CUS-AAAAAA',
    'phoneNumber': '+919876543210',
    'name': '',
    'email': '',
    'profileImage': '',
    'address': '',
    'state': '',
    'district': '',
    'location': '',
    'pinCode': '',
    'profileComplete': false,
    'role': 'customer',
    'isVerified': true,
    'accountStatus': 'active',
  };

  test('keeps new-customer and profile-completion session flags', () {
    final firstSignIn = CustomerSession.fromJson({
      'customer': customer,
      'needsProfileSetup': true,
      'isNewCustomer': true,
    });
    final returningCustomer = CustomerSession.fromJson({
      'customer': customer,
      'needsProfileSetup': true,
      'isNewCustomer': false,
    });

    expect(firstSignIn.needsProfileSetup, isTrue);
    expect(firstSignIn.isNewCustomer, isTrue);
    expect(returningCustomer.needsProfileSetup, isTrue);
    expect(returningCustomer.isNewCustomer, isFalse);
  });
}
