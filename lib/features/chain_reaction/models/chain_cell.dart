import 'package:equatable/equatable.dart';

/// State of a single cell on the 9x6 Chain Reaction grid.
class ChainCell extends Equatable {
  const ChainCell({
    this.owner,
    this.orbCount = 0,
  });

  final int? owner;
  final int orbCount;

  bool get isEmpty => orbCount == 0 || owner == null;

  ChainCell copyWith({
    int? owner,
    bool clearOwner = false,
    int? orbCount,
  }) {
    return ChainCell(
      owner: clearOwner ? null : (owner ?? this.owner),
      orbCount: orbCount ?? this.orbCount,
    );
  }

  @override
  List<Object?> get props => [owner, orbCount];
}
