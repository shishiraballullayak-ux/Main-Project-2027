class CustomerAccount {
  const CustomerAccount({
    required this.id,
    required this.firebaseUid,
    required this.accountNumber,
    required this.phoneNumber,
    required this.name,
    required this.email,
    required this.profileImage,
    required this.address,
    required this.state,
    required this.district,
    required this.location,
    required this.pinCode,
    required this.profileComplete,
    required this.role,
    required this.isVerified,
    required this.accountStatus,
    this.language = 'en',
  });

  final String id;
  final String firebaseUid;
  final String accountNumber;
  final String phoneNumber;
  final String name;
  final String email;
  final String profileImage;
  final String address;
  final String state;
  final String district;
  final String location;
  final String pinCode;
  final bool profileComplete;
  final String role;
  final bool isVerified;
  final String accountStatus;
  final String language;

  factory CustomerAccount.fromJson(Map<String, dynamic> json) {
    return CustomerAccount(
      id: _stringValue(json, 'id'),
      firebaseUid: _stringValue(json, 'firebaseUid'),
      accountNumber: _stringValue(json, 'accountNumber'),
      phoneNumber: _stringValue(json, 'phoneNumber'),
      name: _stringValue(json, 'name'),
      email: _stringValue(json, 'email'),
      profileImage: _stringValue(json, 'profileImage'),
      address: _stringValue(json, 'address'),
      state: _stringValue(json, 'state'),
      district: _stringValue(json, 'district'),
      location: _stringValue(json, 'location'),
      pinCode: _stringValue(json, 'pinCode'),
      profileComplete: json['profileComplete'] == true,
      role: _stringValue(json, 'role'),
      isVerified: json['isVerified'] == true,
      accountStatus: _stringValue(json, 'accountStatus'),
      language: _stringValue(json, 'language'),
    );
  }

  static String _stringValue(Map<String, dynamic> json, String key) {
    final value = json[key];
    return value is String ? value : '';
  }
}

class CustomerSession {
  const CustomerSession({
    required this.customer,
    required this.needsProfileSetup,
    required this.isNewCustomer,
  });

  final CustomerAccount customer;
  final bool needsProfileSetup;
  final bool isNewCustomer;

  factory CustomerSession.fromJson(Map<String, dynamic> json) {
    final customerJson = json['customer'];
    if (customerJson is! Map<String, dynamic>) {
      throw const FormatException('The customer session response is invalid.');
    }
    return CustomerSession(
      customer: CustomerAccount.fromJson(customerJson),
      needsProfileSetup: json['needsProfileSetup'] == true,
      isNewCustomer: json['isNewCustomer'] == true,
    );
  }
}
