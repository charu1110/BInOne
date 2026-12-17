import 'client.dart';

/// Details to start a new client's form with, e.g. read from a scanned
/// policy. Everything is optional; the agent completes the rest.
class ClientPrefill {
  const ClientPrefill({
    this.name,
    this.mobile,
    this.dateOfBirth,
    this.gender,
    this.email,
    this.address,
    this.city,
    this.pinCode,
  });

  final String? name;

  /// "+91" followed by 10 digits.
  final String? mobile;
  final DateTime? dateOfBirth;
  final Gender? gender;
  final String? email;
  final String? address;
  final String? city;
  final String? pinCode;
}
