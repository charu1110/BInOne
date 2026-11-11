import '../../../l10n/app_localizations.dart';
import '../../codes/domain/agency_code.dart';
import '../../codes/presentation/code_labels.dart';
import '../domain/motor_rules.dart';
import '../domain/policy.dart';

extension PolicyTypeLabel on PolicyType {
  String label(AppLocalizations l10n) => switch (this) {
    PolicyType.life => l10n.policyTypeLife,
    PolicyType.health => l10n.policyTypeHealth,
    PolicyType.motor => l10n.policyTypeMotor,
    PolicyType.other => l10n.policyTypeOther,
  };
}

extension PremiumPayTypeLabel on PremiumPayType {
  String label(AppLocalizations l10n) => switch (this) {
    PremiumPayType.regular => l10n.payTypeRegular,
    PremiumPayType.limited => l10n.payTypeLimited,
    PremiumPayType.single => l10n.payTypeSingle,
  };
}

extension PaymentModeLabel on PaymentMode {
  String label(AppLocalizations l10n) => switch (this) {
    PaymentMode.yearly => l10n.modeYearly,
    PaymentMode.halfYearly => l10n.modeHalfYearly,
    PaymentMode.quarterly => l10n.modeQuarterly,
    PaymentMode.monthly => l10n.modeMonthly,
  };
}

extension PolicyStatusLabel on PolicyStatus {
  String label(AppLocalizations l10n) => switch (this) {
    PolicyStatus.inForce => l10n.statusInForce,
    PolicyStatus.lapsed => l10n.statusLapsed,
    PolicyStatus.paidUp => l10n.statusPaidUp,
    PolicyStatus.matured => l10n.statusMatured,
    PolicyStatus.surrendered => l10n.statusSurrendered,
    PolicyStatus.claimed => l10n.statusClaimed,
  };
}

extension PolicySourceLabel on PolicySource {
  /// "LIC · TEST123", "Online · PolicyBazaar" or "Agent: Mohan".
  String label(AppLocalizations l10n, List<AgencyCode> codes) {
    switch (kind) {
      case SourceKind.myCode:
        final code = codes.where((c) => c.id == codeId).firstOrNull;
        return code?.shortLabel(l10n) ?? l10n.sourceUnknownCode;
      case SourceKind.online:
        return platform == null
            ? l10n.sourceOnline
            : l10n.sourceOnlineWith(platform!);
      case SourceKind.otherAgent:
        return l10n.sourceAgentLabel(agentName!);
    }
  }
}

extension PolicyKindLabel on Policy {
  /// The plan kind if there is one (e.g. "Pension plan"), else the type —
  /// and for motor the vehicle number ("Motor · PB 10 AB 1234") so a list
  /// shows which vehicle it is.
  String kindLabel(AppLocalizations l10n) {
    final plate = motor?.registrationNumber;
    if (plate != null) {
      return '${type.label(l10n)} · ${formatRegistration(plate)}';
    }
    return kindName ?? type.label(l10n);
  }
}
