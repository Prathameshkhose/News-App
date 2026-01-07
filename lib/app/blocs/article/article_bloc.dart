import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../models/article_model.dart';
import '../../repos/article_repo.dart';

part 'article_event.dart';
part 'article_state.dart';

class ArticleBloc extends Bloc<ArticleEvent, ArticleState> {
  int _currentPage = 1;
  final int _pageSize = 20;
  String? _category;
  bool _isFetching = false; // 👈 prevents duplicate calls

  ArticleBloc() : super(ArticleInitial()) {
    on<ArticleInitialFetchEvent>(_onInitialFetch);
    on<ArticleLoadMoreEvent>(_onLoadMore);
  }

  /* ---------------- Initial Fetch ---------------- */

  Future<void> _onInitialFetch(
      ArticleInitialFetchEvent event,
      Emitter<ArticleState> emit,
      ) async {
    if (_isFetching) return;
    _isFetching = true;

    emit(ArticleLoadingState());
    _currentPage = 1;
    _category = event.category;

    try {
      final articleData = await ArticleRepo.fetchArticle(
        page: _currentPage,
        pageSize: _pageSize,
        category: _category ?? '',
      );

      if (articleData == null) {
        emit(ArticleErrorState(message: "Failed to fetch articles"));
      } else {
        emit(
          ArticleFetchSuccessfulState(
            article: articleData,
            hasReachedMax: articleData.articles.length < _pageSize,
          ),
        );
      }
    } catch (e) {
      emit(ArticleErrorState(message: e.toString()));
    } finally {
      _isFetching = false;
    }
  }

  /* ---------------- Load More ---------------- */

  Future<void> _onLoadMore(
      ArticleLoadMoreEvent event,
      Emitter<ArticleState> emit,
      ) async {
    final currentState = state;

    if (_isFetching ||
        currentState is! ArticleFetchSuccessfulState ||
        currentState.hasReachedMax) {
      return;
    }

    _isFetching = true;
    _currentPage++;

    try {
      final articleData = await ArticleRepo.fetchArticle(
        page: _currentPage,
        pageSize: _pageSize,
        category: _category ?? '',
      );

      if (articleData == null || articleData.articles.isEmpty) {
        emit(currentState.copyWith(hasReachedMax: true));
      } else {
        emit(
          currentState.copyWith(
            article: ModelArticle(
              status: articleData.status,
              totalResults: articleData.totalResults,
              articles: [
                ...currentState.article.articles,
                ...articleData.articles,
              ],
            ),
            hasReachedMax: articleData.articles.length < _pageSize,
          ),
        );
      }
    } catch (_) {
      emit(currentState);
    } finally {
      _isFetching = false;
    }
  }
}
