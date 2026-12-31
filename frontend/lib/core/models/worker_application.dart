class WorkerApplication {
  const WorkerApplication({
    required this.applicationNumber,
    required this.name,
    required this.phoneNumber,
    required this.email,
    required this.age,
    required this.state,
    required this.district,
    required this.workTypes,
    required this.verificationDate,
    required this.slotNumber,
    required this.status,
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
        'workTypes': final List<dynamic> workTypes,
        'verificationDate': final String verificationDate,
        'slotNumber': final int slotNumber,
        'status': final String status,
      } =>
        WorkerApplication(
          applicationNumber: applicationNumber,
          name: name,
          phoneNumber: phoneNumber,
          email: email,
          age: age,
          state: state,
          district: district,
          workTypes: workTypes.cast<String>(),
          verificationDate: verificationDate,
          slotNumber: slotNumber,
          status: status,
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
  final List<String> workTypes;
  final String verificationDate;
  final int slotNumber;
  final String status;
}

class VerificationDate {
  const VerificationDate({required this.date, required this.remaining});

  /// Formatted as `YYYY-MM-DD`.
  final String date;
  final int remaining;
}

class WorkerApplyOptions {
  const WorkerApplyOptions({required this.workTypes, required this.dates});

  factory WorkerApplyOptions.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'workTypes': final List<dynamic> workTypes,
        'dates': final List<dynamic> dates,
      } =>
        WorkerApplyOptions(
          workTypes: workTypes.cast<String>(),
          dates: [
            for (final item in dates.cast<Map<String, dynamic>>())
              VerificationDate(
                date: item['date'] as String,
                remaining: item['remaining'] as int,
              ),
          ],
        ),
      _ => throw const FormatException('Invalid application options'),
    };
  }

  final List<String> workTypes;
  final List<VerificationDate> dates;
}
