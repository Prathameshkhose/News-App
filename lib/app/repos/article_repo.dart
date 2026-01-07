import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article_model.dart';

class ArticleRepo {
  static Future<ModelArticle?> fetchArticle({required String category,int page = 1, int pageSize = 20}) async {
    var client = http.Client();
    ModelArticle? article;

    try {
      var response = await client.get(
        Uri.parse(
            'https://newsapi.org/v2/top-headlines?country=us&category=$category&page=$page&pageSize=$pageSize&apiKey=f6b48a0d136943efbed7e774f9d8fbea'),
      );

      if (response.statusCode == 200) {
        var result = jsonDecode(response.body);
        if (result != null && result['status'] == 'ok' && result['articles'] is List) {
          article = ModelArticle.fromJson(result);
        } else {
          throw Exception("Invalid response structure or status is false");
        }
      } else {
        throw Exception('Failed to load Article, status code: ${response.statusCode}');
      }
    } catch (e) {
      print("Error fetching Article: $e");
    } finally {
      client.close();
    }

    return article;
  }
}
