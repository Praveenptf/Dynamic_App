import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:theme_app/theme/theme_controller.dart';

void main() {
  test('theme controller updates the theme signature', () {
    final controller = ThemeController();
    final before = controller.signature;

    controller.setSeed(Colors.indigo);

    expect(controller.signature, isNot(before));
  });
}
