import '../../../core/utils/dates.dart';

enum VehicleType { car, twoWheeler, goodsVehicle, passengerVehicle, other }

enum FuelType { petrol, diesel, cng, electric, hybrid }

/// The parts of a motor policy under IRDAI's structure from 15 Dec 2026.
/// Third-party and owner-driver accident cover are compulsory; the other
/// two are optional. Each part has its own premium and can end on a
/// different date (e.g. 3-year third-party with 1-year own damage).
enum MotorPart { thirdParty, ownerDriverPa, occupantLiability, ownDamage }

/// One part of the cover that the policy includes.
class MotorPartCover {
  const MotorPartCover({this.premiumPaise, this.expiry});

  final int? premiumPaise;

  /// Last day of cover for this part.
  final DateTime? expiry;

  Map<String, Object> toMap() => {
    'premiumPaise': ?premiumPaise,
    if (expiry != null) 'expiry': toIsoDate(expiry!),
  };

  factory MotorPartCover.fromMap(Map<String, dynamic> map) {
    final expiry = map['expiry'] as String?;
    return MotorPartCover(
      premiumPaise: map['premiumPaise'] as int?,
      expiry: expiry == null ? null : parseIsoDate(expiry),
    );
  }
}

/// What only motor policies have. Stored as the policy's `motor` map.
class MotorDetails {
  const MotorDetails({
    this.registrationNumber,
    this.vehicleType,
    this.makeModel,
    this.manufactureYear,
    this.fuel,
    this.parts = const {},
    this.ownerPaExempt = false,
    this.idvPaise,
    this.ncbPercent,
    this.addOnIds = const [],
    this.financier,
    this.chassisLast,
    this.engineLast,
  });

  /// Without spaces, e.g. "PB10AB1234"; empty for a new vehicle not yet
  /// registered.
  final String? registrationNumber;
  final VehicleType? vehicleType;
  final String? makeModel;
  final int? manufactureYear;
  final FuelType? fuel;

  /// The parts this policy includes.
  final Map<MotorPart, MotorPartCover> parts;

  /// The owner already has a personal accident policy of ₹15 lakh or more
  /// (or the vehicle is company-owned), so owner-driver cover isn't needed.
  final bool ownerPaExempt;

  /// Insured declared value: what own damage pays if the vehicle is lost.
  final int? idvPaise;

  /// No-claim bonus on the own-damage premium: 0, 20, 25, 35, 45 or 50.
  final int? ncbPercent;

  /// Ids from motor_add_ons.dart.
  final List<String> addOnIds;

  /// Bank / finance company the vehicle is hypothecated to: a claim is
  /// paid to them first, and renewals need their name.
  final String? financier;

  /// Last few characters of the chassis and engine numbers, asked for at
  /// claims and renewals.
  final String? chassisLast;
  final String? engineLast;

  MotorDetails copyWith({
    Map<MotorPart, MotorPartCover>? parts,
    int? idvPaise,
    int? ncbPercent,
  }) => MotorDetails(
    registrationNumber: registrationNumber,
    vehicleType: vehicleType,
    makeModel: makeModel,
    manufactureYear: manufactureYear,
    fuel: fuel,
    parts: parts ?? this.parts,
    ownerPaExempt: ownerPaExempt,
    idvPaise: idvPaise ?? this.idvPaise,
    ncbPercent: ncbPercent ?? this.ncbPercent,
    addOnIds: addOnIds,
    financier: financier,
    chassisLast: chassisLast,
    engineLast: engineLast,
  );

  Map<String, Object> toMap() => {
    'registrationNumber': ?registrationNumber,
    'vehicleType': ?vehicleType?.name,
    'makeModel': ?makeModel,
    'manufactureYear': ?manufactureYear,
    'fuel': ?fuel?.name,
    'parts': {
      for (final MapEntry(key: part, value: cover) in parts.entries)
        part.name: cover.toMap(),
    },
    if (ownerPaExempt) 'ownerPaExempt': true,
    'idvPaise': ?idvPaise,
    'ncbPercent': ?ncbPercent,
    if (addOnIds.isNotEmpty) 'addOnIds': addOnIds,
    'financier': ?financier,
    'chassisLast': ?chassisLast,
    'engineLast': ?engineLast,
  };

  factory MotorDetails.fromMap(Map<String, dynamic> map) {
    T? byName<T extends Enum>(List<T> values, String key) {
      final name = map[key] as String?;
      return name == null ? null : values.byName(name);
    }

    final parts = Map<String, dynamic>.from((map['parts'] as Map?) ?? {});
    return MotorDetails(
      registrationNumber: map['registrationNumber'] as String?,
      vehicleType: byName(VehicleType.values, 'vehicleType'),
      makeModel: map['makeModel'] as String?,
      manufactureYear: map['manufactureYear'] as int?,
      fuel: byName(FuelType.values, 'fuel'),
      parts: {
        for (final MapEntry(key: name, value: cover) in parts.entries)
          MotorPart.values.byName(name): MotorPartCover.fromMap(
            Map<String, dynamic>.from(cover as Map),
          ),
      },
      ownerPaExempt: (map['ownerPaExempt'] as bool?) ?? false,
      idvPaise: map['idvPaise'] as int?,
      ncbPercent: map['ncbPercent'] as int?,
      addOnIds: [...((map['addOnIds'] as List?) ?? const []).cast<String>()],
      financier: map['financier'] as String?,
      chassisLast: map['chassisLast'] as String?,
      engineLast: map['engineLast'] as String?,
    );
  }
}
