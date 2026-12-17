import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/section_card.dart';
import '../domain/motor_add_ons.dart';
import '../domain/motor_details.dart';
import '../domain/motor_rules.dart';
import '../domain/policy.dart';
import 'motor_labels.dart';
import '../../../core/theme/app_icons.dart';

/// The motor parts of a policy page: the vehicle, each cover part with its
/// expiry countdown, and own-damage details with the NCB.
List<Widget> motorDetailsCards(BuildContext context, Policy policy) {
  final motor = policy.motor;
  if (motor == null) return const [];
  return [
    _VehicleCard(motor: motor),
    _PartsCard(motor: motor, premiumPaise: policy.premiumPaise),
    if (motor.parts.containsKey(MotorPart.ownDamage))
      _OwnDamageCard(motor: motor),
  ];
}

/// A number plate as it looks on the road: "IND" strip and bold letters.
class NumberPlate extends StatelessWidget {
  const NumberPlate({super.key, required this.registration});

  final String registration;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black, width: 2),
      ),
      child: IntrinsicHeight(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 26,
              color: const Color(0xFF1E4FA3),
              alignment: Alignment.center,
              child: const RotatedBox(
                quarterTurns: 3,
                child: Text(
                  'IND',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: Text(
                  formatRegistration(registration),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.motor});

  final MotorDetails motor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ids = [
      if (motor.chassisLast != null) l10n.motorChassisShort(motor.chassisLast!),
      if (motor.engineLast != null) l10n.motorEngineShort(motor.engineLast!),
      if (motor.financier != null) l10n.motorFinancedBy(motor.financier!),
    ];
    final details = [
      ?motor.vehicleType?.label(l10n),
      ?motor.makeModel,
      if (motor.manufactureYear != null) '${motor.manufactureYear}',
      ?motor.fuel?.label(l10n),
    ];

    return SectionCard(
      title: l10n.motorVehicleTitle,
      icon: motor.vehicleType?.icon ?? AppIcons.directionsCar,
      color: AppColors.motor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (motor.registrationNumber != null)
            NumberPlate(registration: motor.registrationNumber!)
          else
            Text(l10n.motorNotRegistered),
          if (details.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(details.join(' · '), style: theme.textTheme.bodyLarge),
          ],
          if (ids.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(ids.join(' · '), style: theme.textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}

class _PartsCard extends StatelessWidget {
  const _PartsCard({required this.motor, required this.premiumPaise});

  final MotorDetails motor;

  /// What the client paid, including GST (motor still carries GST).
  final int premiumPaise;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = todayInIndia();
    // Parts' premiums are before tax: the rest of the total is GST.
    final base = partsPremiumPaise(motor);
    final tax = base == null ? null : premiumPaise - base;

    return SectionCard(
      title: l10n.motorPartsTitle,
      icon: AppIcons.layersOutlined,
      color: AppColors.info,
      child: Column(
        children: [
          for (final part in MotorPart.values)
            Builder(
              builder: (context) {
                final cover = motor.parts[part];
                final tone = Tone.of(
                  context,
                  cover == null ? AppColors.neutral : part.color,
                );
                final expiry = cover?.expiry;
                final daysLeft = expiry?.difference(today).inDays;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: tone.container,
                    child: Icon(part.icon, color: tone.onContainer, size: 20),
                  ),
                  title: Text(
                    part.label(l10n),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: cover == null
                      ? Text(
                          part == MotorPart.ownerDriverPa && motor.ownerPaExempt
                              ? l10n.motorOwnerPaExemptShort
                              : l10n.motorNotTaken,
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (cover.premiumPaise != null)
                              Text(formatRupees(cover.premiumPaise!)),
                            if (expiry != null && daysLeft != null) ...[
                              const SizedBox(height: 4),
                              ToneBadge(
                                label: daysLeft < 0
                                    ? l10n.motorExpired(formatDate(expiry))
                                    : l10n.motorExpiresIn(
                                        daysLeft,
                                        formatDate(expiry),
                                      ),
                                color: daysLeft < 0
                                    ? AppColors.danger
                                    : daysLeft <= 30
                                    ? AppColors.warning
                                    : AppColors.success,
                                icon: AppIcons.event,
                              ),
                            ],
                          ],
                        ),
                  trailing: Icon(
                    cover == null
                        ? AppIcons.removeCircleOutline
                        : AppIcons.checkCircle,
                    color: cover == null
                        ? AppColors.neutral
                        : AppColors.success,
                  ),
                );
              },
            ),
          if (base != null && tax != null && tax > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.motorTaxLine(formatRupees(base), formatRupees(tax)),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}

class _OwnDamageCard extends StatelessWidget {
  const _OwnDamageCard({required this.motor});

  final MotorDetails motor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tone = Tone.of(context, AppColors.motor);
    final today = todayInIndia();
    final ncb = motor.ncbPercent;
    final expiry = motor.parts[MotorPart.ownDamage]?.expiry;

    // After own damage expires the NCB can still be kept for 90 days.
    Widget? ncbWarning;
    if (ncb != null && ncb > 0 && expiry != null && today.isAfter(expiry)) {
      final lastDay = ncbLastDay(expiry);
      final kept = !today.isAfter(lastDay);
      final warnTone = Tone.of(
        context,
        kept ? AppColors.warning : AppColors.danger,
      );
      ncbWarning = Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: warnTone.container,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(AppIcons.warningAmber, color: warnTone.onContainer),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                kept
                    ? l10n.motorNcbKeep(formatDate(lastDay), ncb)
                    : l10n.motorNcbLost,
                style: TextStyle(
                  color: warnTone.onContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return SectionCard(
      title: l10n.motorPartOwnDamage,
      icon: AppIcons.carCrashOutlined,
      color: AppColors.motor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.motorIdvShort,
                      style: theme.textTheme.labelMedium,
                    ),
                    Text(
                      motor.idvPaise == null
                          ? '—'
                          : formatRupees(motor.idvPaise!),
                      style: TextStyle(
                        color: tone.color,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.motorNcb, style: theme.textTheme.labelMedium),
                    Text(
                      ncb == null ? '—' : '$ncb%',
                      style: TextStyle(
                        color: tone.color,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (ncb != null) ...[
            const SizedBox(height: 4),
            Text(
              hasNcbProtector(motor)
                  ? l10n.motorNcbProtected(nextNcb(ncb))
                  : l10n.motorNextNcb(nextNcb(ncb)),
              style: theme.textTheme.bodyMedium,
            ),
          ],
          ?ncbWarning,
          if (motor.addOnIds.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(l10n.motorAddOns, style: theme.textTheme.labelLarge),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final id in motor.addOnIds)
                  ToneBadge(
                    label: motorAddOnName(id),
                    color: AppColors.motor,
                    icon: AppIcons.addTask,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
