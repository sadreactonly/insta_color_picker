import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:insta_color_picker/insta_color_picker.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

const red = Color(0xFFFF0000);
const blue = Color(0xFF0000FF);

Finder swatch(Color color) => find.byWidgetPredicate(
      (widget) =>
          widget is AnimatedContainer &&
          (widget.decoration as BoxDecoration?)?.color == color,
    );

void main() {
  late PageController controller;
  setUp(() => controller = PageController());
  tearDown(() => controller.dispose());

  Widget host({
    List<List<Color>> palettes = const [
      [red, blue]
    ],
    double width = 320,
    double buttonSize = 52,
    EdgeInsets? padding,
    Color selected = red,
    ValueChanged<Color>? onSelected,
  }) =>
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
            child: SizedBox(
          width: width,
          child: InstaColorPicker(
            pageController: controller,
            colorsList: palettes,
            colorButtonSize: buttonSize,
            iconPadding: padding,
            selectedColor: selected,
            onColorSelected: onSelected ?? (_) {},
          ),
        )),
      );

  testWidgets('selects a color and reflects the parent selection',
      (tester) async {
    Color? selected;
    await tester.pumpWidget(host(onSelected: (color) => selected = color));
    await tester.tap(swatch(blue));
    await tester.pumpAndSettle();
    expect(selected, blue);
    await tester.pumpWidget(host(selected: blue));
    await tester.pumpAndSettle();
    final decoration = tester.widget<AnimatedContainer>(swatch(blue)).decoration
        as BoxDecoration;
    expect((decoration.border! as Border).top.width, 4);
  });

  testWidgets('applies custom icon padding', (tester) async {
    const padding = EdgeInsets.only(left: 17, right: 23);
    await tester.pumpWidget(host(padding: padding));
    expect(
        find.byWidgetPredicate(
            (widget) => widget is Padding && widget.padding == padding),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('handles empty palettes and empty pages', (tester) async {
    await tester.pumpWidget(host(palettes: []));
    expect(find.byType(SmoothPageIndicator), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(host(palettes: [[]]));
    await tester.pumpAndSettle();
    expect(find.byType(AnimatedContainer), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'respects button size after rebuild and narrow parent constraints',
      (tester) async {
    await tester.pumpWidget(host(buttonSize: 20));
    expect(tester.getSize(swatch(red)).width, 20);
    await tester.pumpWidget(host(buttonSize: 32));
    await tester.pumpAndSettle();
    expect(tester.getSize(swatch(red)).width, 32);
    await tester.pumpWidget(host(width: 100, palettes: [ColorPalettes.insta1]));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('swipes between palettes', (tester) async {
    await tester.pumpWidget(host(palettes: [
      [red],
      [blue]
    ]));
    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(controller.page, 1);
    expect(swatch(blue), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
