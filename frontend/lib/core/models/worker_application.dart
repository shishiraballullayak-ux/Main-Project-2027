class WorkSession {
  const WorkSession({
    required this.workType,
    required this.start,
    required this.end,
  });

  final String workType;
  final String start;
  final String end;
}

/// Verification time booked for one or more works.
class SlotBooking {
  const SlotBooking({
    required this.workTypes,
    required this.verificationDate,
    this.status = 'INITIATED',
    this.venue = '',
    this.sessions = const [],
  });

  factory SlotBooking.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'workTypes': final List<dynamic> workTypes,
        'verificationDate': final String verificationDate,
        'status': final String status,
      } =>
        SlotBooking(
          workTypes: workTypes.cast<String>(),
          verificationDate: verificationDate,
          status: status,
          venue: json['venue'] as String? ?? '',
          sessions: [
            for (final item
                in (json['sessions'] as List<dynamic>? ?? [])
                    .cast<Map<String, dynamic>>())
              WorkSession(
                workType: item['workType'] as String,
                start: item['start'] as String,
                end: item['end'] as String,
              ),
          ],
        ),
      _ => throw const FormatException('Invalid booking'),
    };
  }

  final List<String> workTypes;

  /// Formatted as `YYYY-MM-DD`.
  final String verificationDate;
  final String status;
  final String venue;
  final List<WorkSession> sessions;
}

class WorkerApplication {
  const WorkerApplication({
    required this.applicationNumber,
    required this.name,
    required this.phoneNumber,
    required this.email,
    required this.age,
    required this.state,
    required this.district,
    required this.booking,
    this.city = '',
    this.address = '',
    this.pinCode = '',
    this.profileImage = '',
    this.language = 'en',
    this.availableDates = const [],
    this.accountStatus = 'active',
    this.workRequest,
  });

  factory WorkerApplication.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'applicationNumber': final String applicationNumber,
        'name': final String name,
        'phoneNumber': final String phoneNumber,
        'email': final String email,
        'age': final int age,
        'state': final String state,
        'district': final String district,
      } =>
        WorkerApplication(
          applicationNumber: applicationNumber,
          name: name,
          phoneNumber: phoneNumber,
          email: email,
          age: age,
          state: state,
          district: district,
          booking: SlotBooking.fromJson(json),
          city: json['city'] as String? ?? '',
          address: json['address'] as String? ?? '',
          pinCode: json['pinCode'] as String? ?? '',
          profileImage: json['profileImage'] as String? ?? '',
          language: json['language'] as String? ?? 'en',
          availableDates: (json['availableDates'] as List<dynamic>? ?? [])
              .cast<String>(),
          accountStatus: json['accountStatus'] as String? ?? 'active',
          workRequest: switch (json['workRequest']) {
            final Map<String, dynamic> request => SlotBooking.fromJson(request),
            _ => null,
          },
        ),
      _ => throw const FormatException('Invalid worker data'),
    };
  }

  final String applicationNumber;
  final String name;
  final String phoneNumber;
  final String email;
  final int age;
  final String state;
  final String district;

  /// The application's own verification booking.
  final SlotBooking booking;
  final String city;
  final String address;
  final String pinCode;
  final String profileImage;
  final String language;
  final List<String> availableDates;
  final String accountStatus;

  /// Verification for more works that an approved worker is waiting for.
  final SlotBooking? workRequest;

  /// The applied works until approval, then only the verified ones.
  List<String> get workTypes => booking.workTypes;
  String get verificationDate => booking.verificationDate;
  String get status => booking.status;

  /// A held account can be viewed but not changed.
  bool get onHold => accountStatus == 'held';
}

/// Which dates still have verification time in a district.
class SlotDates {
  const SlotDates({required this.venueCount, required this.dates});

  factory SlotDates.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'venueCount': final int venueCount,
        'dates': final List<dynamic> dates,
      } =>
        SlotDates(
          venueCount: venueCount,
          dates: [
            for (final item in dates.cast<Map<String, dynamic>>())
              (
                date: item['date'] as String,
                available: item['available'] as bool,
              ),
          ],
        ),
      _ => throw const FormatException('Invalid slot data'),
    };
  }

  final int venueCount;
  final List<({String date, bool available})> dates;
}

class WorkerApplyOptions {
  const WorkerApplyOptions({required this.workTypes});

  factory WorkerApplyOptions.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {'workTypes': final List<dynamic> workTypes} => WorkerApplyOptions(
        workTypes: workTypes.cast<String>(),
      ),
      _ => throw const FormatException('Invalid application options'),
    };
  }

  final List<String> workTypes;
}
