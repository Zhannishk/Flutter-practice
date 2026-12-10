import 'package:travel_planner/core/api/api_exception.dart';

/// The four states every list screen shows (R21). Screens switch on it.
/// The subclasses share this file because a sealed class only allows subclasses in its own library.
sealed class ListState<T> {
  const ListState();
}

final class ListLoading<T> extends ListState<T> {
  const ListLoading();
}

final class ListFailed<T> extends ListState<T> {
  const ListFailed(this.error);

  final ApiException error;
}

final class ListEmpty<T> extends ListState<T> {
  const ListEmpty();
}

final class ListLoaded<T> extends ListState<T> {
  const ListLoaded(this.items);

  final List<T> items;
}
