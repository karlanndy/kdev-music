class PlaylistModel {
  const PlaylistModel({
    required this.id,
    required this.name,
    required this.createdAtMs,
    this.itemIds = const [],
  });

  final String id;
  final String name;
  final int createdAtMs;
  final List<String> itemIds;

  PlaylistModel copyWith({
    String? name,
    List<String>? itemIds,
  }) {
    return PlaylistModel(
      id: id,
      name: name ?? this.name,
      createdAtMs: createdAtMs,
      itemIds: itemIds ?? this.itemIds,
    );
  }
}
