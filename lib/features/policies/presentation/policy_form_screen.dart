import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/money.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/date_form_field.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/form_helpers.dart';
import '../../../shared/widgets/search_picker.dart';
import '../../../shared/widgets/section_card.dart';
import '../../../shared/widgets/success_snackbar.dart';
import '../../clients/data/clients_repository.dart';
import '../../clients/domain/client.dart';
import '../../clients/domain/family_rules.dart';
import '../../clients/presentation/client_labels.dart';
import '../../codes/data/codes_repository.dart';
import '../../codes/domain/agency_code.dart';
import '../../codes/domain/code_rules.dart';
import '../../codes/presentation/company_picker.dart';
import '../../scan/scan_banner.dart';
import '../../scan/scan_rules.dart';
import '../data/policies_repository.dart';
import '../domain/motor_details.dart';
import '../domain/paid_up_rules.dart';
import '../domain/plan_kinds.dart';
import '../domain/policy.dart';
import '../domain/policy_rules.dart';
import '../domain/policy_status.dart';
import '../domain/policy_type_fields.dart';
import 'health_form.dart';
import 'motor_form.dart';
import 'paid_up_dialog.dart';
import 'paid_up_summary.dart';
import 'policy_item_dialogs.dart';
import 'policy_labels.dart';
import 'source_picker.dart';
import 'status_style.dart';
import '../../../core/theme/app_icons.dart';

/// Adds a policy for the client [clientId], or edits the policy [policyId].
/// A [draft] from a scanned document pre-fills a new policy.
class PolicyFormScreen extends ConsumerWidget {
  const PolicyFormScreen({super.key, this.policyId, this.clientId, this.draft});

  final String? policyId;
  final String? clientId;
  final ScanDraft? draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final title = policyId == null
        ? l10n.policyFormAddTitle
        : l10n.policyFormEditTitle;
    final policies = ref.watch(policiesProvider);
    final clients = ref.watch(clientsProvider);
    final codes = ref.watch(codesProvider);

    Widget message(Widget body) => Scaffold(
      appBar: AppBar(title: Text(title)),
      body: body,
    );

    if (policies.isLoading || clients.isLoading || codes.isLoading) {
      return message(const Center(child: CircularProgressIndicator()));
    }
    if (policies.hasError || clients.hasError || codes.hasError) {
      return message(
        ErrorState(
          onRetry: () => ref
            ..invalidate(policiesProvider)
            ..invalidate(clientsProvider)
            ..invalidate(codesProvider),
        ),
      );
    }

    final initial = policies.requireValue
        .where((p) => p.id == policyId)
        .firstOrNull;
    if (policyId != null && initial == null) {
      return message(Center(child: Text(l10n.policyNotFound)));
    }
    final proposerId = initial?.clientId ?? clientId;
    if (!clients.requireValue.any((c) => c.id == proposerId)) {
      return message(Center(child: Text(l10n.clientNotFound)));
    }

    return _PolicyForm(
      key: ValueKey(policyId),
      title: title,
      initial: initial,
      draft: policyId == null ? draft : null,
      initialProposerId: proposerId!,
      clients: clients.requireValue,
      codes: codes.requireValue,
      allPolicies: policies.requireValue,
    );
  }
}

enum _InsuredChoice { proposer, someoneElse }

/// Picker result meaning "add a new client".
const _newClientId = '__new__';

class _PolicyForm extends ConsumerStatefulWidget {
  const _PolicyForm({
    super.key,
    required this.title,
    required this.initialProposerId,
    required this.clients,
    required this.codes,
    required this.allPolicies,
    this.initial,
    this.draft,
  });

  final String title;

  /// The client whose page the policy was added from (can be changed).
  final String initialProposerId;
  final List<Client> clients;
  final List<AgencyCode> codes;

  /// Every policy of the agent: for the duplicate-number check and to
  /// suggest the proposer's usual code.
  final List<Policy> allPolicies;
  final Policy? initial;

  /// What a scan read, for a new policy; [initial] is null then.
  final ScanDraft? draft;

  @override
  ConsumerState<_PolicyForm> createState() => _PolicyFormState();
}

class _PolicyFormState extends ConsumerState<_PolicyForm> {
  final _formKey = GlobalKey<FormState>();

  /// The policy being edited, or a scanned draft to start a new one from.
  late final Policy? _initial = widget.initial ?? widget.draft?.policy;
  late final InsuredPerson? _initialInsured = _initial?.insured;

  late final _number = TextEditingController(
    text: _scanMissed(ScanGap.number) ? null : _initial?.policyNumber,
  );
  late final _plan = TextEditingController(text: _initial?.planName);
  late final _uin = TextEditingController(text: _initial?.planUin);
  late final _startDate = TextEditingController(
    text: _initial == null || _scanMissed(ScanGap.startDate)
        ? null
        : formatDate(_initial.startDate),
  );
  late final _premium = TextEditingController(
    text: _initial == null || _scanMissed(ScanGap.premium)
        ? null
        : paiseToInput(_initial.premiumPaise),
  );
  late final _sumAssured = TextEditingController(
    text: _amountText(_initial?.sumAssuredPaise),
  );
  late final _maturityGuaranteed = TextEditingController(
    text: _amountText(_initial?.maturityGuaranteedPaise),
  );
  late final _maturityAt4 = TextEditingController(
    text: _amountText(_initial?.maturityAt4Paise),
  );
  late final _maturityAt8 = TextEditingController(
    text: _amountText(_initial?.maturityAt8Paise),
  );
  late final _pensionAmount = TextEditingController(
    text: _amountText(_initial?.pensionAmountPaise),
  );
  late final _pensionStart = TextEditingController(
    text: _initial?.pensionStartDate == null
        ? null
        : formatDate(_initial!.pensionStartDate!),
  );
  late final _term = TextEditingController(
    text: _initial?.policyTermYears?.toString(),
  );
  late final _ppt = TextEditingController(
    text: _initial?.premiumPayingTermYears?.toString(),
  );
  late final _note = TextEditingController(text: _initial?.note);
  late final _paidUpTo = TextEditingController(
    text: _initial?.paidUpTo == null ? null : formatDate(_initial!.paidUpTo!),
  );

  late CompanyChoice? _company =
      _initial == null || _scanMissed(ScanGap.company)
      ? null
      : (id: _initial.insurerId, name: _initial.insurerName);
  late String _proposerId = widget.initialProposerId;
  late PolicyType _type = _initial?.type ?? PolicyType.life;
  late PickerChoice? _kind = _initial?.kindId == null
      ? null
      : (id: _initial!.kindId!, name: _initial.kindName ?? _initial.kindId!);
  late _InsuredChoice _insuredChoice = _initialInsured == null
      ? _InsuredChoice.proposer
      : _InsuredChoice.someoneElse;

  /// The chosen insured person when it isn't the proposer. Older policies
  /// may hold a typed-in person; new choices are always clients.
  late InsuredPerson? _insured = _initialInsured;

  /// Null until chosen; then [_effectiveMaturityType] picks a default.
  late MaturityType? _maturityType = _initial?.maturityType;
  late PaymentMode _pensionFrequency =
      _initial?.pensionFrequency ?? PaymentMode.monthly;
  late PremiumPayType _payType = _initial?.payType ?? PremiumPayType.regular;
  late PaymentMode? _mode = _initial == null
      ? PaymentMode.yearly
      : _initial.paymentMode;

  /// [PolicyStatus.inForce] = automatic; older "lapsed"/"matured" values
  /// are worked out automatically now too.
  late PolicyStatus _status = switch (_initial?.status) {
    PolicyStatus.paidUp => PolicyStatus.paidUp,
    PolicyStatus.surrendered => PolicyStatus.surrendered,
    PolicyStatus.claimed => PolicyStatus.claimed,
    _ => PolicyStatus.inForce,
  };

  /// First unpaid premium (FUP), typed when marking the policy paid-up.
  late DateTime? _firstUnpaid = _initial?.firstUnpaidPremium;
  late final List<Nominee> _nominees = [...?_initial?.nominees];
  late final List<Rider> _riders = [...?_initial?.riders];
  late final List<SurvivalBenefit> _benefits = [...?_initial?.survivalBenefits];
  // A scanned draft has no source yet: "who sold it" is asked on save.
  late PolicySource? _source = widget.initial?.source;

  /// Health-only parts: members, bonus, waiting periods, limits.
  late final _health = HealthFormData(
    _initial?.health,
    olderInsured: _initial?.type == PolicyType.health ? _initialInsured : null,
  );

  /// Motor-only parts: vehicle, cover parts, IDV, NCB, add-ons.
  late final _motor = MotorFormData(_initial?.motor);
  bool _saving = false;

  bool get _isEditing => widget.initial != null;

  /// The scan didn't find this required field: it stays empty, not a guess.
  bool _scanMissed(ScanGap gap) => widget.draft?.gaps.contains(gap) ?? false;

  static String? _amountText(int? paise) =>
      paise == null ? null : paiseToInput(paise);

  @override
  void initState() {
    super.initState();
    // The "Matures on" hint follows the start date and term as they're typed.
    _startDate.addListener(_refresh);
    _term.addListener(_refresh);
    // "Switch to Regular pay" shows as soon as the paying term equals it.
    _ppt.addListener(_refresh);
    // "Next due will be …" follows the last-paid date and premium.
    _paidUpTo.addListener(_refresh);
    _premium.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    for (final controller in [
      _number,
      _plan,
      _uin,
      _startDate,
      _premium,
      _sumAssured,
      _maturityGuaranteed,
      _maturityAt4,
      _maturityAt8,
      _pensionAmount,
      _pensionStart,
      _term,
      _ppt,
      _note,
      _paidUpTo,
    ]) {
      controller.dispose();
    }
    _health.dispose();
    _motor.dispose();
    super.dispose();
  }

  Client? _clientById(String? id) =>
      widget.clients.where((c) => c.id == id).firstOrNull;

  /// The insured person's name, for showing the current choice.
  String? get _insuredName => switch (_insured) {
    null => null,
    InsuredPerson(:final clientId?) => _clientById(clientId)?.name,
    InsuredPerson(:final name) => name,
  };

  /// Asks for a client — the proposer's family first, then everyone else
  /// A–Z — or "Add new client", which opens the client form and comes back
  /// with the new client. Returns the chosen client's id.
  Future<String?> _pickClient({String? excludeId}) async {
    final l10n = AppLocalizations.of(context);
    final family = familyOf(_clientById(_proposerId)!, widget.clients);
    final familyIds = {for (final c in family?.everyone ?? <Client>[]) c.id};
    int byName(Client a, Client b) =>
        a.name.toLowerCase().compareTo(b.name.toLowerCase());
    final others = widget.clients.where((c) => c.id != excludeId).toList();
    final ordered = [
      ...others.where((c) => familyIds.contains(c.id)).toList()..sort(byName),
      ...others.where((c) => !familyIds.contains(c.id)).toList()..sort(byName),
    ];

    final choice = await showSearchPicker(
      context,
      searchHint: l10n.clientPickerSearch,
      items: [for (final c in ordered) (id: c.id!, name: c.name)],
      action: (
        id: _newClientId,
        label: l10n.clientPickerAddNew,
        icon: AppIcons.personAddAlt,
      ),
    );
    if (choice == null || !mounted) return null;
    if (choice.id != _newClientId) return choice.id;
    return context.push<String>(AppRoutes.clientNewForResult);
  }

  Future<void> _changeProposer() async {
    final id = await _pickClient();
    if (id != null) setState(() => _proposerId = id);
  }

  Future<void> _pickInsured(FormFieldState<void> field) async {
    final id = await _pickClient(excludeId: _proposerId);
    if (id == null) return;
    setState(() => _insured = InsuredPerson.client(id));
    field.didChange(null);
  }

  /// Picks a plan kind for life/health (listed or typed in).
  Future<void> _pickKind(FormFieldState<void> field) async {
    final l10n = AppLocalizations.of(context);
    final choice = await showSearchPicker(
      context,
      searchHint: l10n.policyFormKindSearch,
      items: [for (final k in planKindsFor(_type)) (id: k.id, name: k.name)],
      typedId: customKindId,
    );
    if (choice == null || !mounted) return;
    setState(() => _kind = choice);
    field.didChange(null);
  }

  /// Choosing Life or Health asks for the plan kind straight away.
  Future<void> _selectType(PolicyType type, FormFieldState<void>? field) async {
    if (type == _type) return;
    setState(() {
      _type = type;
      _kind = null;
    });
    if (hasPlanKinds(type) && field != null) await _pickKind(field);
  }

  /// Regular pay for types that don't offer a choice (they renew yearly).
  PremiumPayType get _effectivePayType =>
      _fields.payType ? _payType : PremiumPayType.regular;

  PolicyTypeFields get _fields => fieldsFor(_type, _kind?.id);

  /// Motor policies need a nominee only for the owner-driver accident
  /// cover, which pays out to them.
  bool get _showNominees =>
      _fields.nominees ||
      (_fields.motorDetails && _motor.parts[MotorPart.ownerDriverPa]!.included);

  /// ULIPs are market-linked, so they default to non-guaranteed.
  MaturityType get _effectiveMaturityType =>
      _maturityType ??
      (_kind?.id == 'ulip'
          ? MaturityType.nonGuaranteed
          : MaturityType.guaranteed);

  /// The policy as typed, with "paid up to" filled in: what the agent
  /// entered, or — if left empty — the latest due date so far (client is
  /// up to date).
  Policy _buildPolicy(PolicySource source) {
    final policy = _buildPolicyFields(source);
    if (policy.paymentMode == null) return policy;
    final paidUpTo =
        parseIndianDate(_paidUpTo.text) ??
        latestDueOnOrBefore(policy, todayInIndia());
    return paidUpTo == null ? policy : policy.copyWith(paidUpTo: paidUpTo);
  }

  Policy _buildPolicyFields(PolicySource source) {
    // Parts hidden for this type / plan kind are saved as empty, so e.g. a
    // health policy never keeps riders typed while "Life" was selected.
    final fields = _fields;
    final payType = _effectivePayType;
    final isSingle = payType == PremiumPayType.single;
    final initial = _initial;
    final maturityType = _effectiveMaturityType;
    final isGuaranteed =
        fields.maturity && maturityType == MaturityType.guaranteed;
    final isNonGuaranteed =
        fields.maturity && maturityType == MaturityType.nonGuaranteed;
    return Policy(
      id: initial?.id,
      clientId: _proposerId,
      insurerId: _company!.id,
      insurerName: _company!.name,
      policyNumber: normalizeCodeNumber(_number.text),
      planName: cleanOptional(_plan.text),
      planUin: cleanOptional(_uin.text)?.toUpperCase(),
      type: _type,
      kindId: hasPlanKinds(_type) ? _kind?.id : null,
      kindName: hasPlanKinds(_type) ? _kind?.name : null,
      status: _status,
      startDate: parseIndianDate(_startDate.text)!,
      premiumPaise: parseRupeesToPaise(_premium.text)!,
      payType: payType,
      paymentMode: isSingle ? null : _mode,
      premiumPayingTermYears: payType == PremiumPayType.limited
          ? int.parse(_ppt.text)
          : null,
      policyTermYears: fields.term ? int.tryParse(_term.text) : null,
      sumAssuredPaise: fields.cover == CoverKind.none
          ? null
          : parseRupeesToPaise(_sumAssured.text),
      maturityType: fields.maturity ? maturityType : null,
      maturityGuaranteedPaise: isGuaranteed
          ? parseRupeesToPaise(_maturityGuaranteed.text)
          : null,
      maturityAt4Paise: isNonGuaranteed
          ? parseRupeesToPaise(_maturityAt4.text)
          : null,
      maturityAt8Paise: isNonGuaranteed
          ? parseRupeesToPaise(_maturityAt8.text)
          : null,
      pensionAmountPaise: fields.pension
          ? parseRupeesToPaise(_pensionAmount.text)
          : null,
      pensionFrequency: fields.pension ? _pensionFrequency : null,
      pensionStartDate: fields.pension
          ? parseIndianDate(_pensionStart.text)
          : null,
      // Not typed in the form; kept as they were (filled by document
      // scanning later).
      bonusAccruedPaise: initial?.bonusAccruedPaise,
      loanPaise: initial?.loanPaise,
      surrenderValuePaise: initial?.surrenderValuePaise,
      valuesAsOn: initial?.valuesAsOn,
      // Health policies list their members instead of one insured person.
      insured:
          fields.healthDetails ||
              fields.motorDetails ||
              _insuredChoice == _InsuredChoice.proposer
          ? null
          : _insured,
      motor: fields.motorDetails ? _motor.build() : null,
      health: fields.healthDetails
          ? _health.build(withDeductible: fields.deductible)
          : null,
      nominees: _showNominees ? List.of(_nominees) : const [],
      riders: fields.riders ? List.of(_riders) : const [],
      survivalBenefits: fields.survivalBenefits
          ? (List.of(_benefits)..sort((a, b) => a.date.compareTo(b.date)))
          : const [],
      source: source,
      firstUnpaidPremium: _status == PolicyStatus.paidUp ? _firstUnpaid : null,
      // Past years from renewals are kept when the policy is edited.
      history: initial?.history ?? const [],
      note: cleanOptional(_note.text),
    );
  }

  /// The policy as typed so far, for previews (e.g. paid-up facts); null
  /// while required fields are still empty.
  Policy? _previewPolicy() {
    if (_company == null ||
        parseIndianDate(_startDate.text) == null ||
        parseRupeesToPaise(_premium.text) == null ||
        (_effectivePayType == PremiumPayType.limited &&
            int.tryParse(_ppt.text) == null)) {
      return null;
    }
    return _buildPolicy(_source ?? const PolicySource.online());
  }

  /// Choosing "Paid-up" asks when premiums stopped; cancelling keeps the
  /// status as it was.
  Future<void> _markPaidUp() async {
    final preview = _previewPolicy();
    final dates = await askPaidUpDates(
      context,
      lastPaid:
          parseIndianDate(_paidUpTo.text) ??
          (preview == null
              ? null
              : latestDueOnOrBefore(preview, todayInIndia())),
      firstUnpaid: _firstUnpaid,
      usualFirstUnpaid: (lastPaid) => preview == null
          ? null
          : nextUnpaidDue(preview.copyWith(paidUpTo: lastPaid)),
    );
    if (dates == null || !mounted) return;
    setState(() {
      _paidUpTo.text = formatDate(dates.lastPaid);
      _firstUnpaid = dates.firstUnpaid;
      _status = PolicyStatus.paidUp;
    });
  }

  /// Asks "who sold this policy?", listing first the codes this client's
  /// other policies were sold under.
  Future<PolicySource?> _askSource() => showSourcePicker(
    context,
    codes: widget.codes,
    preferredCodeIds: [
      for (final source in distinctSources(
        policiesOfClient(widget.allPolicies, _proposerId),
      ))
        ?source.codeId,
    ],
  );

  Future<void> _pickSource() async {
    final source = await _askSource();
    if (source != null) setState(() => _source = source);
  }

  /// Fills the payout list from a pattern the agent enters once. Needs the
  /// start date, term and sum assured to work out dates and amounts.
  Future<void> _fillPayoutsByPattern() async {
    final l10n = AppLocalizations.of(context);
    final start = parseIndianDate(_startDate.text);
    final term = int.tryParse(_term.text);
    final sumAssured = parseRupeesToPaise(_sumAssured.text);
    if (start == null || term == null || sumAssured == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.payoutPatternNeeds)));
      return;
    }

    final pattern = await showPayoutPatternDialog(context);
    if (pattern == null) return;
    setState(() {
      _benefits
        ..clear()
        ..addAll(
          survivalBenefitsByPattern(
            startDate: start,
            termYears: term,
            firstAfterYears: pattern.firstAfterYears,
            everyYears: pattern.everyYears,
            percentOfSumAssured: pattern.percent,
            sumAssuredPaise: sumAssured,
          ),
        );
    });
  }

  Future<void> _save() async {
    if (!validateAndShowFirstError(_formKey)) return;

    // New policies ask "who sold it?" last, as a pop-up.
    final source = _source ?? await _askSource();
    if (source == null || !mounted) return;

    final policy = _buildPolicy(source);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      final policies = await ref.read(policiesRepositoryProvider.future);
      final id = await policies.save(policy);
      showSuccess(
        messenger,
        _isEditing ? l10n.savedPolicy : l10n.savedPolicyNew,
      );
      if (!mounted) return;
      _isEditing
          ? context.pop()
          : context.pushReplacement(AppRoutes.policyDetails(id));
    } catch (_) {
      _showError();
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final policy = _initial!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.policyFormDeleteTitle),
        content: Text(
          l10n.policyFormDeleteMessage(policy.insurerName, policy.policyNumber),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _saving = true);
    try {
      final repository = await ref.read(policiesRepositoryProvider.future);
      await repository.delete(policy.id!);
      if (mounted) context.go(AppRoutes.clientDetails(policy.clientId));
    } catch (_) {
      _showError();
    }
  }

  void _showError() {
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).errorNoConnection)),
    );
  }

  String? _required(String? value) => (value == null || value.trim().isEmpty)
      ? AppLocalizations.of(context).validationRequired
      : null;

  String? _validateNumber(String? value) {
    final required = _required(value);
    if (required != null) return required;
    final company = _company;
    if (company != null &&
        isDuplicatePolicyNumber(
          existing: widget.allPolicies,
          insurerName: company.name,
          policyNumber: value!,
          editingId: _initial?.id,
        )) {
      return AppLocalizations.of(context)
          .policyFormDuplicateNumber(company.name);
    }
    return null;
  }

  String? _years(String? value, {required bool isRequired}) {
    final l10n = AppLocalizations.of(context);
    final text = value?.trim() ?? '';
    if (text.isEmpty) return isRequired ? l10n.validationRequired : null;
    final years = int.tryParse(text);
    return years == null || years < 1 || years > 100
        ? l10n.policyFormYearsInvalid
        : null;
  }

  Widget _amountField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      decoration: rupeeDecoration(label),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: optionalAmount(AppLocalizations.of(context)),
    );
  }

  String? _validatePpt(String? value) {
    final error = _years(value, isRequired: true);
    if (error != null) return error;
    final l10n = AppLocalizations.of(context);
    return switch (limitedPayTermProblem(
      payingYears: int.parse(value!),
      policyTermYears: int.tryParse(_term.text),
    )) {
      PayTermProblem.longerThanTerm => l10n.policyFormPptTooLong,
      PayTermProblem.sameAsTerm => l10n.policyFormPptSameAsTerm,
      null => null,
    };
  }

  /// "Next due will be …" under the last-paid date, so the agent sees
  /// what the date means; null until the premium details are filled in.
  Widget? _nextDuePreview(BuildContext context) {
    final preview = _previewPolicy();
    if (preview == null || preview.paymentMode == null) return null;
    final l10n = AppLocalizations.of(context);
    final tone = Tone.of(context, AppColors.info);
    final next = nextUnpaidDue(preview);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(
            AppIcons.eventAvailableOutlined,
            size: 18,
            color: tone.onContainer,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              next == null
                  ? l10n.policyFormNoMoreDues
                  : l10n.policyFormNextDuePreview(formatDate(next)),
              style: TextStyle(
                color: tone.onContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The client whose family the nominee usually comes from: the insured
  /// person if they're a client, else the proposer.
  Client? get _nomineeBase {
    final insuredId =
        _insuredChoice == _InsuredChoice.someoneElse &&
            !_fields.healthDetails &&
            !_fields.motorDetails
        ? _insured?.clientId
        : _proposerId;
    return _clientById(insuredId);
  }

  /// "Is the nominee one of the family?" first (when there is a family);
  /// picking someone fills in their name, birth date and — when it can be
  /// told — their relation to the insured.
  Future<Nominee?> _addNominee() async {
    final share = remainingSharePercent(_nominees);
    final typedInsured =
        _insuredChoice == _InsuredChoice.someoneElse &&
        _insured?.clientId == null &&
        !_fields.healthDetails &&
        !_fields.motorDetails;
    final base = _nomineeBase ?? _clientById(_proposerId);
    final taken = {for (final n in _nominees) n.name.toLowerCase()};
    final choices = base == null
        ? const <Client>[]
        : [
            // A typed insured person isn't a client: the proposer can be
            // their nominee too.
            if (typedInsured) base,
            ...familyNomineeChoices(base, widget.clients),
          ].where((c) => !taken.contains(c.name.toLowerCase())).toList();
    if (choices.isEmpty) {
      return showNomineeDialog(context, suggestedShare: share);
    }
    final choice = await askFamilyNominee(
      context,
      choices: choices,
      relationOf: (person) =>
          typedInsured ? null : relationToInsured(person, insured: base!),
    );
    if (!mounted) return null;
    return switch (choice) {
      null => null,
      SomeoneElseNominee() => showNomineeDialog(context, suggestedShare: share),
      FamilyMemberNominee(:final person) => showNomineeDialog(
        context,
        suggestedShare: share,
        initial: Nominee(
          name: person.name,
          sharePercent: share,
          relation: typedInsured
              ? null
              : relationToInsured(person, insured: base!),
          dateOfBirth: person.dateOfBirth,
        ),
      ),
    };
  }

  bool get _pptSameAsTerm {
    final ppt = int.tryParse(_ppt.text);
    return ppt != null &&
        limitedPayTermProblem(
              payingYears: ppt,
              policyTermYears: int.tryParse(_term.text),
            ) ==
            PayTermProblem.sameAsTerm;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = todayInIndia();
    const gap = SizedBox(height: 16);
    final fields = _fields;
    final payType = _effectivePayType;
    final isSingle = payType == PremiumPayType.single;
    final proposerName = _clientById(_proposerId)?.name ?? '';
    final start = parseIndianDate(_startDate.text);
    final term = int.tryParse(_term.text);
    final maturesOn = start == null || term == null || term < 1
        ? null
        : addYears(start, term);

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: theme.textTheme.labelLarge),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: l10n.policyFormDelete,
              onPressed: _saving ? null : _delete,
              icon: const Icon(AppIcons.deleteOutline),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.draft case final draft?) ...[
                ScanDraftBanner(draft: draft),
                gap,
              ],
              Text(
                l10n.policyFormRequiredHint,
                style: theme.textTheme.bodySmall,
              ),
              gap,
              SectionCard(
                key: const ValueKey('people'),
                title: l10n.policyFormSectionPeople,
                icon: AppIcons.peopleOutline,
                color: AppColors.people,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.policyFormProposerLabel,
                        suffixIcon: TextButton(
                          onPressed: _changeProposer,
                          child: Text(l10n.clientFormChange),
                        ),
                      ),
                      child: Text(proposerName),
                    ),
                    if (!fields.healthDetails && !fields.motorDetails) ...[
                      gap,
                      label(l10n.policyFormInsured),
                      SegmentedButton<_InsuredChoice>(
                        segments: [
                          ButtonSegment(
                            value: _InsuredChoice.proposer,
                            label: Text(l10n.policyFormInsuredSame),
                          ),
                          ButtonSegment(
                            value: _InsuredChoice.someoneElse,
                            label: Text(l10n.policyFormInsuredOther),
                          ),
                        ],
                        selected: {_insuredChoice},
                        onSelectionChanged: (selection) =>
                            setState(() => _insuredChoice = selection.single),
                      ),
                      if (_insuredChoice == _InsuredChoice.someoneElse) ...[
                        gap,
                        FormField<void>(
                          validator: (_) => _insured == null
                              ? l10n.policyFormChooseClient
                              : null,
                          builder: (field) => InkWell(
                            onTap: () => _pickInsured(field),
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: l10n.policyFormInsuredPick,
                                errorText: field.errorText,
                                suffixIcon: const Icon(AppIcons.arrowDropDown),
                              ),
                              isEmpty: _insured == null,
                              child: Text(_insuredName ?? ''),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
              if (fields.healthDetails)
                HealthMembersCard(
                  key: const ValueKey('members'),
                  data: _health,
                  clients: widget.clients,
                  proposerId: _proposerId,
                  pickClient: _pickClient,
                  onChanged: _refresh,
                ),
              SectionCard(
                key: const ValueKey('plan'),
                title: l10n.policyFormSectionPlan,
                icon: _type.icon,
                color: _type.color,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FormField<CompanyChoice>(
                      initialValue: _company,
                      validator: (value) =>
                          value == null ? l10n.codeFormCompanyRequired : null,
                      builder: (field) => InkWell(
                        onTap: () async {
                          final choice = await showCompanyPicker(context);
                          if (choice == null) return;
                          setState(() => _company = choice);
                          field.didChange(choice);
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: l10n.policyFormCompany,
                            errorText: field.errorText,
                            suffixIcon: const Icon(AppIcons.arrowDropDown),
                          ),
                          isEmpty: field.value == null,
                          child: Text(field.value?.name ?? ''),
                        ),
                      ),
                    ),
                    gap,
                    TextFormField(
                      controller: _number,
                      decoration: InputDecoration(
                        labelText: l10n.policyFormNumber,
                      ),
                      textCapitalization: TextCapitalization.characters,
                      maxLength: 40,
                      validator: _validateNumber,
                    ),
                    label(l10n.policyFormType),
                    // The plan kind (e.g. pension) belongs to the type, so both sit
                    // in one field: choosing Life/Health opens the kind picker.
                    FormField<void>(
                      validator: (_) => hasPlanKinds(_type) && _kind == null
                          ? l10n.policyFormKindRequired
                          : null,
                      builder: (field) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _ChoiceRow<PolicyType>(
                            values: PolicyType.values,
                            selected: _type,
                            labelOf: (type) => type.label(l10n),
                            colorOf: (type) => type.color,
                            onSelected: (type) => _selectType(type, field),
                          ),
                          if (hasPlanKinds(_type)) ...[
                            gap,
                            InkWell(
                              onTap: () => _pickKind(field),
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  labelText: l10n.policyFormKind,
                                  errorText: field.errorText,
                                  suffixIcon: const Icon(
                                    AppIcons.arrowDropDown,
                                  ),
                                ),
                                isEmpty: _kind == null,
                                child: Text(_kind?.name ?? ''),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    gap,
                    TextFormField(
                      controller: _plan,
                      decoration: InputDecoration(
                        labelText: l10n.policyFormPlan,
                      ),
                      textCapitalization: TextCapitalization.words,
                      maxLength: 100,
                    ),
                    TextFormField(
                      controller: _uin,
                      decoration: InputDecoration(
                        labelText: l10n.policyFormUin,
                        hintText: l10n.policyFormUinHint,
                      ),
                      textCapitalization: TextCapitalization.characters,
                      maxLength: 30,
                    ),
                  ],
                ),
              ),
              if (fields.motorDetails)
                MotorVehicleCard(
                  key: const ValueKey('vehicle'),
                  data: _motor,
                  onChanged: _refresh,
                ),
              SectionCard(
                key: const ValueKey('premium'),
                title: l10n.policyFormSectionPremium,
                icon: AppIcons.currencyRupee,
                color: AppColors.money,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DateFormField(
                      controller: _startDate,
                      labelText: l10n.policyFormStartDate,
                      hintText: l10n.clientFormDobHint,
                      pickerTooltip: l10n.clientFormDobPick,
                      firstDate: DateTime(1950),
                      lastDate: DateTime(
                        today.year + 1,
                        today.month,
                        today.day,
                      ),
                      validator: (value) => parseIndianDate(value ?? '') == null
                          ? l10n.clientFormDobInvalid
                          : null,
                    ),
                    if (fields.payType) ...[
                      gap,
                      label(l10n.policyFormPayType),
                      _ChoiceRow<PremiumPayType>(
                        values: PremiumPayType.values,
                        selected: _payType,
                        labelOf: (type) => type.label(l10n),
                        onSelected: (type) => setState(() {
                          _payType = type;
                          _mode ??= PaymentMode.yearly;
                        }),
                      ),
                    ],
                    if (!isSingle) ...[
                      gap,
                      label(l10n.policyFormMode),
                      _ChoiceRow<PaymentMode>(
                        values: PaymentMode.values,
                        selected: _mode,
                        labelOf: (mode) => mode.label(l10n),
                        onSelected: (mode) => setState(() => _mode = mode),
                      ),
                    ],
                    gap,
                    TextFormField(
                      controller: _premium,
                      decoration: rupeeDecoration(
                        isSingle
                            ? l10n.policyFormPremiumSingle
                            : l10n.policyFormPremium,
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: requiredAmount(l10n),
                    ),
                    if (fields.term) ...[
                      gap,
                      TextFormField(
                        controller: _term,
                        decoration: InputDecoration(
                          labelText: l10n.policyFormTerm,
                          helperText: maturesOn == null || !fields.maturity
                              ? null
                              : l10n.policyFormMaturesOn(formatDate(maturesOn)),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) => _years(value, isRequired: false),
                      ),
                    ],
                    if (payType == PremiumPayType.limited) ...[
                      gap,
                      TextFormField(
                        controller: _ppt,
                        decoration: InputDecoration(
                          labelText: l10n.policyFormPpt,
                          helperText: l10n.policyFormPptHelp,
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: _validatePpt,
                      ),
                      if (_pptSameAsTerm)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () => setState(() {
                              _payType = PremiumPayType.regular;
                              _ppt.clear();
                            }),
                            icon: const Icon(AppIcons.swapHoriz),
                            label: Text(l10n.policyFormSwitchToRegular),
                          ),
                        ),
                    ],
                    if (!isSingle) ...[
                      gap,
                      DateFormField(
                        controller: _paidUpTo,
                        labelText: l10n.policyFormPaidUpTo,
                        hintText: l10n.clientFormDobHint,
                        helperText: l10n.policyFormPaidUpToHelp,
                        pickerTooltip: l10n.clientFormDobPick,
                        firstDate: DateTime(1950),
                        lastDate: DateTime(2150),
                        validator: (value) =>
                            value == null ||
                                value.isEmpty ||
                                parseIndianDate(value) != null
                            ? null
                            : l10n.clientFormDobInvalid,
                      ),
                      ?_nextDuePreview(context),
                    ],
                  ],
                ),
              ),
              if (fields.motorDetails)
                MotorPartsCard(
                  key: const ValueKey('motorParts'),
                  data: _motor,
                  startDate: start,
                  onChanged: _refresh,
                ),
              if (fields.cover != CoverKind.none ||
                  fields.maturity ||
                  fields.pension)
                SectionCard(
                  key: const ValueKey('cover'),
                  title: l10n.policyFormSectionCover,
                  icon: AppIcons.savingsOutlined,
                  color: AppColors.success,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (fields.cover != CoverKind.none) ...[
                        _amountField(
                          _sumAssured,
                          fields.cover == CoverKind.sumInsured
                              ? l10n.policyFormSumInsured
                              : l10n.policyFormSumAssured,
                        ),
                      ],
                      if (fields.healthDetails)
                        HealthCoverFields(
                          data: _health,
                          withDeductible: fields.deductible,
                          onChanged: _refresh,
                        ),
                      if (fields.maturity) ...[
                        gap,
                        label(l10n.policyFormMaturityType),
                        SegmentedButton<MaturityType>(
                          segments: [
                            ButtonSegment(
                              value: MaturityType.guaranteed,
                              label: Text(l10n.maturityGuaranteed),
                            ),
                            ButtonSegment(
                              value: MaturityType.nonGuaranteed,
                              label: Text(l10n.maturityNonGuaranteed),
                            ),
                          ],
                          selected: {_effectiveMaturityType},
                          onSelectionChanged: (selection) =>
                              setState(() => _maturityType = selection.single),
                        ),
                        gap,
                        if (_effectiveMaturityType == MaturityType.guaranteed)
                          _amountField(
                            _maturityGuaranteed,
                            l10n.policyFormMaturityGuaranteed,
                          )
                        else ...[
                          _amountField(
                            _maturityAt4,
                            l10n.policyFormMaturityAt4,
                          ),
                          gap,
                          _amountField(
                            _maturityAt8,
                            l10n.policyFormMaturityAt8,
                          ),
                        ],
                      ],
                      if (fields.pension) ...[
                        gap,
                        _amountField(
                          _pensionAmount,
                          l10n.policyFormPensionAmount,
                        ),
                        gap,
                        label(l10n.policyFormPensionFrequency),
                        _ChoiceRow<PaymentMode>(
                          values: PaymentMode.values,
                          selected: _pensionFrequency,
                          labelOf: (mode) => mode.label(l10n),
                          onSelected: (mode) =>
                              setState(() => _pensionFrequency = mode),
                        ),
                        gap,
                        DateFormField(
                          controller: _pensionStart,
                          labelText: l10n.policyFormPensionStart,
                          hintText: l10n.clientFormDobHint,
                          pickerTooltip: l10n.clientFormDobPick,
                          firstDate: DateTime(1950),
                          lastDate: DateTime(2150),
                          validator: (value) =>
                              value == null ||
                                  value.isEmpty ||
                                  parseIndianDate(value) != null
                              ? null
                              : l10n.clientFormDobInvalid,
                        ),
                      ],
                    ],
                  ),
                ),
              if (fields.healthDetails)
                HealthWaitingCard(
                  key: const ValueKey('waiting'),
                  data: _health,
                  onChanged: _refresh,
                ),
              if (fields.survivalBenefits)
                SectionCard(
                  key: const ValueKey('benefits'),
                  title: l10n.policyFormBenefits,
                  icon: AppIcons.eventRepeat,
                  color: AppColors.info,
                  child: _ItemsSection<SurvivalBenefit>(
                    addLabel: l10n.policyFormAddBenefit,
                    items: _benefits,
                    titleOf: (b) => formatRupees(b.amountPaise),
                    subtitleOf: (b) => formatDate(b.date),
                    onAdd: () => showBenefitDialog(context),
                    onEdit: (b) => showBenefitDialog(context, initial: b),
                    onChanged: _refresh,
                    extraAction: TextButton.icon(
                      onPressed: _fillPayoutsByPattern,
                      icon: const Icon(AppIcons.autoAwesomeOutlined),
                      label: Text(l10n.payoutPatternButton),
                    ),
                  ),
                ),
              if (_showNominees)
                SectionCard(
                  key: const ValueKey('nominees'),
                  title: l10n.policyFormNominees,
                  icon: AppIcons.diversity1Outlined,
                  color: AppColors.family,
                  child: _ItemsSection<Nominee>(
                    addLabel: l10n.policyFormAddNominee,
                    items: _nominees,
                    titleOf: (n) => n.name,
                    subtitleOf: (n) => [
                      ?n.relation?.label(l10n),
                      l10n.nomineeSummary(n.sharePercent),
                      if (n.appointeeName != null)
                        l10n.nomineeAppointeeSummary(n.appointeeName!),
                    ].join(' · '),
                    onAdd: _addNominee,
                    onEdit: (n) => showNomineeDialog(
                      context,
                      initial: n,
                      suggestedShare: n.sharePercent,
                    ),
                    onChanged: _refresh,
                    validator: () => nomineeSharesAreValid(_nominees)
                        ? null
                        : l10n.nomineeSharesInvalid(
                            totalSharePercent(_nominees),
                          ),
                  ),
                ),
              if (fields.riders)
                SectionCard(
                  key: const ValueKey('riders'),
                  title: l10n.policyFormRiders,
                  icon: AppIcons.addModeratorOutlined,
                  color: AppColors.motor,
                  child: _ItemsSection<Rider>(
                    addLabel: l10n.policyFormAddRider,
                    items: _riders,
                    titleOf: (r) => r.name,
                    subtitleOf: (r) => [
                      if (r.coverPaise != null) formatRupees(r.coverPaise!),
                      if (r.premiumPaise != null) formatRupees(r.premiumPaise!),
                    ].join(' · '),
                    onAdd: () => showRiderDialog(context),
                    onEdit: (r) => showRiderDialog(context, initial: r),
                    onChanged: _refresh,
                  ),
                ),
              SectionCard(
                key: const ValueKey('status'),
                title: l10n.policyFormSectionStatus,
                icon: AppIcons.tune,
                color: AppColors.neutral,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    label(l10n.policyFormStatus),
                    _ChoiceRow<PolicyStatus>(
                      values: const [
                        PolicyStatus.inForce,
                        PolicyStatus.paidUp,
                        PolicyStatus.surrendered,
                        PolicyStatus.claimed,
                      ],
                      selected: _status,
                      labelOf: (status) => status == PolicyStatus.inForce
                          ? l10n.statusAuto
                          : status.label(l10n),
                      colorOf: (status) => status == PolicyStatus.inForce
                          ? AppColors.success
                          : AppColors.neutral,
                      onSelected: (status) => status == PolicyStatus.paidUp
                          ? _markPaidUp()
                          : setState(() => _status = status),
                    ),
                    const SizedBox(height: 6),
                    Text(l10n.statusAutoHelp, style: theme.textTheme.bodySmall),
                    if (_status == PolicyStatus.paidUp)
                      if (_previewPolicy() case final preview?)
                        if (paidUpFacts(preview) case final facts?) ...[
                          gap,
                          PaidUpSummary(facts: facts, today: today),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: _markPaidUp,
                              icon: const Icon(AppIcons.editCalendarOutlined),
                              label: Text(l10n.paidUpChangeDates),
                            ),
                          ),
                        ],
                    gap,
                    TextFormField(
                      controller: _note,
                      decoration: InputDecoration(
                        labelText: l10n.policyFormNote,
                      ),
                      textCapitalization: TextCapitalization.sentences,
                      maxLines: 3,
                      minLines: 1,
                      maxLength: 1000,
                    ),
                    if (_source != null) ...[
                      gap,
                      InputDecorator(
                        decoration: InputDecoration(
                          labelText: l10n.policyFormSource,
                          suffixIcon: TextButton(
                            onPressed: _pickSource,
                            child: Text(l10n.clientFormChange),
                          ),
                        ),
                        child: Text(_source!.label(l10n, widget.codes)),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.actionSave),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A wrapping row of chips where exactly one value is selected.
class _ChoiceRow<T> extends StatelessWidget {
  const _ChoiceRow({
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.colorOf,
  });

  final List<T> values;
  final T? selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelected;

  /// Optional colour per value for the selected chip, e.g. by policy type.
  final Color Function(T)? colorOf;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final value in values)
          ChoiceChip(
            label: Text(labelOf(value)),
            selected: value == selected,
            selectedColor: colorOf == null
                ? null
                : Tone.of(context, colorOf!(value)).container,
            onSelected: (_) => onSelected(value),
          ),
      ],
    );
  }
}

/// A titled list (nominees, riders, payouts) with add, edit (tap) and
/// remove. Edits [items] in place, then calls [onChanged].
class _ItemsSection<T> extends StatelessWidget {
  const _ItemsSection({
    required this.addLabel,
    required this.items,
    required this.titleOf,
    required this.subtitleOf,
    required this.onAdd,
    required this.onEdit,
    required this.onChanged,
    this.validator,
    this.extraAction,
  });

  final String addLabel;
  final List<T> items;
  final String Function(T) titleOf;
  final String Function(T) subtitleOf;
  final Future<T?> Function() onAdd;
  final Future<T?> Function(T) onEdit;
  final VoidCallback onChanged;

  /// Checks the whole list (e.g. nominee shares); null when fine.
  final String? Function()? validator;

  /// Another button next to "Add", e.g. the payout pattern quick-fill.
  final Widget? extraAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return FormField<void>(
      validator: (_) => validator?.call(),
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (index, item) in items.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(titleOf(item)),
              subtitle: Text(subtitleOf(item)),
              onTap: () async {
                final edited = await onEdit(item);
                if (edited == null) return;
                items[index] = edited;
                onChanged();
                field.didChange(null);
              },
              trailing: IconButton(
                tooltip: l10n.actionRemove,
                icon: const Icon(AppIcons.close),
                onPressed: () {
                  items.removeAt(index);
                  onChanged();
                  field.didChange(null);
                },
              ),
            ),
          Wrap(
            children: [
              TextButton.icon(
                onPressed: () async {
                  final added = await onAdd();
                  if (added == null) return;
                  items.add(added);
                  onChanged();
                  field.didChange(null);
                },
                icon: const Icon(AppIcons.add),
                label: Text(addLabel),
              ),
              ?extraAction,
            ],
          ),
          if (field.errorText != null)
            Text(
              field.errorText!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
        ],
      ),
    );
  }
}
