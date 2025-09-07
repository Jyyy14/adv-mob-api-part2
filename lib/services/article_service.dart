import 'dart:convert';
import 'package:api_part2/constants.dart';
import 'package:api_part2/models/article_model.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart';


class ArticleService {
  Future<List<Article>> fetchAllArticles() async {
    final raw = await rootBundle.loadString(mockArticlesPath);
    final data = json.decode(raw) as Map<String, dynamic>;
    final list = (data['articles'] as List<dynamic>)
        .map((e) => Article.fromJson(e as Map<String, dynamic>))
        .toList();
    return list;
  }

  Future<List<Article>> searchArticles(String query) async {
    final all = await fetchAllArticles();
    if (query.trim().isEmpty) return all;
    final q = query.toLowerCase();
    return all.where((a) => a.title.toLowerCase().contains(q)).toList();
  }

  Future<Map> createArticle(dynamic article) async{
    final response = await post(Uri.parse('$host/api/articles'),
        headers:{
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(article),
    );


    if(response.statusCode == 200 || response.statusCode == 201){
      final mapData = jsonDecode(response.body) as Map<String, dynamic>;
      return mapData;
    } else{
      throw Exception('Failed to create article: ${response.statusCode} ${response.body}');
    }
  }

  Future<Map> updateArticle(String id, dynamic article) async{
    final response = await put(Uri.parse('$host/api/articles/$id'),
      headers:{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(article.toJson()),
    );

    if(response.statusCode == 200 || response.statusCode == 201){
      final mapData = jsonDecode(response.body) as Map<String, dynamic>;
      return mapData;
    } else{
      throw Exception('Failed to update article: ${response.statusCode} ${response.body}');
    }
  }
}
