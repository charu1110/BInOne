/// An optional extra on a motor own-damage cover, shown as a tick list.
/// Add, rename or remove add-ons here; saved policies keep the ids.
class MotorAddOn {
  const MotorAddOn({required this.id, required this.name});

  final String id;
  final String name;
}

const ncbProtectorAddOnId = 'ncbProtector';

const motorAddOns = [
  MotorAddOn(id: 'zeroDep', name: 'Zero depreciation'),
  MotorAddOn(id: 'engineProtect', name: 'Engine protection'),
  MotorAddOn(id: 'roadside', name: 'Roadside assistance'),
  MotorAddOn(id: 'returnToInvoice', name: 'Return to invoice'),
  MotorAddOn(id: 'consumables', name: 'Consumables'),
  MotorAddOn(id: 'keyReplacement', name: 'Key replacement'),
  MotorAddOn(id: ncbProtectorAddOnId, name: 'NCB protector'),
  MotorAddOn(id: 'tyreProtect', name: 'Tyre protection'),
  MotorAddOn(id: 'personalBelongings', name: 'Personal belongings'),
];

/// The add-on's name, or the id itself for one removed from the list.
String motorAddOnName(String id) =>
    motorAddOns.where((a) => a.id == id).firstOrNull?.name ?? id;
