

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category_model.dart';

class CategoryRepo{
  static Future<List<ModelCategory>> fetchCategory() async {
    var client = http.Client();
    List<ModelCategory> category = [];

    try {
      var response = await client.get(
        Uri.parse('https://newsapi.org/v2/top-headlines/sources?category&apiKey=f6b48a0d136943efbed7e774f9d8fbea'),
      );

      if (response.statusCode == 200) {


        var result = jsonDecode(response.body);
        print("Response body: ${result}");
        // Validate the structure of the response
        if (result !=null && result['status'] == 'ok' && result['sources'] is List) {
          // List<dynamic> data = result['sources'];

          // Loop through each product in the data array and convert it to a Datum object
          // for (var item in data) {
          //   Map<String, dynamic> categoryMap = item;
          //   print(item);
            ModelCategory categorys = ModelCategory.fromJson(result);
            category.add(categorys);
          // }
        } else {
          throw Exception("Invalid response structure or status is false");
        }
      } else {
        throw Exception('Failed to load category, status code: ${response.statusCode}');
      }
    } catch (e) {
      print("Error fetching category: $e");
      return [];
    } finally {
      client.close(); // Close the client to prevent resource leakage
    }

    return category;
  }
}