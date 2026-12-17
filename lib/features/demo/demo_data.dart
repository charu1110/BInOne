import '../clients/domain/client.dart';
import '../codes/domain/agency_code.dart';
import '../policies/domain/claim.dart';
import '../policies/domain/health_details.dart';
import '../policies/domain/motor_details.dart';
import '../policies/domain/policy.dart';
import '../policies/domain/policy_rules.dart';
import '../policies/domain/policy_year.dart';
import '../policies/domain/policy_status.dart';
import '../policies/domain/premium_payment.dart';

// Made-up sample data for trying the app: every person, number and policy
// here is invented. Ids start with [demoIdPrefix] so the demo can be
// removed in one go without touching the agent's real records.

const demoIdPrefix = 'demo-';

bool isDemoId(String? id) => id != null && id.startsWith(demoIdPrefix);

class DemoData {
  const DemoData({
    required this.codes,
    required this.clients,
    required this.policies,
    required this.payments,
    this.claims = const [],
  });

  final List<AgencyCode> codes;

  /// Family heads come before their members.
  final List<Client> clients;
  final List<Policy> policies;

  /// Oldest first, so recording them in order leaves each policy's
  /// "paid up to" on its latest payment.
  final List<PremiumPayment> payments;
  final List<Claim> claims;
}

/// Builds the demo book for [today]: dates are relative to it, so the Dues
/// tab always has something due this week, in grace and lapsed.
DemoData buildDemoData(DateTime today) {
  DateTime daysFromToday(int days) => today.add(Duration(days: days));
  DateTime born(int year, int month, int day) => DateTime.utc(year, month, day);

  // ---- Codes -------------------------------------------------------------
  const lic = AgencyCode(
    id: 'demo-code-lic',
    insurerId: 'lic',
    insurerName: 'LIC',
    type: CodeType.agent,
    codeNumber: 'DEMO0123',
  );
  const hdfcLife = AgencyCode(
    id: 'demo-code-hdfc-life',
    insurerId: 'hdfc-life',
    insurerName: 'HDFC Life',
    type: CodeType.partner,
    codeNumber: 'DEMOP456',
  );
  const hdfcErgo = AgencyCode(
    id: 'demo-code-hdfc-ergo',
    insurerId: 'hdfc-ergo',
    insurerName: 'HDFC Ergo',
    type: CodeType.posp,
    codeNumber: 'DEMOPOSP78',
  );
  const niva = AgencyCode(
    id: 'demo-code-niva',
    insurerId: 'niva-bupa',
    insurerName: 'Niva Bupa',
    type: CodeType.agent,
    codeNumber: 'DEMONB90',
  );

  // ---- Clients -----------------------------------------------------------
  Client client(
    String id,
    String name,
    int mobileEnd,
    DateTime dob,
    Gender gender, {
    String? familyHeadId,
    FamilyRelation? relation,
    String? clientClass,
    String? remarks,
    String? city,
    String? pinCode,
    String? occupation,
    int? incomeRupees,
    String? spouseName,
    DateTime? weddingAnniversary,
  }) => Client(
    id: 'demo-$id',
    name: name,
    // Made-up numbers in one block; not meant to reach anyone.
    mobile: '+9190000000${mobileEnd.toString().padLeft(2, '0')}',
    dateOfBirth: dob,
    consentAt: today,
    gender: gender,
    clientClass: clientClass,
    remarks: remarks,
    city: city,
    pinCode: pinCode,
    occupation: occupation,
    annualIncomePaise: incomeRupees == null ? null : incomeRupees * 100,
    spouseName: spouseName,
    weddingAnniversary: weddingAnniversary,
    familyHeadId: familyHeadId == null ? null : 'demo-$familyHeadId',
    relation: relation,
  );

  const demoNote = 'DEMO client (made-up person and number).';
  final clients = [
    client(
      'rajesh',
      'Rajesh Sharma',
      1,
      born(1972, 3, 14),
      Gender.male,
      clientClass: 'super',
      remarks:
          '$demoNote Prefers calls after 7 pm. Ask about a pension plan '
          'for himself.',
      city: 'Ludhiana',
      pinCode: '141001',
      occupation: 'Business (textiles)',
      incomeRupees: 1800000,
      spouseName: 'Sunita Sharma',
      // Married 24 years ago today, so Home shows the anniversary.
      weddingAnniversary: addYears(today, -24),
    ),
    client(
      'sunita',
      'Sunita Sharma',
      2,
      born(1976, 9, 2),
      Gender.female,
      familyHeadId: 'rajesh',
      relation: FamilyRelation.spouse,
      remarks: demoNote,
      city: 'Ludhiana',
    ),
    client(
      'aarav',
      'Aarav Sharma',
      1,
      born(2007, 6, 21),
      Gender.male,
      familyHeadId: 'rajesh',
      relation: FamilyRelation.son,
      remarks: demoNote,
    ),
    client(
      'meera',
      'Meera Sharma',
      1,
      born(2012, 1, 30),
      Gender.female,
      familyHeadId: 'rajesh',
      relation: FamilyRelation.daughter,
      remarks: demoNote,
    ),
    client(
      'harpreet',
      'Harpreet Singh Gill',
      3,
      born(1965, 11, 5),
      Gender.male,
      clientClass: 'a',
      remarks: '$demoNote Maturity money due — discuss reinvesting.',
      city: 'Amritsar',
      pinCode: '143001',
      occupation: 'Farmer',
      spouseName: 'Jaspreet Kaur Gill',
    ),
    client(
      'jaspreet',
      'Jaspreet Kaur Gill',
      4,
      born(1968, 4, 18),
      Gender.female,
      familyHeadId: 'harpreet',
      relation: FamilyRelation.spouse,
      remarks: demoNote,
    ),
    client(
      'amit',
      'Amit Verma',
      5,
      born(1988, 8, 9),
      Gender.male,
      clientClass: 'b',
      remarks: '$demoNote ULIP lapsed — he wants to restart it.',
      city: 'Chandigarh',
      pinCode: '160017',
      occupation: 'Software engineer',
      incomeRupees: 2400000,
      spouseName: 'Neha Verma',
    ),
    client(
      'neha',
      'Neha Verma',
      6,
      born(1990, 12, 12),
      Gender.female,
      familyHeadId: 'amit',
      relation: FamilyRelation.spouse,
      remarks: demoNote,
    ),
    client(
      'pooja',
      'Pooja Mehta',
      7,
      born(1996, 2, 25),
      Gender.female,
      clientClass: 'c',
      remarks: '$demoNote Bought her bike cover online; services with us.',
      city: 'Delhi',
      pinCode: '110085',
    ),
    client(
      'gurdeep',
      'Gurdeep Singh',
      8,
      born(1979, 7, 7),
      Gender.male,
      clientClass: 'b',
      remarks: '$demoNote Owns a goods truck; old agent retired.',
      city: 'Jalandhar',
      pinCode: '144001',
      occupation: 'Transporter',
    ),
    client(
      'ramesh',
      'Ramesh Kumar',
      9,
      born(1957, 10, 1),
      Gender.male,
      clientClass: 'a',
      remarks: '$demoNote Retired teacher. Lives on pension.',
      city: 'Patiala',
      pinCode: '147001',
      occupation: 'Retired',
    ),
  ];

  // ---- Policies ----------------------------------------------------------
  const sunita = Nominee(
    name: 'Sunita Sharma',
    sharePercent: 100,
    relation: FamilyRelation.spouse,
  );
  InsuredPerson member(String id) => InsuredPerson.client('demo-$id');

  final draft = <Policy>[
    // Life: participating money-back style plan, limited pay, due soon.
    Policy(
      id: 'demo-p-lic-labh',
      clientId: 'demo-rajesh',
      insurerId: 'lic',
      insurerName: 'LIC',
      policyNumber: '919000101',
      planName: "LIC's Jeevan Labh",
      planUin: '512N304V02',
      type: PolicyType.life,
      kindId: 'savings',
      kindName: 'Savings (endowment / money-back)',
      status: PolicyStatus.inForce,
      startDate: addYears(daysFromToday(10), -6),
      premiumPaise: 4825000,
      payType: PremiumPayType.limited,
      paymentMode: PaymentMode.yearly,
      policyTermYears: 16,
      premiumPayingTermYears: 10,
      sumAssuredPaise: 100000000,
      maturityType: MaturityType.nonGuaranteed,
      maturityAt4Paise: 178000000,
      maturityAt8Paise: 246000000,
      nominees: const [sunita],
      source: const PolicySource.myCode('demo-code-lic'),
    ),
    // Life: term plan with riders, due in 3 days.
    Policy(
      id: 'demo-p-hdfc-term',
      clientId: 'demo-rajesh',
      insurerId: 'hdfc-life',
      insurerName: 'HDFC Life',
      policyNumber: '25009001',
      planName: 'Click 2 Protect Super',
      type: PolicyType.life,
      kindId: 'term',
      kindName: 'Term plan',
      status: PolicyStatus.inForce,
      startDate: addYears(daysFromToday(3), -3),
      premiumPaise: 1480000,
      payType: PremiumPayType.regular,
      paymentMode: PaymentMode.yearly,
      policyTermYears: 30,
      sumAssuredPaise: 1000000000,
      riders: const [
        Rider(
          name: 'Accidental death benefit',
          coverPaise: 500000000,
          premiumPaise: 120000,
        ),
        Rider(
          name: 'Critical illness',
          coverPaise: 100000000,
          premiumPaise: 290000,
        ),
      ],
      nominees: const [sunita],
      source: const PolicySource.myCode('demo-code-hdfc-life'),
    ),
    // Life: child plan for Aarav, premium 20 days overdue (in grace).
    Policy(
      id: 'demo-p-lic-child',
      clientId: 'demo-rajesh',
      insurerId: 'lic',
      insurerName: 'LIC',
      policyNumber: '919000102',
      planName: "LIC's Amritbaal",
      type: PolicyType.life,
      kindId: 'child',
      kindName: 'Child plan',
      status: PolicyStatus.inForce,
      startDate: addYears(daysFromToday(-20), -2),
      premiumPaise: 3000000,
      payType: PremiumPayType.limited,
      paymentMode: PaymentMode.yearly,
      policyTermYears: 18,
      premiumPayingTermYears: 10,
      sumAssuredPaise: 50000000,
      maturityType: MaturityType.guaranteed,
      maturityGuaranteedPaise: 78000000,
      insured: member('aarav'),
      source: const PolicySource.myCode('demo-code-lic'),
    ),
    // Health: family floater ported from another insurer, due this month.
    Policy(
      id: 'demo-p-niva-floater',
      clientId: 'demo-rajesh',
      insurerId: 'niva-bupa',
      insurerName: 'Niva Bupa',
      policyNumber: '31009001',
      planName: 'ReAssure 2.0',
      type: PolicyType.health,
      kindId: 'familyFloater',
      kindName: 'Family floater',
      status: PolicyStatus.inForce,
      startDate: addYears(daysFromToday(12), -1),
      premiumPaise: 3245000,
      payType: PremiumPayType.regular,
      paymentMode: PaymentMode.yearly,
      sumAssuredPaise: 100000000,
      nominees: const [sunita],
      health: HealthDetails(
        members: [
          HealthMember(person: member('rajesh'), conditions: 'High BP'),
          HealthMember(person: member('sunita')),
          HealthMember(person: member('aarav')),
          HealthMember(person: member('meera')),
        ],
        bonusPaise: 50000000,
        coveredSince: DateTime.utc(2019, 4, 1),
        previousInsurer: 'Star Health',
        initialWaitingDays: 30,
        preExistingWaitingMonths: 36,
        specificWaitingMonths: 24,
        roomRentLimit: 'No limit',
        tpaName: 'Niva Bupa (in-house)',
        tpaHelpline: '1800 000 0000',
      ),
      source: const PolicySource.myCode('demo-code-niva'),
    ),
    // Health: senior-citizen cover for a parent who isn't a client, bought
    // online — due today.
    Policy(
      id: 'demo-p-star-senior',
      clientId: 'demo-sunita',
      insurerId: 'star-health',
      insurerName: 'Star Health',
      policyNumber: 'P/161100/01/2025/009001',
      planName: 'Senior Citizens Red Carpet',
      type: PolicyType.health,
      kindId: 'seniorCitizen',
      kindName: 'Senior citizen',
      status: PolicyStatus.inForce,
      startDate: addYears(today, -1),
      premiumPaise: 2890000,
      payType: PremiumPayType.regular,
      paymentMode: PaymentMode.yearly,
      sumAssuredPaise: 50000000,
      health: HealthDetails(
        members: [
          HealthMember(
            person: InsuredPerson.other(
              name: 'Kamla Devi',
              dateOfBirth: born(1950, 5, 10),
              relation: FamilyRelation.mother,
            ),
            conditions: 'Diabetes',
          ),
        ],
        initialWaitingDays: 30,
        preExistingWaitingMonths: 12,
        specificWaitingMonths: 24,
        coPayPercent: 30,
        roomRentLimit: 'Single private room',
      ),
      source: const PolicySource.online(platform: 'PolicyBazaar'),
    ),
    // Motor: new car — 3-year third-party, yearly own damage due in 24 days.
    Policy(
      id: 'demo-p-ergo-car',
      clientId: 'demo-rajesh',
      insurerId: 'hdfc-ergo',
      insurerName: 'HDFC Ergo',
      policyNumber: '2311209001',
      // Renewed once already: last year had another number and 20% NCB.
      history: [
        PolicyYear(
          startDate: addYears(daysFromToday(25), -2),
          endDate: addYears(daysFromToday(24), -1),
          policyNumber: '2311208123',
          insurerId: 'hdfc-ergo',
          insurerName: 'HDFC Ergo',
          premiumPaise: 2290000,
          coverPaise: 125000000,
          ncbPercent: 20,
        ),
      ],
      type: PolicyType.motor,
      status: PolicyStatus.inForce,
      startDate: addYears(daysFromToday(25), -1),
      premiumPaise: 2124000,
      payType: PremiumPayType.regular,
      paymentMode: PaymentMode.yearly,
      motor: MotorDetails(
        registrationNumber: 'PB10XY4321',
        vehicleType: VehicleType.car,
        makeModel: 'Hyundai Creta SX',
        manufactureYear: today.year - 2,
        fuel: FuelType.petrol,
        parts: {
          MotorPart.thirdParty: MotorPartCover(
            premiumPaise: 341600,
            expiry: addYears(daysFromToday(24), 1),
          ),
          MotorPart.ownerDriverPa: MotorPartCover(
            premiumPaise: 37500,
            expiry: daysFromToday(24),
          ),
          MotorPart.ownDamage: MotorPartCover(
            premiumPaise: 1420000,
            expiry: daysFromToday(24),
          ),
        },
        idvPaise: 112000000,
        ncbPercent: 25,
        addOnIds: const ['zeroDep', 'engineProtect', 'roadside'],
        financier: 'Demo Bank Ltd',
        chassisLast: 'A1234',
        engineLast: 'E5678',
      ),
      source: const PolicySource.myCode('demo-code-hdfc-ergo'),
    ),
    // Motor: scooter — 5-year third-party, own damage expired 40 days ago
    // (lapsed; NCB still savable for 50 more days).
    Policy(
      id: 'demo-p-ergo-scooter',
      clientId: 'demo-aarav',
      insurerId: 'hdfc-ergo',
      insurerName: 'HDFC Ergo',
      policyNumber: '2312209002',
      type: PolicyType.motor,
      status: PolicyStatus.inForce,
      startDate: addYears(daysFromToday(-39), -1),
      premiumPaise: 245000,
      payType: PremiumPayType.regular,
      paymentMode: PaymentMode.yearly,
      motor: MotorDetails(
        registrationNumber: 'PB10ZZ0007',
        vehicleType: VehicleType.twoWheeler,
        makeModel: 'Honda Activa 6G',
        manufactureYear: today.year - 1,
        fuel: FuelType.petrol,
        parts: {
          MotorPart.thirdParty: MotorPartCover(
            premiumPaise: 71400,
            expiry: addYears(daysFromToday(-40), 4),
          ),
          MotorPart.ownDamage: MotorPartCover(
            premiumPaise: 140000,
            expiry: daysFromToday(-40),
          ),
        },
        ownerPaExempt: true,
        idvPaise: 7200000,
        ncbPercent: 20,
      ),
      source: const PolicySource.myCode('demo-code-hdfc-ergo'),
    ),
    // Life: endowment that matured 15 days ago.
    Policy(
      id: 'demo-p-lic-endow',
      clientId: 'demo-harpreet',
      insurerId: 'lic',
      insurerName: 'LIC',
      policyNumber: '919000103',
      planName: "LIC's New Endowment Plan",
      type: PolicyType.life,
      kindId: 'savings',
      kindName: 'Savings (endowment / money-back)',
      status: PolicyStatus.inForce,
      startDate: addYears(daysFromToday(-15), -20),
      premiumPaise: 2615000,
      payType: PremiumPayType.regular,
      paymentMode: PaymentMode.yearly,
      policyTermYears: 20,
      sumAssuredPaise: 50000000,
      maturityType: MaturityType.guaranteed,
      maturityGuaranteedPaise: 98000000,
      source: const PolicySource.myCode('demo-code-lic'),
    ),
    // Life: single-premium annuity — pension every month, nothing due.
    Policy(
      id: 'demo-p-lic-pension',
      clientId: 'demo-harpreet',
      insurerId: 'lic',
      insurerName: 'LIC',
      policyNumber: '919000104',
      planName: "LIC's Jeevan Akshay VII",
      type: PolicyType.life,
      kindId: 'pension',
      kindName: 'Pension plan',
      status: PolicyStatus.inForce,
      startDate: addYears(today, -3),
      premiumPaise: 100000000,
      payType: PremiumPayType.single,
      pensionAmountPaise: 620000,
      pensionFrequency: PaymentMode.monthly,
      pensionStartDate: addMonths(addYears(today, -3), 1),
      source: const PolicySource.myCode('demo-code-lic'),
    ),
    // Life: guaranteed-income plan with yearly payouts at the end.
    Policy(
      id: 'demo-p-hdfc-sanchay',
      clientId: 'demo-jaspreet',
      insurerId: 'hdfc-life',
      insurerName: 'HDFC Life',
      policyNumber: '25009002',
      planName: 'Sanchay Plus',
      type: PolicyType.life,
      kindId: 'savings',
      kindName: 'Savings (endowment / money-back)',
      status: PolicyStatus.inForce,
      startDate: addYears(daysFromToday(45), -4),
      premiumPaise: 10000000,
      payType: PremiumPayType.limited,
      paymentMode: PaymentMode.yearly,
      policyTermYears: 15,
      premiumPayingTermYears: 10,
      sumAssuredPaise: 110000000,
      maturityType: MaturityType.guaranteed,
      maturityGuaranteedPaise: 110000000,
      survivalBenefits: [
        for (var year = 11; year <= 14; year++)
          SurvivalBenefit(
            date: addYears(addYears(daysFromToday(45), -4), year),
            amountPaise: 11000000,
          ),
      ],
      source: const PolicySource.myCode('demo-code-hdfc-life'),
    ),
    // Life: monthly ULIP, unpaid past its 15-day grace → lapsed.
    Policy(
      id: 'demo-p-hdfc-ulip',
      clientId: 'demo-amit',
      insurerId: 'hdfc-life',
      insurerName: 'HDFC Life',
      policyNumber: '25009003',
      planName: 'Click 2 Invest',
      type: PolicyType.life,
      kindId: 'ulip',
      kindName: 'ULIP / investment plan',
      status: PolicyStatus.inForce,
      startDate: addMonths(daysFromToday(-25), -14),
      premiumPaise: 500000,
      payType: PremiumPayType.regular,
      paymentMode: PaymentMode.monthly,
      policyTermYears: 15,
      sumAssuredPaise: 6000000,
      maturityType: MaturityType.nonGuaranteed,
      maturityAt4Paise: 125000000,
      maturityAt8Paise: 172000000,
      source: const PolicySource.myCode('demo-code-hdfc-life'),
    ),
    // Health: 2-year family floater, bonus doubled the cover.
    Policy(
      id: 'demo-p-ergo-optima',
      clientId: 'demo-amit',
      insurerId: 'hdfc-ergo',
      insurerName: 'HDFC Ergo',
      policyNumber: '2856209001',
      planName: 'Optima Secure',
      type: PolicyType.health,
      kindId: 'familyFloater',
      kindName: 'Family floater',
      status: PolicyStatus.inForce,
      startDate: addYears(daysFromToday(200), -2),
      premiumPaise: 4120000,
      payType: PremiumPayType.regular,
      paymentMode: PaymentMode.yearly,
      sumAssuredPaise: 100000000,
      health: HealthDetails(
        members: [
          HealthMember(person: member('amit')),
          HealthMember(person: member('neha')),
        ],
        periodYears: 2,
        bonusPaise: 100000000,
        initialWaitingDays: 30,
        preExistingWaitingMonths: 36,
        specificWaitingMonths: 24,
      ),
      source: const PolicySource.myCode('demo-code-hdfc-ergo'),
    ),
    // Health: super top-up above a ₹5 lakh deductible.
    Policy(
      id: 'demo-p-ergo-topup',
      clientId: 'demo-amit',
      insurerId: 'hdfc-ergo',
      insurerName: 'HDFC Ergo',
      policyNumber: '2856209002',
      planName: 'my:health Medisure Super Top Up',
      type: PolicyType.health,
      kindId: 'superTopUp',
      kindName: 'Super top-up',
      status: PolicyStatus.inForce,
      startDate: addYears(daysFromToday(150), -1),
      premiumPaise: 520000,
      payType: PremiumPayType.regular,
      paymentMode: PaymentMode.yearly,
      sumAssuredPaise: 200000000,
      health: HealthDetails(
        members: [
          HealthMember(person: member('amit')),
          HealthMember(person: member('neha')),
        ],
        initialWaitingDays: 30,
        preExistingWaitingMonths: 36,
        specificWaitingMonths: 24,
        deductiblePaise: 50000000,
      ),
      source: const PolicySource.myCode('demo-code-hdfc-ergo'),
    ),
    // Health: personal accident cover.
    Policy(
      id: 'demo-p-niva-pa',
      clientId: 'demo-neha',
      insurerId: 'niva-bupa',
      insurerName: 'Niva Bupa',
      policyNumber: '31009002',
      type: PolicyType.health,
      kindId: 'personalAccident',
      kindName: 'Personal accident',
      status: PolicyStatus.inForce,
      startDate: addYears(daysFromToday(90), -1),
      premiumPaise: 180000,
      payType: PremiumPayType.regular,
      paymentMode: PaymentMode.yearly,
      sumAssuredPaise: 50000000,
      health: const HealthDetails(initialWaitingDays: 0),
      source: const PolicySource.myCode('demo-code-niva'),
    ),
    // Motor: motorcycle bought online, expires in 5 days.
    Policy(
      id: 'demo-p-acko-bike',
      clientId: 'demo-pooja',
      insurerId: 'acko-general',
      insurerName: 'Acko General',
      policyNumber: 'BCAK00009001',
      type: PolicyType.motor,
      status: PolicyStatus.inForce,
      startDate: addYears(daysFromToday(6), -1),
      premiumPaise: 310000,
      payType: PremiumPayType.regular,
      paymentMode: PaymentMode.yearly,
      motor: MotorDetails(
        registrationNumber: 'DL8SAB0420',
        vehicleType: VehicleType.twoWheeler,
        makeModel: 'Royal Enfield Classic 350',
        manufactureYear: today.year - 4,
        fuel: FuelType.petrol,
        parts: {
          MotorPart.thirdParty: MotorPartCover(expiry: daysFromToday(5)),
          MotorPart.ownerDriverPa: MotorPartCover(expiry: daysFromToday(5)),
          MotorPart.ownDamage: MotorPartCover(expiry: daysFromToday(5)),
        },
        idvPaise: 9500000,
        ncbPercent: 35,
        addOnIds: const ['zeroDep'],
      ),
      source: const PolicySource.online(platform: 'Acko'),
    ),
    // Motor: goods truck serviced for a retired agent's client.
    Policy(
      id: 'demo-p-tata-truck',
      clientId: 'demo-gurdeep',
      insurerId: 'tata-aig',
      insurerName: 'Tata AIG',
      policyNumber: '6202009001',
      type: PolicyType.motor,
      status: PolicyStatus.inForce,
      startDate: addYears(daysFromToday(61), -1),
      premiumPaise: 4875000,
      payType: PremiumPayType.regular,
      paymentMode: PaymentMode.yearly,
      motor: MotorDetails(
        registrationNumber: 'PB08CD7788',
        vehicleType: VehicleType.goodsVehicle,
        makeModel: 'Tata LPT 1109',
        manufactureYear: today.year - 7,
        fuel: FuelType.diesel,
        parts: {
          MotorPart.thirdParty: MotorPartCover(expiry: daysFromToday(60)),
          MotorPart.ownerDriverPa: MotorPartCover(expiry: daysFromToday(60)),
          MotorPart.ownDamage: MotorPartCover(expiry: daysFromToday(60)),
        },
        idvPaise: 145000000,
        ncbPercent: 35,
      ),
      source: const PolicySource.otherAgent(agentName: 'Balwinder Singh'),
    ),
    // Life: paid-up policy (premiums stopped, set by the agent).
    Policy(
      id: 'demo-p-lic-anand',
      clientId: 'demo-ramesh',
      insurerId: 'lic',
      insurerName: 'LIC',
      policyNumber: '919000105',
      planName: "LIC's New Jeevan Anand",
      type: PolicyType.life,
      kindId: 'wholeLife',
      kindName: 'Whole life plan',
      status: PolicyStatus.paidUp,
      startDate: DateTime.utc(2004, 2, 10),
      premiumPaise: 1850000,
      payType: PremiumPayType.regular,
      paymentMode: PaymentMode.yearly,
      policyTermYears: 35,
      sumAssuredPaise: 30000000,
      source: const PolicySource.myCode('demo-code-lic'),
    ),
  ];

  // How each policy stands today. Most are paid up to date; a few are
  // left unpaid on purpose to fill the Dues tab.
  const unpaid = {
    'demo-p-lic-child', // in grace
    'demo-p-hdfc-ulip', // lapsed (monthly, 15-day grace over)
    'demo-p-ergo-scooter', // own damage expired → lapsed, NCB at risk
  };
  final policies = <Policy>[];
  final payments = <PremiumPayment>[];
  for (final policy in draft) {
    final latest = latestDueOnOrBefore(policy, today);
    // Paid up to the latest due — except the ones left unpaid on purpose
    // and anything due today, which stay open for the Dues tab.
    final leaveOpen = unpaid.contains(policy.id) || latest == today;
    final paidUpTo = latest == null || !leaveOpen
        ? latest
        : dueBefore(policy, latest);
    policies.add(policy.copyWith(paidUpTo: paidUpTo));

    // The last three payments up to then, oldest first.
    final dues = <DateTime>[];
    for (var index = 0; paidUpTo != null; index++) {
      final due = dueDateAt(policy, index);
      if (due == null || due.isAfter(paidUpTo)) break;
      dues.add(due);
    }
    for (final due in dues.skip(dues.length > 3 ? dues.length - 3 : 0)) {
      payments.add(
        PremiumPayment(
          policyId: policy.id!,
          clientId: policy.clientId,
          dueDate: due,
          paidOn: due.subtract(const Duration(days: 3)),
          amountPaise: policy.premiumPaise,
          method: PaymentMethod.online,
        ),
      );
    }
  }

  return DemoData(
    codes: const [lic, hdfcLife, hdfcErgo, niva],
    clients: clients,
    policies: policies,
    payments: payments,
    claims: [
      // Last year's hospital stay on the family floater, settled cashless.
      Claim(
        policyId: 'demo-p-niva-floater',
        clientId: 'demo-rajesh',
        date: daysFromToday(-120),
        status: ClaimStatus.settled,
        settlement: ClaimSettlement.cashless,
        claimFor: 'Sunita Sharma',
        place: 'Demo City Hospital',
        claimedPaise: 8600000,
        settledPaise: 8150000,
      ),
      // Scooter scratch repair still being processed.
      Claim(
        policyId: 'demo-p-ergo-scooter',
        clientId: 'demo-aarav',
        date: daysFromToday(-70),
        status: ClaimStatus.approved,
        settlement: ClaimSettlement.cashless,
        claimFor: 'PB 10 ZZ 0007',
        place: 'Demo Honda Service',
        claimedPaise: 1250000,
      ),
    ],
  );
}
