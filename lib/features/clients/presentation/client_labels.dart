import '../../../l10n/app_localizations.dart';
import '../domain/client.dart';

extension GenderLabel on Gender {
  String label(AppLocalizations l10n) => switch (this) {
    Gender.male => l10n.genderMale,
    Gender.female => l10n.genderFemale,
    Gender.other => l10n.genderOther,
  };
}

extension FamilyRelationLabel on FamilyRelation {
  String label(AppLocalizations l10n) => switch (this) {
    FamilyRelation.spouse => l10n.relationSpouse,
    FamilyRelation.son => l10n.relationSon,
    FamilyRelation.daughter => l10n.relationDaughter,
    FamilyRelation.father => l10n.relationFather,
    FamilyRelation.mother => l10n.relationMother,
    FamilyRelation.brother => l10n.relationBrother,
    FamilyRelation.sister => l10n.relationSister,
    FamilyRelation.daughterInLaw => l10n.relationDaughterInLaw,
    FamilyRelation.sonInLaw => l10n.relationSonInLaw,
    FamilyRelation.grandson => l10n.relationGrandson,
    FamilyRelation.granddaughter => l10n.relationGranddaughter,
    FamilyRelation.other => l10n.relationOther,
  };
}
