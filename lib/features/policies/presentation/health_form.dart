import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/money.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/date_form_field.dart';
import '../../../shared/widgets/name_avatar.dart';
import '../../../shared/widgets/section_card.dart';
import '../../clients/domain/client.dart';
import '../../clients/domain/family_rules.dart';
import '../../clients/presentation/client_labels.dart';
import '../../codes/domain/code_rules.dart';
import '../domain/health_details.dart';
import '../domain/health_rules.dart';
import '../domain/policy.dart';
import 'policy_item_dialogs.dart';
import '../../../core/theme/app_icons.dart';

/// Everything typed into the health parts of the policy form. Waiting
/// periods start with the usual values so the agent rarely has to type.
class HealthFormData {
  HealthFormData(HealthDetails? initial, {InsuredPerson? olderInsured})
    : members = [
        ...?initial?.members,
        // Policies saved before 4B had one "insured person" instead.
        if (initial == null && olderInsured != null)
          HealthMember(person: olderInsured),
      ],
      periodYears = initial?.periodYears ?? 1,
      bonus = TextEditingController(text: _amount(initial?.bonusPaise)),
      coveredSince = TextEditingController(
        text: initial?.coveredSince == null
            ? null
            : formatDate(initial!.coveredSince!),
      ),
      previousInsurer = TextEditingController(text: initial?.previousInsurer),
      initialWaiting = TextEditingController(
        text: _number(
          initial,
          initial?.initialWaitingDays,
          usualInitialWaitingDays,
        ),
      ),
      preExistingWaiting = TextEditingController(
        text: _number(
          initial,
          initial?.preExistingWaitingMonths,
          usualPreExistingWaitingMonths,
        ),
      ),
      specificWaiting = TextEditingController(
        text: _number(
          initial,
          initial?.specificWaitingMonths,
          usualSpecificWaitingMonths,
        ),
      ),
      coPay = TextEditingController(text: initial?.coPayPercent?.toString()),
      roomRent = TextEditingController(text: initial?.roomRentLimit),
      deductible = TextEditingController(
        text: _amount(initial?.deductiblePaise),
      ),
      tpaName = TextEditingController(text: initial?.tpaName),
      tpaHelpline = TextEditingController(text: initial?.tpaHelpline),
      // Opened straight away only if something unusual was filled in.
      showMore =
          initial?.coveredSince != null ||
          initial?.previousInsurer != null ||
          initial?.coPayPercent != null ||
          initial?.roomRentLimit != null;

  final List<HealthMember> members;
  int periodYears;
  final TextEditingController bonus;
  final TextEditingController coveredSince;
  final TextEditingController previousInsurer;
  final TextEditingController initialWaiting;
  final TextEditingController preExistingWaiting;
  final TextEditingController specificWaiting;
  final TextEditingController coPay;
  final TextEditingController roomRent;
  final TextEditingController deductible;
  final TextEditingController tpaName;
  final TextEditingController tpaHelpline;
  bool showMore;

  static String? _amount(int? paise) =>
      paise == null ? null : paiseToInput(paise);

  /// A new health policy gets the usual value; a saved one keeps what was
  /// saved (even empty).
  static String? _number(HealthDetails? initial, int? saved, int usual) =>
      initial == null ? '$usual' : saved?.toString();

  HealthDetails build({required bool withDeductible}) => HealthDetails(
    members: List.of(members),
    periodYears: periodYears,
    bonusPaise: parseRupeesToPaise(bonus.text),
    coveredSince: parseIndianDate(coveredSince.text),
    previousInsurer: cleanOptional(previousInsurer.text),
    initialWaitingDays: int.tryParse(initialWaiting.text),
    preExistingWaitingMonths: int.tryParse(preExistingWaiting.text),
    specificWaitingMonths: int.tryParse(specificWaiting.text),
    coPayPercent: int.tryParse(coPay.text),
    roomRentLimit: cleanOptional(roomRent.text),
    deductiblePaise: withDeductible
        ? parseRupeesToPaise(deductible.text)
        : null,
    tpaName: cleanOptional(tpaName.text),
    tpaHelpline: cleanOptional(tpaHelpline.text),
  );

  void dispose() {
    for (final controller in [
      bonus,
      coveredSince,
      previousInsurer,
      initialWaiting,
      preExistingWaiting,
      specificWaiting,
      coPay,
      roomRent,
      deductible,
      tpaName,
      tpaHelpline,
    ]) {
      controller.dispose();
    }
  }
}

/// The name of a member: their client name, or the typed-in name.
String healthMemberName(HealthMember member, List<Client> clients) {
  final clientId = member.person.clientId;
  if (clientId == null) return member.person.name ?? '—';
  return clients.where((c) => c.id == clientId).firstOrNull?.name ?? '—';
}

/// A member's date of birth, from their client record or as typed.
DateTime? healthMemberBirthDate(HealthMember member, List<Client> clients) {
  final clientId = member.person.clientId;
  if (clientId == null) return member.person.dateOfBirth;
  return clients.where((c) => c.id == clientId).firstOrNull?.dateOfBirth;
}

/// "Members covered": who the health policy covers, with one-tap "Add
/// whole family" so a family floater needs no typing.
class HealthMembersCard extends StatelessWidget {
  const HealthMembersCard({
    super.key,
    required this.data,
    required this.clients,
    required this.proposerId,
    required this.pickClient,
    required this.onChanged,
  });

  final HealthFormData data;
  final List<Client> clients;
  final String proposerId;

  /// Opens the client picker (with "Add new client"); returns the id.
  final Future<String?> Function() pickClient;
  final VoidCallback onChanged;

  Client? get _proposer => clients.where((c) => c.id == proposerId).firstOrNull;

  bool _isListed(String clientId) =>
      data.members.any((m) => m.person.clientId == clientId);

  /// Family members of the proposer not yet in the list (the proposer
  /// included, since an empty list covers them only implicitly).
  List<Client> get _familyToAdd {
    final proposer = _proposer;
    if (proposer == null) return const [];
    final family = familyOf(proposer, clients);
    return [
      for (final person in family?.everyone ?? <Client>[])
        if (!_isListed(person.id!)) person,
    ];
  }

  /// An empty list means "only the proposer"; adding someone makes that
  /// explicit first, so the proposer stays covered (remove them if not).
  void _listProposerFirst() {
    if (data.members.isEmpty) {
      data.members.add(HealthMember(person: InsuredPerson.client(proposerId)));
    }
  }

  Future<void> _add(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final choice = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(AppIcons.personSearchOutlined),
              title: Text(l10n.healthAddMemberClient),
              onTap: () => Navigator.pop(context, true),
            ),
            ListTile(
              leading: const Icon(AppIcons.editOutlined),
              title: Text(l10n.healthAddMemberPerson),
              subtitle: Text(l10n.healthAddMemberPersonHint),
              onTap: () => Navigator.pop(context, false),
            ),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;

    if (choice) {
      final id = await pickClient();
      if (id == null || _isListed(id)) return;
      _listProposerFirst();
      data.members.add(HealthMember(person: InsuredPerson.client(id)));
    } else {
      final member = await showHealthMemberDialog(context);
      if (member == null) return;
      _listProposerFirst();
      data.members.add(member);
    }
    onChanged();
  }

  void _addFamily() {
    final family = _familyToAdd;
    if (family.isEmpty) return;
    _listProposerFirst();
    for (final person in family) {
      if (!_isListed(person.id!)) {
        data.members.add(
          HealthMember(person: InsuredPerson.client(person.id!)),
        );
      }
    }
    onChanged();
  }

  Future<void> _edit(BuildContext context, int index) async {
    final member = data.members[index];
    final edited = await showHealthMemberDialog(
      context,
      initial: member,
      clientName: member.person.clientId == null
          ? null
          : healthMemberName(member, clients),
    );
    if (edited == null) return;
    data.members[index] = edited;
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = todayInIndia();
    final familyToAdd = _familyToAdd;
    // The proposer is already covered, so only the others count.
    final othersToAdd = familyToAdd.where((c) => c.id != proposerId).length;

    return SectionCard(
      title: l10n.healthMembersTitle,
      icon: AppIcons.groupsOutlined,
      color: AppColors.health,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (data.members.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                l10n.healthMembersOnlyProposer(_proposer?.name ?? ''),
              ),
            ),
          for (final (index, member) in data.members.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: NameAvatar(
                name: healthMemberName(member, clients),
                radius: 18,
              ),
              title: Text(
                healthMemberName(member, clients),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                [
                  if (member.person.clientId == proposerId)
                    l10n.healthMemberProposer,
                  ?member.person.relation?.label(l10n),
                  if (healthMemberBirthDate(member, clients) case final dob?)
                    l10n.healthMemberAge(ageOn(dob, today)),
                  if (member.sumInsuredPaise != null)
                    formatRupees(member.sumInsuredPaise!),
                  ?member.conditions,
                ].join(' · '),
              ),
              onTap: () => _edit(context, index),
              trailing: IconButton(
                tooltip: l10n.actionRemove,
                icon: const Icon(AppIcons.close),
                onPressed: () {
                  data.members.removeAt(index);
                  onChanged();
                },
              ),
            ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (othersToAdd > 0)
                FilledButton.tonalIcon(
                  onPressed: _addFamily,
                  icon: const Icon(AppIcons.familyRestroom),
                  label: Text(l10n.healthAddFamily(othersToAdd)),
                ),
              OutlinedButton.icon(
                onPressed: () => _add(context),
                icon: const Icon(AppIcons.personAddAlt),
                label: Text(l10n.healthAddMember),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Health additions to the "Cover" card: bonus, policy period, deductible.
class HealthCoverFields extends StatelessWidget {
  const HealthCoverFields({
    super.key,
    required this.data,
    required this.withDeductible,
    required this.onChanged,
  });

  final HealthFormData data;
  final bool withDeductible;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        TextFormField(
          controller: data.bonus,
          decoration: rupeeDecoration(l10n.healthBonus)
              .copyWith(helperText: l10n.healthBonusHelp),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: optionalAmount(l10n),
        ),
        if (withDeductible) ...[
          const SizedBox(height: 16),
          TextFormField(
            controller: data.deductible,
            decoration: rupeeDecoration(l10n.healthDeductible),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: optionalAmount(l10n),
          ),
        ],
        const SizedBox(height: 16),
        Text(l10n.healthPeriod, style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final years in healthPeriodYearsOptions)
              ChoiceChip(
                label: Text(l10n.policyYears(years)),
                selected: data.periodYears == years,
                selectedColor: Tone.of(context, AppColors.health).container,
                onSelected: (_) {
                  data.periodYears = years;
                  onChanged();
                },
              ),
          ],
        ),
        const SizedBox(height: 16),
        // What the client needs at the hospital for a cashless claim.
        TextFormField(
          controller: data.tpaName,
          decoration: InputDecoration(
            labelText: l10n.healthTpa,
            hintText: l10n.healthTpaHint,
          ),
          textCapitalization: TextCapitalization.words,
          maxLength: 60,
        ),
        TextFormField(
          controller: data.tpaHelpline,
          decoration: InputDecoration(labelText: l10n.healthTpaHelpline),
          keyboardType: TextInputType.phone,
          maxLength: 20,
        ),
      ],
    );
  }
}

/// Waiting periods, porting and limits — folded away by default because
/// the usual values are already filled in.
class HealthWaitingCard extends StatelessWidget {
  const HealthWaitingCard({
    super.key,
    required this.data,
    required this.onChanged,
  });

  final HealthFormData data;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = todayInIndia();
    const gap = SizedBox(height: 16);

    String? number(String? value, {int? max}) {
      final text = value?.trim() ?? '';
      if (text.isEmpty) return null;
      final n = int.tryParse(text);
      if (n == null || n < 0) return l10n.healthNumberInvalid;
      if (max != null && n > max) return l10n.healthWaitingMax(max);
      return null;
    }

    Widget numberField(
      TextEditingController controller,
      String label, {
      int? max,
    }) => TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) => number(value, max: max),
    );

    return SectionCard(
      title: l10n.healthWaitingTitle,
      icon: AppIcons.hourglassBottom,
      color: AppColors.warning,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!data.showMore) ...[
            Text(
              l10n.healthWaitingSummary(
                data.initialWaiting.text.isEmpty
                    ? '—'
                    : data.initialWaiting.text,
                data.preExistingWaiting.text.isEmpty
                    ? '—'
                    : data.preExistingWaiting.text,
                data.specificWaiting.text.isEmpty
                    ? '—'
                    : data.specificWaiting.text,
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () {
                  data.showMore = true;
                  onChanged();
                },
                icon: const Icon(AppIcons.tune),
                label: Text(l10n.healthWaitingChange),
              ),
            ),
          ] else ...[
            Text(
              l10n.healthCoveredSinceHelp,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            DateFormField(
              controller: data.coveredSince,
              labelText: l10n.healthCoveredSince,
              hintText: l10n.clientFormDobHint,
              pickerTooltip: l10n.clientFormDobPick,
              firstDate: DateTime(1950),
              lastDate: DateTime(today.year + 1, today.month, today.day),
              validator: (value) =>
                  value == null ||
                      value.isEmpty ||
                      parseIndianDate(value) != null
                  ? null
                  : l10n.clientFormDobInvalid,
            ),
            gap,
            TextFormField(
              controller: data.previousInsurer,
              decoration: InputDecoration(
                labelText: l10n.healthPreviousInsurer,
              ),
              textCapitalization: TextCapitalization.words,
              maxLength: 100,
            ),
            numberField(data.initialWaiting, l10n.healthInitialWaiting),
            gap,
            numberField(
              data.preExistingWaiting,
              l10n.healthPedWaiting,
              max: maxWaitingMonths,
            ),
            gap,
            numberField(
              data.specificWaiting,
              l10n.healthSpecificWaiting,
              max: maxWaitingMonths,
            ),
            gap,
            TextFormField(
              controller: data.coPay,
              decoration: InputDecoration(
                labelText: l10n.healthCoPay,
                suffixText: '%',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) => number(value, max: 100) == null
                  ? null
                  : l10n.healthPercentInvalid,
            ),
            gap,
            TextFormField(
              controller: data.roomRent,
              decoration: InputDecoration(
                labelText: l10n.healthRoomRent,
                hintText: l10n.healthRoomRentHint,
              ),
              textCapitalization: TextCapitalization.sentences,
              maxLength: 100,
            ),
          ],
        ],
      ),
    );
  }
}

/// Adds or edits a member. For a client the name comes from their record
/// ([clientName]); for anyone else name, relation and date of birth are
/// typed.
Future<HealthMember?> showHealthMemberDialog(
  BuildContext context, {
  HealthMember? initial,
  String? clientName,
}) {
  return showDialog<HealthMember>(
    context: context,
    builder: (context) =>
        _HealthMemberDialog(initial: initial, clientName: clientName),
  );
}

class _HealthMemberDialog extends StatefulWidget {
  const _HealthMemberDialog({this.initial, this.clientName});

  final HealthMember? initial;
  final String? clientName;

  @override
  State<_HealthMemberDialog> createState() => _HealthMemberDialogState();
}

class _HealthMemberDialogState extends State<_HealthMemberDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _person = widget.initial?.person;
  late final _name = TextEditingController(text: _person?.name);
  late final _dateOfBirth = TextEditingController(
    text: _person?.dateOfBirth == null
        ? null
        : formatDate(_person!.dateOfBirth!),
  );
  late final _sumInsured = TextEditingController(
    text: widget.initial?.sumInsuredPaise == null
        ? null
        : paiseToInput(widget.initial!.sumInsuredPaise!),
  );
  late final _conditions = TextEditingController(
    text: widget.initial?.conditions,
  );
  late final _cardId = TextEditingController(text: widget.initial?.cardId);
  late FamilyRelation? _relation = _person?.relation;

  bool get _isClient => widget.clientName != null;

  @override
  void dispose() {
    for (final c in [_name, _dateOfBirth, _sumInsured, _conditions, _cardId]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final person = _isClient
        ? _person!
        : InsuredPerson.other(
            name: _name.text.trim(),
            dateOfBirth: parseIndianDate(_dateOfBirth.text)!,
            relation: _relation,
          );
    Navigator.pop(
      context,
      HealthMember(
        person: person,
        sumInsuredPaise: parseRupeesToPaise(_sumInsured.text),
        conditions: cleanOptional(_conditions.text),
        cardId: cleanOptional(_cardId.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = todayInIndia();
    String? required(String? v) =>
        (v == null || v.trim().isEmpty) ? l10n.validationRequired : null;

    return AlertDialog(
      title: Text(widget.clientName ?? l10n.healthMemberTitle),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!_isClient) ...[
                TextFormField(
                  controller: _name,
                  decoration: InputDecoration(labelText: l10n.personName),
                  textCapitalization: TextCapitalization.words,
                  maxLength: 100,
                  validator: required,
                ),
                DropdownButtonFormField<FamilyRelation>(
                  initialValue: _relation,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.healthMemberRelation,
                  ),
                  items: [
                    for (final relation in FamilyRelation.values)
                      DropdownMenuItem(
                        value: relation,
                        child: Text(relation.label(l10n)),
                      ),
                  ],
                  onChanged: (value) => setState(() => _relation = value),
                ),
                const SizedBox(height: 16),
                DateFormField(
                  controller: _dateOfBirth,
                  labelText: l10n.personDob,
                  hintText: l10n.clientFormDobHint,
                  pickerTooltip: l10n.clientFormDobPick,
                  firstDate: DateTime(today.year - 120),
                  lastDate: DateTime(today.year, today.month, today.day),
                  validator: (value) => parseIndianDate(value ?? '') == null
                      ? l10n.clientFormDobInvalid
                      : null,
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _sumInsured,
                decoration: rupeeDecoration(l10n.healthMemberSumInsured),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: optionalAmount(l10n),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _conditions,
                decoration: InputDecoration(
                  labelText: l10n.healthMemberConditions,
                  hintText: l10n.healthMemberConditionsHint,
                ),
                textCapitalization: TextCapitalization.sentences,
                maxLength: 200,
              ),
              TextFormField(
                controller: _cardId,
                decoration: InputDecoration(labelText: l10n.healthCardId),
                maxLength: 30,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.actionOk)),
      ],
    );
  }
}
