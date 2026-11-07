enum InsurerCategory { life, general, health }

class Insurer {
  const Insurer(this.id, this.name, this.category);

  /// Stable key stored with records; never change an existing id, even if the
  /// company is renamed — update [name] instead.
  final String id;
  final String name;
  final InsurerCategory category;
}

/// Id used when the agent types a company that isn't in [insurers].
const otherInsurerId = 'other';

/// Insurers registered in India. Companies merge and rebrand often, so review
/// this list periodically; agents can always pick "Other" and type a name.
const insurers = <Insurer>[
  // Life
  Insurer('lic', 'LIC', InsurerCategory.life),
  Insurer('hdfc-life', 'HDFC Life', InsurerCategory.life),
  Insurer('icici-pru-life', 'ICICI Prudential Life', InsurerCategory.life),
  Insurer('sbi-life', 'SBI Life', InsurerCategory.life),
  Insurer('axis-max-life', 'Axis Max Life', InsurerCategory.life),
  Insurer('bajaj-life', 'Bajaj Life', InsurerCategory.life),
  Insurer('tata-aia-life', 'Tata AIA Life', InsurerCategory.life),
  Insurer('kotak-life', 'Kotak Life', InsurerCategory.life),
  Insurer(
    'aditya-birla-sun-life',
    'Aditya Birla Sun Life',
    InsurerCategory.life,
  ),
  Insurer('pnb-metlife', 'PNB MetLife', InsurerCategory.life),
  Insurer('canara-hsbc-life', 'Canara HSBC Life', InsurerCategory.life),
  Insurer('indiafirst-life', 'IndiaFirst Life', InsurerCategory.life),
  Insurer(
    'star-union-dai-ichi-life',
    'Star Union Dai-ichi Life',
    InsurerCategory.life,
  ),
  Insurer('bandhan-life', 'Bandhan Life', InsurerCategory.life),
  Insurer('ageas-federal-life', 'Ageas Federal Life', InsurerCategory.life),
  Insurer('edelweiss-life', 'Edelweiss Life', InsurerCategory.life),
  Insurer(
    'generali-central-life',
    'Generali Central Life',
    InsurerCategory.life,
  ),
  Insurer('reliance-nippon-life', 'Reliance Nippon Life', InsurerCategory.life),
  Insurer('pramerica-life', 'Pramerica Life', InsurerCategory.life),
  Insurer('shriram-life', 'Shriram Life', InsurerCategory.life),
  Insurer('aviva-life', 'Aviva Life', InsurerCategory.life),
  Insurer('bharti-axa-life', 'Bharti AXA Life', InsurerCategory.life),
  Insurer('go-digit-life', 'Go Digit Life', InsurerCategory.life),
  Insurer('acko-life', 'Acko Life', InsurerCategory.life),
  Insurer('creditaccess-life', 'CreditAccess Life', InsurerCategory.life),
  // General
  Insurer('new-india', 'New India Assurance', InsurerCategory.general),
  Insurer('united-india', 'United India Insurance', InsurerCategory.general),
  Insurer('oriental', 'Oriental Insurance', InsurerCategory.general),
  Insurer('national', 'National Insurance', InsurerCategory.general),
  Insurer('hdfc-ergo', 'HDFC Ergo', InsurerCategory.general),
  Insurer('icici-lombard', 'ICICI Lombard', InsurerCategory.general),
  Insurer('bajaj-general', 'Bajaj General', InsurerCategory.general),
  Insurer('tata-aig', 'Tata AIG', InsurerCategory.general),
  Insurer('sbi-general', 'SBI General', InsurerCategory.general),
  Insurer('reliance-general', 'Reliance General', InsurerCategory.general),
  Insurer('iffco-tokio', 'IFFCO Tokio', InsurerCategory.general),
  Insurer('chola-ms', 'Cholamandalam MS', InsurerCategory.general),
  Insurer(
    'generali-central-general',
    'Generali Central General',
    InsurerCategory.general,
  ),
  Insurer('royal-sundaram', 'Royal Sundaram', InsurerCategory.general),
  Insurer('universal-sompo', 'Universal Sompo', InsurerCategory.general),
  Insurer(
    'zurich-kotak-general',
    'Zurich Kotak General',
    InsurerCategory.general,
  ),
  Insurer('liberty-general', 'Liberty General', InsurerCategory.general),
  Insurer('magma-general', 'Magma General', InsurerCategory.general),
  Insurer('shriram-general', 'Shriram General', InsurerCategory.general),
  Insurer('go-digit-general', 'Go Digit General', InsurerCategory.general),
  Insurer('acko-general', 'Acko General', InsurerCategory.general),
  Insurer('navi-general', 'Navi General', InsurerCategory.general),
  Insurer('zuno-general', 'Zuno General', InsurerCategory.general),
  Insurer('raheja-qbe', 'Raheja QBE', InsurerCategory.general),
  // Standalone health
  Insurer('star-health', 'Star Health', InsurerCategory.health),
  Insurer('niva-bupa', 'Niva Bupa', InsurerCategory.health),
  Insurer('care-health', 'Care Health', InsurerCategory.health),
  Insurer('aditya-birla-health', 'Aditya Birla Health', InsurerCategory.health),
  Insurer('manipalcigna', 'ManipalCigna Health', InsurerCategory.health),
  Insurer('galaxy-health', 'Galaxy Health', InsurerCategory.health),
  Insurer(
    'narayana-health',
    'Narayana Health Insurance',
    InsurerCategory.health,
  ),
];
