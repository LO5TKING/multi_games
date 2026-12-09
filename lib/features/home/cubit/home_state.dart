import 'package:equatable/equatable.dart';

/// State for the home screen holding cached high scores per game ID.
class HomeState extends Equatable {
  const HomeState({this.highScores = const {}});

  final Map<String, int> highScores;

  int highScoreFor(String gameId) => highScores[gameId] ?? 0;

  @override
  List<Object?> get props => [highScores];
}
