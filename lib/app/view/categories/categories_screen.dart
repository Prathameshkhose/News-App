import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:newsapp/app/models/category_model.dart';
import 'package:newsapp/app/view/home/home_screen.dart';

import '../../blocs/category/category_bloc.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final CategoryBloc categoryBloc = CategoryBloc();

  @override
  void initState() {
    super.initState();
    categoryBloc.add(CategoryInitialFetchEvent());
  }

  final Map<String, IconData> categoryIcons = {
    'business': Icons.business_center_rounded,
    'entertainment': Icons.movie_creation_rounded,
    'general': Icons.public_rounded,
    'health': Icons.health_and_safety_rounded,
    'science': Icons.science_rounded,
    'sports': Icons.sports_soccer_rounded,
    'technology': Icons.biotech_rounded,
  };

  final Map<String, List<Color>> categoryGradients = {
    'business': [Colors.blue.shade400, Colors.blue.shade900],
    'entertainment': [Colors.purple.shade400, Colors.purple.shade900],
    'general': [Colors.orange.shade400, Colors.orange.shade900],
    'health': [Colors.green.shade400, Colors.green.shade900],
    'science': [Colors.teal.shade400, Colors.teal.shade900],
    'sports': [Colors.red.shade400, Colors.red.shade900],
    'technology': [Colors.indigo.shade400, Colors.indigo.shade900],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          "Discover News",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: BlocConsumer<CategoryBloc, CategoryState>(
        bloc: categoryBloc,
        listener: (context, state) {},
        builder: (context, state) {
          if (state is CategoryFetchSuccessfulState) {
            final List<ModelCategory> categoryList = state.category;
            final List<Source> allSources =
                categoryList.expand((cat) => cat.sources).toList();
            return _buildCategoryList(allSources);
          }

          if (state is CategoryErrorState) {
            return const Center(child: Text("Failed to load categories"));
          }

          return const Center(
            child: CircularProgressIndicator(
              color: Colors.redAccent,
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategoryList(List<Source> sources) {
    final uniqueCategories = <String, Source>{};

    for (var source in sources) {
      if (source.category != null &&
          !uniqueCategories.containsKey(source.category)) {
        uniqueCategories[source.category!] = source;
      }
    }

    final List<Source> uniqueCategorySources = uniqueCategories.values.toList();

    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      itemCount: uniqueCategorySources.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        Source source = uniqueCategorySources[index];
        String category = source.category?.toLowerCase() ?? "general";
        
        List<Color> gradient = categoryGradients[category] ??
            [Colors.grey.shade400, Colors.grey.shade900];
        IconData icon = categoryIcons[category] ?? Icons.category_rounded;

        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => HomeScreen(category: source.category),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                colors: gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: gradient.last.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -15,
                  bottom: -15,
                  child: Icon(
                    icon,
                    size: 100,
                    color: Colors.white.withOpacity(0.2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          icon,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        source.category?.toUpperCase() ?? "",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      const Text(
                        "Latest updates",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
