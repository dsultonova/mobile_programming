
sealed class SearchEvent {
  const SearchEvent();
}

class SearchSubmitted extends SearchEvent {
  const SearchSubmitted(this.query);

  final String query;
}

class SearchCleared extends SearchEvent {
  const SearchCleared();
}
