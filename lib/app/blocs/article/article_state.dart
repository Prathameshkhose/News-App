part of 'article_bloc.dart';

@immutable
abstract class ArticleState {}

abstract class ArticleActionState extends ArticleState {}

class ArticleInitial extends ArticleState {}

class ArticleLoadingState extends ArticleState {}

class ArticleFetchSuccessfulState extends ArticleState {
  final ModelArticle article;
  final bool hasReachedMax;

  ArticleFetchSuccessfulState({
    required this.article,
    this.hasReachedMax = false,
  });

  ArticleFetchSuccessfulState copyWith({
    ModelArticle? article,
    bool? hasReachedMax,
  }) {
    return ArticleFetchSuccessfulState(
      article: article ?? this.article,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }
}

class ArticleErrorState extends ArticleState {
  final String message;
  ArticleErrorState({required this.message});
}
