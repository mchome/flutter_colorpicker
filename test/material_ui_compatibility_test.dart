import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Regression tests for https://github.com/mchome/flutter_colorpicker/issues/137:
// when the host app uses package:material_ui, the picker's hex input
// (TextField) and label dropdown (DropdownButton) must find the same
// Material ancestor instead of throwing "No Material widget found".

Widget _app(Widget picker) => MaterialApp(home: Scaffold(body: Center(child: picker)));

void main() {
  testWidgets('ColorPicker with hexInputBar and labels builds inside a material_ui app', (tester) async {
    await tester.pumpWidget(_app(ColorPicker(
      pickerColor: const Color(0xFF2196F3),
      onColorChanged: (_) {},
      hexInputBar: true,
    )));

    expect(tester.takeException(), isNull);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(DropdownButton<ColorLabelType>), findsOneWidget);
  });

  testWidgets('hex input reports the typed color', (tester) async {
    Color? changed;
    await tester.pumpWidget(_app(ColorPicker(
      pickerColor: const Color(0xFF2196F3),
      onColorChanged: (color) => changed = color,
      hexInputBar: true,
      enableAlpha: false,
    )));

    await tester.enterText(find.byType(TextField), '#FF0000');
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(changed, const Color(0xFFFF0000));
  });

  testWidgets('label type can be switched from the dropdown', (tester) async {
    await tester.pumpWidget(_app(ColorPicker(
      pickerColor: const Color(0xFF2196F3),
      onColorChanged: (_) {},
    )));

    await tester.tap(find.byType(DropdownButton<ColorLabelType>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('HSV').last);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('ColorPicker works inside a material_ui modal bottom sheet', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              builder: (_) => SingleChildScrollView(
                child: ColorPicker(
                  pickerColor: const Color(0xFF2196F3),
                  onColorChanged: (_) {},
                  hexInputBar: true,
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(TextField), findsOneWidget);
  });
}
