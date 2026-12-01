import 'package:flutter_test/flutter_test.dart';
import 'package:form_validation/validators.dart';

void main() {
  test('empty email is an error', () => expect(validateEmail(''), isNotNull));
}