// "How it works" guides (owner 2026-12-10).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bagsak_ani/generated/app_localizations.dart';
import 'package:bagsak_ani/guides/guide_overlay.dart';
import 'package:bagsak_ani/guides/guide_progress.dart';
import 'package:bagsak_ani/guides/guides.dart';
import 'package:bagsak_ani/guides/tour_target.dart';
import 'package:bagsak_ani/models/product.dart';
import 'package:bagsak_ani/screens/seller/farm_tools_screens.dart';
import 'package:bagsak_ani/theme/app_colors.dart';
import 'package:bagsak_ani/widgets/top_nav_actions.dart';

import 'farm_tools_test.dart' show FakeFarmTools, tomato;

Widget host(Widget home, {double scale = 1}) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, c) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
        child: c!,
      ),
      home: home,
    );

Future<void> phone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(360 * 3, 760 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> settle(WidgetTester tester, [int times = 12]) async {
  for (var i = 0; i < times; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

class StartPage extends StatelessWidget {
  const StartPage({super.key, required this.onStart, required this.pressed});
  final void Function(BuildContext) onStart;
  final ValueNotifier<int> pressed;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TourTarget(
              id: 'send',
              child: ElevatedButton(onPressed: () => pressed.value++, child: const Text('Send money')),
            ),
            TextButton(key: const Key('start'), onPressed: () => onStart(context), child: const Text('start')),
          ]),
        ),
      );
}

Guide sample({GuideOpen? open}) => Guide(
      id: 'farmer_walk_in',
      role: 'farmer',
      title: () => 'Sample',
      icon: Icons.school,
      steps: [
        GuideStep(text: () => 'This sends money.', target: 'send', irreversible: true),
        GuideStep(text: () => 'Empty list here.', target: 'missing', example: (_) => const Text('Example row')),
        if (open != null) GuideStep(text: () => 'Another screen.', target: 'other', screen: 'other', open: open),
      ],
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('steps light up the target, never press it, show an example when empty, and save Done',
      (tester) async {
    await phone(tester);
    final progress = GuideProgress(offline: true);
    final pressed = ValueNotifier<int>(0);
    final spoken = <String>[];
    await tester.pumpWidget(host(StartPage(
      pressed: pressed,
      onStart: (c) => startGuide(c, sample(), progress: progress, speak: spoken.add, settle: Duration.zero),
    )));
    await tester.tap(find.byKey(const Key('start')));
    await settle(tester);

    expect(find.text('This sends money.'), findsOneWidget);
    expect(find.text('1 of 3'), findsOneWidget);
    expect(find.text('We will not press this for you.'), findsOneWidget);
    await tester.tapAt(tester.getCenter(find.text('Send money')));
    await tester.pump();
    expect(pressed.value, 0, reason: 'the guide catches every tap; the lit button is never pressed');

    await tester.tap(find.byKey(const Key('guide-read-aloud')));
    expect(spoken, ['This sends money.']);

    await tester.tap(find.byKey(const Key('guide-next')));
    await settle(tester, 25);
    expect(find.text('Empty list here.'), findsOneWidget);
    expect(find.byKey(const Key('guide-example')), findsOneWidget);
    expect(find.text('Example row'), findsOneWidget);

    await tester.tap(find.byKey(const Key('guide-back')));
    await settle(tester);
    expect(find.text('This sends money.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('guide-next')));
    await settle(tester, 25);
    await tester.tap(find.byKey(const Key('guide-next')));
    await settle(tester);
    expect(find.text('Done! You can replay this any time in Settings > How it works.'), findsOneWidget);
    expect(find.text('3 of 3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('guide-finish')));
    await settle(tester);
    expect(find.byKey(const Key('guide-card')), findsNothing);
    expect(progress.done, {'farmer_walk_in'});
    expect(pressed.value, 0);
  });

  testWidgets('Skip closes the guide and puts the first-visit offer off', (tester) async {
    await phone(tester);
    final progress = GuideProgress(offline: true);
    await tester.pumpWidget(host(StartPage(
      pressed: ValueNotifier(0),
      onStart: (c) => startGuide(c, sample(), progress: progress, settle: Duration.zero),
    )));
    await tester.tap(find.byKey(const Key('start')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('guide-skip')));
    await settle(tester);
    expect(find.byKey(const Key('guide-card')), findsNothing);
    expect(progress.later, {'farmer'});
    expect(progress.done, isEmpty);
  });

  testWidgets('the guide opens the screen it explains and goes back where it started', (tester) async {
    await phone(tester);
    final progress = GuideProgress(offline: true);
    await tester.pumpWidget(host(StartPage(
      pressed: ValueNotifier(0),
      onStart: (c) => startGuide(
        c,
        sample(
          open: (nav) {
            nav.push(MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: Center(child: TourTarget(id: 'other', child: Text('Other screen')))),
            ));
          },
        ),
        progress: progress,
        settle: const Duration(milliseconds: 400),
      ),
    )));
    await tester.tap(find.byKey(const Key('start')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('guide-next')));
    await settle(tester, 25);
    await tester.tap(find.byKey(const Key('guide-next')));
    await settle(tester, 25);
    expect(find.text('Other screen'), findsOneWidget);
    expect(find.text('Another screen.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('guide-next')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('guide-finish')));
    await settle(tester);
    expect(find.text('Other screen'), findsNothing);
    expect(find.text('Send money'), findsOneWidget);
  });

  testWidgets('walk-in guide opens the walk-in screen and points at its parts', (tester) async {
    await phone(tester);
    final progress = GuideProgress(offline: true);
    final catalog = GuideCatalog(
      walkIn: () => WalkInSaleScreen(repository: FakeFarmTools(), loadProducts: () async => <Product>[tomato()]),
    );
    await tester.pumpWidget(host(StartPage(
      pressed: ValueNotifier(0),
      onStart: (c) => startGuide(c, catalog.farmerWalkIn, progress: progress, settle: const Duration(milliseconds: 400)),
    )));
    await tester.tap(find.byKey(const Key('start')));
    await settle(tester, 20);
    expect(find.text('Walk-in sale'), findsOneWidget, reason: 'the guide opened the screen itself');
    expect(find.text('Use this when someone buys at your farm. It takes from the same stock as the app.'),
        findsOneWidget);
    expect(find.text('1 of 6'), findsOneWidget);
    await tester.tap(find.byKey(const Key('guide-next')));
    await settle(tester, 20);
    expect(find.byKey(const Key('guide-example')), findsNothing, reason: 'there is a product to point at');
    await tester.tap(find.byKey(const Key('guide-next')));
    await settle(tester, 20);
    expect(find.byKey(const Key('guide-example')), findsOneWidget, reason: 'record sale is only an example');
    expect(tester.takeException(), isNull);
  });

  // Sim 2026-12-10: from Settings > How it works the buyer guide popped to the first
  // route (the Sell/Buy chooser) and explained a search box that was not there.
  testWidgets('buyer guide from How it works opens the buyer home, not the Sell/Buy chooser', (tester) async {
    await phone(tester);
    final progress = GuideProgress(offline: true);
    final catalog = GuideCatalog(
      buyerHome: () => const Scaffold(
          body: Center(child: TourTarget(id: 'buyer-search', child: Text('Buyer home search')))),
    );
    await tester.pumpWidget(host(Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            key: const Key('to-how'),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => StartPage(
                pressed: ValueNotifier(0),
                onStart: (c) => startGuide(c, catalog.buyerOrder, progress: progress, settle: const Duration(milliseconds: 400)),
              ),
            )),
            child: const Text('What do you want to do?'),
          ),
        ),
      ),
    )));
    await tester.tap(find.byKey(const Key('to-how')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('start')));
    await settle(tester, 30);
    expect(find.text('Buyer home search'), findsOneWidget, reason: 'step 1 explains the search on the buyer home');
    expect(find.text('What do you want to do?'), findsNothing);
    expect(find.text('1 of 7'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await settle(tester, 40); // the guide's 3-second open cap
  });

  testWidgets('buyer guide started on the buyer home stays on it', (tester) async {
    await phone(tester);
    final progress = GuideProgress(offline: true);
    var built = 0;
    final catalog = GuideCatalog(buyerHome: () {
      built++;
      return const Scaffold(body: Text('another home'));
    });
    await tester.pumpWidget(host(Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            key: const Key('to-home'),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => _RegisteredHome(
                onStart: (c) => startGuide(c, catalog.buyerOrder, progress: progress, settle: const Duration(milliseconds: 400)),
              ),
            )),
            child: const Text('What do you want to do?'),
          ),
        ),
      ),
    )));
    await tester.tap(find.byKey(const Key('to-home')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('start')));
    await settle(tester, 30);
    expect(find.text('Buyer home search'), findsOneWidget);
    expect(built, 0, reason: 'the open buyer home is used, not a second one');
    expect(find.text('What do you want to do?'), findsNothing);
    await settle(tester, 40); // the guide's 3-second open cap
  });

  // Owner 2026-12-13: "the tour only shows texts, not the part in the app".
  testWidgets('a step whose list is empty still points at a real part, with the example', (tester) async {
    await phone(tester);
    final progress = GuideProgress(offline: true);
    final guide = Guide(
      id: 'buyer_order',
      role: 'buyer',
      title: () => 'Sample',
      icon: Icons.school,
      steps: [
        GuideStep(
          text: () => 'Tap a product.',
          target: 'missing',
          fallback: const ['send'],
          example: (_) => const Text('Example row'),
        ),
      ],
    );
    await tester.pumpWidget(host(StartPage(
      pressed: ValueNotifier(0),
      onStart: (c) => startGuide(c, guide, progress: progress, settle: const Duration(milliseconds: 50)),
    )));
    await tester.tap(find.byKey(const Key('start')));
    await settle(tester, 40);
    expect(find.text('Tap a product.'), findsOneWidget);
    expect(debugGuideHole, isNotNull, reason: 'the fallback is lit');
    expect(debugGuideHole!.overlaps(tester.getRect(find.text('Send money'))), isTrue);
    expect(find.byKey(const Key('guide-example')), findsOneWidget, reason: 'the list was empty');
    expect(tester.takeException(), isNull);
  });

  // Sim 2026-12-10: "open your cart here" lit up Cart, Messages and the bell together.
  testWidgets('the cart step lights up the cart button only', (tester) async {
    await phone(tester);
    await tester.pumpWidget(host(const Scaffold(body: Align(alignment: Alignment.topRight, child: TopNavActions(cartTourId: 'buyer-cart')))));
    await tester.pump();
    final rect = TourTargets.rectOf('buyer-cart')!;
    final cart = tester.getRect(find.byKey(const ValueKey('top-nav-cart')));
    expect(rect.width, lessThan(cart.width + 1), reason: 'not the whole row of three');
    expect(rect.overlaps(cart), isTrue);
  });

  testWidgets('first-visit card: Show me how or Later, never forced', (tester) async {
    await phone(tester);
    final progress = GuideProgress(offline: true);
    await progress.load();
    await tester.pumpWidget(host(Scaffold(body: GuideOfferCard(role: 'buyer', progress: progress))));
    await tester.pump();
    expect(find.text('New here? Show me how (2 minutes)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('guide-offer-later-buyer')));
    await tester.pump();
    expect(find.byKey(const Key('guide-offer-buyer')), findsNothing);
    expect(progress.later, {'buyer'});
  });

  testWidgets('Settings > How it works lists the guides with ticks', (tester) async {
    await phone(tester);
    final progress = GuideProgress(offline: true);
    await progress.load();
    await progress.markDone('farmer_money_book');
    await tester.pumpWidget(host(HowItWorksScreen(progress: progress, isSeller: true)));
    await tester.pump();
    expect(find.text('For buyers'), findsOneWidget);
    expect(find.text('For farmers'), findsOneWidget);
    expect(find.text('For farmers with their own vehicle'), findsOneWidget);
    expect(find.byKey(const Key('how-buyer_order')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('how-farmer_money_book')), matching: find.text('Finished')),
        findsOneWidget);
    await tester.pumpWidget(host(HowItWorksScreen(progress: progress, isSeller: false)));
    await tester.pump();
    expect(find.text('For farmers'), findsNothing);
  });

  for (final scale in [1.0, 1.75]) {
    testWidgets('guide card and list fit 360px at ${scale}x text', (tester) async {
      await phone(tester);
      final progress = GuideProgress(offline: true);
      await progress.load();
      await tester.pumpWidget(host(
        StartPage(
          pressed: ValueNotifier(0),
          onStart: (c) => startGuide(c, GuideCatalog().buyerOrder.copyWithoutOpen(), progress: progress,
              settle: Duration.zero),
        ),
        scale: scale,
      ));
      await tester.tap(find.byKey(const Key('start')));
      await settle(tester, 25);
      for (var i = 0; i < 6; i++) {
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const Key('guide-next')));
        await settle(tester, 25);
      }
      expect(find.byKey(const Key('guide-finish')), findsOneWidget);
      await tester.pumpWidget(host(HowItWorksScreen(progress: progress, isSeller: true), scale: scale));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('double-tapping start does not stack two guide overlays and progress bar advances', (tester) async {
    await phone(tester);
    final progress = GuideProgress(offline: true);
    await tester.pumpWidget(host(StartPage(
      pressed: ValueNotifier(0),
      onStart: (c) {
        startGuide(c, sample(), progress: progress, settle: Duration.zero);
        startGuide(c, sample(), progress: progress, settle: Duration.zero);
      },
    )));
    await tester.tap(find.byKey(const Key('start')));
    await settle(tester);
    expect(find.byKey(const Key('guide-card')), findsOneWidget);
    final bar1 = tester.widget<LinearProgressIndicator>(find.byKey(const Key('guide-progress')));
    expect(bar1.value, closeTo(1 / 3, 0.01));

    await tester.tap(find.byKey(const Key('guide-next')));
    await settle(tester, 25);
    final bar2 = tester.widget<LinearProgressIndicator>(find.byKey(const Key('guide-progress')));
    expect(bar2.value, closeTo(2 / 3, 0.01));

    await tester.tap(find.byKey(const Key('guide-skip')));
    await settle(tester);
    expect(find.byKey(const Key('guide-card')), findsNothing);
  });

  testWidgets('GuideOfferCard uses elevatedSurface for readable dark-mode contrast', (tester) async {
    await phone(tester);
    AppColors.usePalette(AppPalette.dark);
    addTearDown(() => AppColors.usePalette(AppPalette.light));
    final progress = GuideProgress(offline: true);
    await progress.load();
    await tester.pumpWidget(host(Scaffold(body: GuideOfferCard(role: 'buyer', progress: progress))));
    await tester.pump();
    final container = tester.widget<Container>(find.byKey(const Key('guide-offer-buyer')));
    final decoration = container.decoration as BoxDecoration;
    expect(decoration.color, AppPalette.dark.elevatedSurface);
  });
}

extension on Guide {
  /// The buyer guide without going to the app's home (there is none in a test).
  Guide copyWithoutOpen() => Guide(
        id: id,
        role: role,
        title: title,
        icon: icon,
        steps: [
          for (final s in steps)
            GuideStep(text: s.text, target: s.target, example: s.example, irreversible: s.irreversible),
        ],
      );
}

class _RegisteredHome extends StatefulWidget {
  const _RegisteredHome({required this.onStart});
  final void Function(BuildContext) onStart;
  @override
  State<_RegisteredHome> createState() => _RegisteredHomeState();
}

class _RegisteredHomeState extends State<_RegisteredHome> with GuideHome {
  @override
  String get guideHomeKey => 'buyer';

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Column(children: [
          const TourTarget(id: 'buyer-search', child: Text('Buyer home search')),
          Builder(builder: (c) => TextButton(key: const Key('start'), onPressed: () => widget.onStart(c), child: const Text('start'))),
        ]),
      );
}
