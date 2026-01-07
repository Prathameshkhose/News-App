part of 'article_bloc.dart';

@immutable
abstract class ArticleEvent {}


class ArticleInitialFetchEvent extends ArticleEvent{
  final String? category;
  ArticleInitialFetchEvent(this.category);
}

class ArticleLoadMoreEvent extends ArticleEvent{
  final String? category;

  ArticleLoadMoreEvent(this.category);
}

class ArticleNavigateButtonEvent extends ArticleEvent{
  ArticleNavigateButtonEvent();
}
