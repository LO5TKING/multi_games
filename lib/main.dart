import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multi_game/core/registry/game_registry.dart';
import 'package:multi_game/core/storage/high_score_repository.dart';
import 'package:multi_game/features/home/cubit/home_cubit.dart';
import 'package:multi_game/features/home/view/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final highScoreRepository = HighScoreRepository(prefs);

  runApp(MultiGameApp(highScoreRepository: highScoreRepository));
}

/// Root application widget providing shared repositories and home state.
class MultiGameApp extends StatelessWidget {
  const MultiGameApp({
    super.key,
    required this.highScoreRepository,
  });

  final HighScoreRepository highScoreRepository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<HighScoreRepository>.value(
      value: highScoreRepository,
      child: BlocProvider(
        create: (_) => HomeCubit(
          highScoreRepository: highScoreRepository,
          games: GameRegistry.games,
        )..loadHighScores(),
        child: MaterialApp(
          title: 'Mini Games',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF8F7A66),
            ),
            useMaterial3: true,
          ),
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
