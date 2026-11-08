import 'package:binone/shared/widgets/name_avatar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('initials use the first and last word', () {
    expect(initialsOf('Asha Rani Verma'), 'AV');
    expect(initialsOf('  ravi   kumar '), 'RK');
    expect(initialsOf('Meena'), 'M');
    expect(initialsOf(''), '?');
  });

  test('the same name always gets the same colour', () {
    expect(avatarColor('Asha Verma'), avatarColor('Asha Verma'));
  });
}
