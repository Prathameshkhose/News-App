import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:newsapp/app/view/articles/article_details.dart';

import '../../blocs/article/article_bloc.dart';
import '../../models/article_model.dart';

class HomeScreen extends StatefulWidget {
  final String? category;

  const HomeScreen({
    super.key,
    this.category,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final ArticleBloc articleBloc;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    articleBloc = ArticleBloc();
    articleBloc.add(ArticleInitialFetchEvent(widget.category));
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    articleBloc.close(); // 👈 IMPORTANT
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      articleBloc.add(ArticleLoadMoreEvent(widget.category)); // ✅ no category here
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  Future<void> _onRefresh() async {
    articleBloc.add(ArticleInitialFetchEvent(widget.category));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: articleBloc,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FD),
        body: RefreshIndicator(
          onRefresh: _onRefresh,
          color: Colors.blueAccent,
          child: CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              _buildAppBar(),
              SliverToBoxAdapter(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  /* ---------------- UI Builders ---------------- */

  Widget _buildBody() {
    return BlocBuilder<ArticleBloc, ArticleState>(
      builder: (context, state) {
        if (state is ArticleFetchSuccessfulState) {
          final articles = state.article.articles;

          if (articles.isEmpty) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 100),
              child: Center(child: Text("No articles found")),
            );
          }

          final featureArticle = articles.first;
          final listArticles = articles.skip(1).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
                child: Text(
                  "Top Story",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              _buildFeatureCard(context, featureArticle),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 25, 20, 15),
                child: Text(
                  "Latest News",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: listArticles.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) =>
                    _buildArticleItem(context, listArticles[index]),
              ),
              _buildFooter(state.hasReachedMax),
              const SizedBox(height: 30),
            ],
          );
        }

        if (state is ArticleErrorState) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 100),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(state.message, textAlign: TextAlign.center),
                TextButton(
                  onPressed: _onRefresh,
                  child: const Text("Try Again"),
                ),
              ],
            ),
          );
        }

        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 100),
          child: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }

  Widget _buildFooter(bool hasReachedMax) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: hasReachedMax
            ? const Text(
          "You've reached the end",
          style: TextStyle(color: Colors.grey),
        )
            : const CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }

  SliverAppBar _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      floating: true,
      pinned: true,
      backgroundColor: Colors.white,
      flexibleSpace: const FlexibleSpaceBar(
        titlePadding: EdgeInsets.only(left: 20, bottom: 16),
        title: Text(
          "News",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 24,
          ),
        ),
      ),
    );
  }

  /* ---------------- Cards ---------------- */

  Widget _buildFeatureCard(BuildContext context, Article article) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ArticleDetails(article: article),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        height: 240,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          image: article.urlToImage != null
              ? DecorationImage(
            image: NetworkImage(article.urlToImage!),
            fit: BoxFit.cover,
          )
              : null,
          color: Colors.grey[300],
        ),
      ),
    );
  }

  Widget _buildArticleItem(BuildContext context, Article article) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ArticleDetails(article: article),
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              article.urlToImage ?? '',
              height: 100,
              width: 100,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 100,
                width: 100,
                color: Colors.grey[200],
                child: const Icon(Icons.image),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              article.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
