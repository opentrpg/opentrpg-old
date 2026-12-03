import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/characters/models.dart';

void main() {
  test('an unknown change request type keeps its wire value', () {
    final type = ChangeRequestType.fromApi('StressRelief');
    expect(type.apiValue, 'StressRelief');
    expect(type, isNot(ChangeRequestType.other));
    expect(type.isCore, isFalse);
    expect(ChangeRequestType.fromApi('editsheet'), ChangeRequestType.editSheet);
  });

  test('the label of a change request comes from the server', () {
    final request = ChangeRequest.fromJson({
      'id': 'cr1',
      'type': 'StressRelief',
      'typeLabel': 'Stress relief',
      'status': 'Pending',
    });
    expect(request.type.apiValue, 'StressRelief');
    expect(request.typeLabel, 'Stress relief');
  });
}
