import 'package:flutter_test/flutter_test.dart';
import 'package:multi_game/core/storage/high_score_repository.dart';
import 'package:multi_game/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('HomeScreen displays 2048 tile and opens 2048 game on tap',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'high_score_game_2048': 256});
    final prefs = await SharedPreferences.getInstance();
    final repository = HighScoreRepository(prefs);

    await tester.pumpWidget(
      MultiGameApp(highScoreRepository: repository, showSplash: false),
    );

    expect(find.text('Mini Games'), findsOneWidget);
    expect(find.text('2048'), findsOneWidget);
    expect(find.text('Sudoku'), findsOneWidget);
    expect(find.text('BEST 256'), findsOneWidget);

    await tester.tap(find.text('2048'));
    await tester.pumpAndSettle();

    expect(find.text('New Game'), findsOneWidget);
    expect(find.byTooltip('Undo'), findsOneWidget);
    expect(find.byTooltip('Redo'), findsOneWidget);
    expect(find.text('SCORE'), findsOneWidget);
    expect(find.text('BEST'), findsOneWidget);
    expect(find.text('256'), findsOneWidget);
  });

  testWidgets('HomeScreen opens Sudoku game on tap',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'high_score_game_sudoku': 400});
    final prefs = await SharedPreferences.getInstance();
    final repository = HighScoreRepository(prefs);

    await tester.pumpWidget(
      MultiGameApp(highScoreRepository: repository, showSplash: false),
    );

    expect(find.text('Sudoku'), findsOneWidget);
    expect(find.text('BEST 400'), findsOneWidget);

    await tester.tap(find.text('Sudoku'));
    await tester.pumpAndSettle();

    expect(find.text('MISTAKES'), findsOneWidget);
    expect(find.text('0/3'), findsOneWidget);
    expect(find.text('Notes: OFF'), findsOneWidget);
    expect(find.text('Erase'), findsOneWidget);
    expect(find.text('400'), findsOneWidget);
  });

  testWidgets('HomeScreen opens Chain Reaction game on tap',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(
      {'high_score_game_chain_reaction': 320},
    );
    final prefs = await SharedPreferences.getInstance();
    final repository = HighScoreRepository(prefs);

    await tester.pumpWidget(
      MultiGameApp(highScoreRepository: repository, showSplash: false),
    );

    expect(find.text('Chain Reaction'), findsOneWidget);
    expect(find.text('BEST 320'), findsOneWidget);

    await tester.tap(find.text('Chain Reaction'));
    await tester.pumpAndSettle();

    expect(find.text("Cyan's Turn"), findsOneWidget);
    expect(find.text('320'), findsOneWidget);
  });

  testWidgets('SplashScreen displays logo and transitions to HomeScreen',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repository = HighScoreRepository(prefs);

    await tester.pumpWidget(MultiGameApp(highScoreRepository: repository));

    expect(find.text('MINI GAMES'), findsOneWidget);
    expect(find.text('OFFLINE ARCADE'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pumpAndSettle();

    expect(find.text('Mini Games'), findsOneWidget);
  });
}
