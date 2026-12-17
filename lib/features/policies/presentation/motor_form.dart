import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/money.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/date_form_field.dart';
import '../../../shared/widgets/section_card.dart';
import '../../codes/domain/code_rules.dart';
import '../domain/motor_add_ons.dart';
import '../domain/motor_details.dart';
import '../domain/motor_rules.dart';
import 'motor_labels.dart';
import 'policy_item_dialogs.dart';
import '../../../core/theme/app_icons.dart';

/// What's typed for one cover part.
class MotorPartInput {
  MotorPartInput(MotorPartCover? cover, {required this.included})
    : premium = TextEditingController(
        text: cover?.premiumPaise == null
            ? null
            : paiseToInput(cover!.premiumPaise!),
      ),
      expiry = TextEditingController(
        text: cover?.expiry == null ? null : formatDate(cover!.expiry!),
      );

  bool included;
  final TextEditingController premium;
  final TextEditingController expiry;

  MotorPartCover build() => MotorPartCover(
    premiumPaise: parseRupeesToPaise(premium.text),
    expiry: parseIndianDate(expiry.text),
  );
}

/// Everything typed into the motor parts of the policy form. A new policy
/// starts as the most common one: third-party + owner-driver + own damage.
class MotorFormData {
  MotorFormData(MotorDetails? initial)
    : registration = TextEditingController(
        text: initial?.registrationNumber == null
            ? null
            : formatRegistration(initial!.registrationNumber!),
      ),
      makeModel = TextEditingController(text: initial?.makeModel),
      year = TextEditingController(text: initial?.manufactureYear?.toString()),
      vehicleType = initial == null ? VehicleType.car : initial.vehicleType,
      fuel = initial?.fuel,
      parts = {
        for (final part in MotorPart.values)
          part: MotorPartInput(
            initial?.parts[part],
            included: initial == null
                ? part != MotorPart.occupantLiability
                : initial.parts.containsKey(part),
          ),
      },
      ownerPaExempt = initial?.ownerPaExempt ?? false,
      idv = TextEditingController(
        text: initial?.idvPaise == null
            ? null
            : paiseToInput(initial!.idvPaise!),
      ),
      ncbPercent = initial == null ? 0 : initial.ncbPercent,
      addOnIds = {...?initial?.addOnIds},
      financier = TextEditingController(text: initial?.financier),
      chassisLast = TextEditingController(text: initial?.chassisLast),
      engineLast = TextEditingController(text: initial?.engineLast);

  final TextEditingController registration;
  final TextEditingController makeModel;
  final TextEditingController year;
  VehicleType? vehicleType;
  FuelType? fuel;
  final Map<MotorPart, MotorPartInput> parts;
  bool ownerPaExempt;
  final TextEditingController idv;
  int? ncbPercent;
  final Set<String> addOnIds;
  final TextEditingController financier;
  final TextEditingController chassisLast;
  final TextEditingController engineLast;

  bool get hasOwnDamage => parts[MotorPart.ownDamage]!.included;

  MotorDetails build() {
    final plate = normalizeRegistration(registration.text);
    final ownDamage = hasOwnDamage;
    final hasOwnerPa = parts[MotorPart.ownerDriverPa]!.included;
    return MotorDetails(
      registrationNumber: plate.isEmpty ? null : plate,
      vehicleType: vehicleType,
      makeModel: cleanOptional(makeModel.text),
      manufactureYear: int.tryParse(year.text),
      fuel: fuel,
      parts: {
        for (final MapEntry(key: part, value: input) in parts.entries)
          if (input.included) part: input.build(),
      },
      ownerPaExempt: !hasOwnerPa && ownerPaExempt,
      // IDV, NCB and add-ons belong to own damage.
      idvPaise: ownDamage ? parseRupeesToPaise(idv.text) : null,
      ncbPercent: ownDamage ? ncbPercent : null,
      addOnIds: ownDamage
          ? [
              for (final addOn in motorAddOns)
                if (addOnIds.contains(addOn.id)) addOn.id,
              // Keep ids of add-ons since removed from the list.
              ...addOnIds.where(
                (id) => !motorAddOns.any((addOn) => addOn.id == id),
              ),
            ]
          : const [],
      financier: cleanOptional(financier.text),
      chassisLast: cleanOptional(chassisLast.text)?.toUpperCase(),
      engineLast: cleanOptional(engineLast.text)?.toUpperCase(),
    );
  }

  void dispose() {
    for (final controller in [
      registration,
      makeModel,
      year,
      idv,
      financier,
      chassisLast,
      engineLast,
      for (final input in parts.values) ...[input.premium, input.expiry],
    ]) {
      controller.dispose();
    }
  }
}

/// "Vehicle": number plate, type, make & model, year and fuel.
class MotorVehicleCard extends StatelessWidget {
  const MotorVehicleCard({
    super.key,
    required this.data,
    required this.onChanged,
  });

  final MotorFormData data;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final thisYear = todayInIndia().year;
    const gap = SizedBox(height: 16);
    final tone = Tone.of(context, AppColors.motor);

    return SectionCard(
      title: l10n.motorVehicleTitle,
      icon: data.vehicleType?.icon ?? AppIcons.directionsCar,
      color: AppColors.motor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: data.registration,
            decoration: InputDecoration(
              labelText: l10n.motorRegistration,
              hintText: l10n.motorRegistrationHint,
            ),
            textCapitalization: TextCapitalization.characters,
            maxLength: 16,
            validator: (value) {
              final plate = normalizeRegistration(value ?? '');
              return plate.isEmpty || isValidRegistration(plate)
                  ? null
                  : l10n.motorRegistrationInvalid;
            },
          ),
          Text(l10n.motorVehicleType, style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final type in VehicleType.values)
                ChoiceChip(
                  avatar: Icon(type.icon, size: 18),
                  label: Text(type.label(l10n)),
                  selected: data.vehicleType == type,
                  selectedColor: tone.container,
                  onSelected: (_) {
                    data.vehicleType = type;
                    onChanged();
                  },
                ),
            ],
          ),
          gap,
          TextFormField(
            controller: data.makeModel,
            decoration: InputDecoration(
              labelText: l10n.motorMakeModel,
              hintText: l10n.motorMakeModelHint,
            ),
            textCapitalization: TextCapitalization.words,
            maxLength: 60,
          ),
          TextFormField(
            controller: data.year,
            decoration: InputDecoration(labelText: l10n.motorYear),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
            validator: (value) {
              if (value == null || value.isEmpty) return null;
              final year = int.tryParse(value);
              return year == null || year < 1950 || year > thisYear + 1
                  ? l10n.motorYearInvalid
                  : null;
            },
          ),
          gap,
          Text(l10n.motorFuel, style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final fuel in FuelType.values)
                ChoiceChip(
                  label: Text(fuel.label(l10n)),
                  selected: data.fuel == fuel,
                  selectedColor: tone.container,
                  // Tapping the chosen fuel again clears it.
                  onSelected: (selected) {
                    data.fuel = selected ? fuel : null;
                    onChanged();
                  },
                ),
            ],
          ),
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: data.chassisLast,
                  decoration: InputDecoration(labelText: l10n.motorChassis),
                  textCapitalization: TextCapitalization.characters,
                  maxLength: 6,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: data.engineLast,
                  decoration: InputDecoration(labelText: l10n.motorEngine),
                  textCapitalization: TextCapitalization.characters,
                  maxLength: 6,
                ),
              ),
            ],
          ),
          TextFormField(
            controller: data.financier,
            decoration: InputDecoration(
              labelText: l10n.motorFinancier,
              hintText: l10n.motorFinancierHint,
            ),
            textCapitalization: TextCapitalization.words,
            maxLength: 60,
          ),
        ],
      ),
    );
  }
}

/// "Cover parts": the four parts with a switch each, their premium and
/// expiry (one tap for 1 / 3 / 5 years), and own-damage details.
class MotorPartsCard extends StatelessWidget {
  const MotorPartsCard({
    super.key,
    required this.data,
    required this.startDate,
    required this.onChanged,
  });

  final MotorFormData data;

  /// The policy's start date as typed, for the quick expiry choices.
  final DateTime? startDate;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final partsTotal = partsPremiumPaise(data.build());

    return SectionCard(
      title: l10n.motorPartsTitle,
      icon: AppIcons.layersOutlined,
      color: AppColors.info,
      child: FormField<void>(
        validator: (_) {
          final motor = data.build();
          if (motor.parts.isEmpty) return l10n.motorPartsRequired;
          if (motor.parts.containsKey(MotorPart.thirdParty) &&
              isMissingOwnerPa(motor)) {
            return l10n.motorOwnerPaRequired;
          }
          return null;
        },
        builder: (field) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final part in MotorPart.values)
              _PartTile(
                part: part,
                data: data,
                startDate: startDate,
                onChanged: () {
                  onChanged();
                  field.didChange(null);
                },
              ),
            if (partsTotal != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.motorPartsTotal(formatRupees(partsTotal)),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            if (field.errorText != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  field.errorText!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PartTile extends StatelessWidget {
  const _PartTile({
    required this.part,
    required this.data,
    required this.startDate,
    required this.onChanged,
  });

  final MotorPart part;
  final MotorFormData data;
  final DateTime? startDate;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final input = data.parts[part]!;
    final tone = Tone.of(context, part.color);
    final today = todayInIndia();
    final start = startDate;

    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: input.included ? tone.color : tone.container,
          width: input.included ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            value: input.included,
            onChanged: (value) {
              input.included = value;
              onChanged();
            },
            secondary: CircleAvatar(
              backgroundColor: tone.container,
              child: Icon(part.icon, color: tone.onContainer, size: 20),
            ),
            title: Text(
              part.label(l10n),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(part.description(l10n)),
          ),
          if (part == MotorPart.ownerDriverPa && !input.included)
            CheckboxListTile(
              value: data.ownerPaExempt,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(l10n.motorOwnerPaExempt),
              onChanged: (value) {
                data.ownerPaExempt = value ?? false;
                onChanged();
              },
            ),
          if (input.included)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: input.premium,
                    decoration: rupeeDecoration(l10n.motorPartPremium),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: optionalAmount(l10n),
                    onChanged: (_) => onChanged(),
                  ),
                  const SizedBox(height: 12),
                  DateFormField(
                    controller: input.expiry,
                    labelText: l10n.motorPartExpiry,
                    hintText: l10n.clientFormDobHint,
                    pickerTooltip: l10n.clientFormDobPick,
                    firstDate: DateTime(1990),
                    lastDate: DateTime(today.year + 6),
                    validator: (value) =>
                        value == null ||
                            value.isEmpty ||
                            parseIndianDate(value) != null
                        ? null
                        : l10n.clientFormDobInvalid,
                  ),
                  if (start != null) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final years in partYearChoices)
                          ActionChip(
                            avatar: const Icon(AppIcons.bolt, size: 16),
                            label: Text(l10n.policyYears(years)),
                            onPressed: () {
                              input.expiry.text = formatDate(
                                expiryAfterYears(start, years),
                              );
                              onChanged();
                            },
                          ),
                      ],
                    ),
                  ],
                  if (part == MotorPart.ownDamage)
                    _OwnDamageFields(data, onChanged),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// IDV, NCB and add-ons — they all belong to own damage.
class _OwnDamageFields extends StatelessWidget {
  const _OwnDamageFields(this.data, this.onChanged);

  final MotorFormData data;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tone = Tone.of(context, AppColors.motor);
    final ncb = data.ncbPercent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        TextFormField(
          controller: data.idv,
          decoration: rupeeDecoration(l10n.motorIdv)
              .copyWith(helperText: l10n.motorIdvHelp),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: optionalAmount(l10n),
        ),
        const SizedBox(height: 16),
        Text(l10n.motorNcb, style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final slab in ncbSlabs)
              ChoiceChip(
                label: Text('$slab%'),
                selected: ncb == slab,
                selectedColor: tone.container,
                onSelected: (_) {
                  data.ncbPercent = slab;
                  onChanged();
                },
              ),
          ],
        ),
        if (ncb != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.motorNextNcb(nextNcb(ncb)),
              style: TextStyle(color: tone.color, fontWeight: FontWeight.w600),
            ),
          ),
        const SizedBox(height: 16),
        Text(l10n.motorAddOns, style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final addOn in motorAddOns)
              FilterChip(
                label: Text(addOn.name),
                selected: data.addOnIds.contains(addOn.id),
                selectedColor: tone.container,
                onSelected: (selected) {
                  selected
                      ? data.addOnIds.add(addOn.id)
                      : data.addOnIds.remove(addOn.id);
                  onChanged();
                },
              ),
          ],
        ),
      ],
    );
  }
}
