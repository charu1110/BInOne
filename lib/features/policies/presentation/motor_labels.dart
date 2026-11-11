import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/motor_details.dart';

extension VehicleTypeLabel on VehicleType {
  String label(AppLocalizations l10n) => switch (this) {
    VehicleType.car => l10n.vehicleCar,
    VehicleType.twoWheeler => l10n.vehicleTwoWheeler,
    VehicleType.goodsVehicle => l10n.vehicleGoods,
    VehicleType.passengerVehicle => l10n.vehiclePassenger,
    VehicleType.other => l10n.vehicleOther,
  };

  IconData get icon => switch (this) {
    VehicleType.car => Icons.directions_car,
    VehicleType.twoWheeler => Icons.two_wheeler,
    VehicleType.goodsVehicle => Icons.local_shipping,
    VehicleType.passengerVehicle => Icons.airport_shuttle,
    VehicleType.other => Icons.commute,
  };
}

extension FuelTypeLabel on FuelType {
  String label(AppLocalizations l10n) => switch (this) {
    FuelType.petrol => l10n.fuelPetrol,
    FuelType.diesel => l10n.fuelDiesel,
    FuelType.cng => l10n.fuelCng,
    FuelType.electric => l10n.fuelElectric,
    FuelType.hybrid => l10n.fuelHybrid,
  };
}

extension MotorPartStyle on MotorPart {
  String label(AppLocalizations l10n) => switch (this) {
    MotorPart.thirdParty => l10n.motorPartThirdParty,
    MotorPart.ownerDriverPa => l10n.motorPartOwnerPa,
    MotorPart.occupantLiability => l10n.motorPartOccupants,
    MotorPart.ownDamage => l10n.motorPartOwnDamage,
  };

  String description(AppLocalizations l10n) => switch (this) {
    MotorPart.thirdParty => l10n.motorPartThirdPartyHelp,
    MotorPart.ownerDriverPa => l10n.motorPartOwnerPaHelp,
    MotorPart.occupantLiability => l10n.motorPartOccupantsHelp,
    MotorPart.ownDamage => l10n.motorPartOwnDamageHelp,
  };

  IconData get icon => switch (this) {
    MotorPart.thirdParty => Icons.groups_2_outlined,
    MotorPart.ownerDriverPa => Icons.personal_injury_outlined,
    MotorPart.occupantLiability => Icons.airline_seat_recline_normal,
    MotorPart.ownDamage => Icons.car_crash_outlined,
  };

  Color get color => switch (this) {
    MotorPart.thirdParty => AppColors.info,
    MotorPart.ownerDriverPa => AppColors.danger,
    MotorPart.occupantLiability => AppColors.people,
    MotorPart.ownDamage => AppColors.motor,
  };
}
