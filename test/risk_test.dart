import 'package:flutter_test/flutter_test.dart';
import 'package:paytm_shield/risk.dart' as risk;

void main() {
  test('Screen sharing always prompts a PIN exposure warning', () {
    for (var n = 0; n < 16; n++) {
      bool bit(int i) => n & (1 << i) != 0;
      expect(
        risk.classify(bit(3) ? 2001 : 2000, bit(2), bit(1), true, bit(0)),
        risk.Pattern.remoteAccess,
      );
    }
  });
  test('Default checkout and individual demo signals', () {
    expect(
      risk.classify(12500, true, false, false, false),
      risk.Pattern.routine,
    );
    expect(
      risk.classify(12500, true, true, false, false),
      risk.Pattern.impersonation,
    );
    expect(
      risk.classify(12500, true, false, true, false),
      risk.Pattern.remoteAccess,
    );
    expect(
      risk.classify(12500, true, false, false, true),
      risk.Pattern.fakeBuyer,
    );
    expect(
      risk.classify(500, false, false, false, false),
      risk.Pattern.routine,
    );
  });
}
