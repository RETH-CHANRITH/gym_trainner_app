import 'package:flutter_riverpod/flutter_riverpod.dart';

final favoriteControllerProvider = NotifierProvider<FavoriteController, Set<String>>(FavoriteController.new);

class FavoriteController extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  bool isFavorite(String id) => state.contains(id);

  void toggle(String id) {
    final next = Set<String>.from(state);
    if (!next.add(id)) next.remove(id);
    state = Set.unmodifiable(next);
  }
}
