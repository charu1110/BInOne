import 'policy.dart';

/// A kind of plan within a policy type, e.g. a pension plan (life) or a
/// family floater (health). The agent can also type a kind not listed here.
class PlanKind {
  const PlanKind({required this.id, required this.name, required this.type});

  final String id;
  final String name;
  final PolicyType type;
}

/// Id stored for a kind the agent typed in.
const customKindId = 'custom';

const planKinds = [
  PlanKind(
    id: 'savings',
    name: 'Savings (endowment / money-back)',
    type: PolicyType.life,
  ),
  PlanKind(id: 'term', name: 'Term plan', type: PolicyType.life),
  PlanKind(id: 'pension', name: 'Pension plan', type: PolicyType.life),
  PlanKind(id: 'ulip', name: 'ULIP / investment plan', type: PolicyType.life),
  PlanKind(id: 'child', name: 'Child plan', type: PolicyType.life),
  PlanKind(id: 'wholeLife', name: 'Whole life plan', type: PolicyType.life),
  PlanKind(id: 'individual', name: 'Individual', type: PolicyType.health),
  PlanKind(
    id: 'familyFloater',
    name: 'Family floater',
    type: PolicyType.health,
  ),
  PlanKind(
    id: 'personalAccident',
    name: 'Personal accident',
    type: PolicyType.health,
  ),
  PlanKind(
    id: 'criticalIllness',
    name: 'Critical illness',
    type: PolicyType.health,
  ),
  PlanKind(id: 'superTopUp', name: 'Super top-up', type: PolicyType.health),
  PlanKind(
    id: 'seniorCitizen',
    name: 'Senior citizen',
    type: PolicyType.health,
  ),
];

List<PlanKind> planKindsFor(PolicyType type) =>
    planKinds.where((kind) => kind.type == type).toList();

/// Whether the agent picks a plan kind for this type.
bool hasPlanKinds(PolicyType type) => planKindsFor(type).isNotEmpty;
