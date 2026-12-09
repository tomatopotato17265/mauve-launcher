import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mauve_launcher/main.dart';

void main() {
  testWidgets('shows the top bar (40px)', (tester) async {
    await tester.pumpWidget(const MyApp());

    final strip = find.byWidgetPredicate(
      (widget) =>
          widget is ColoredBox && widget.color == const Color(0xFF121212),
    );
    expect(tester.getTopLeft(strip), Offset.zero);
    expect(tester.getSize(strip), const Size(800, 40));
  });
}
