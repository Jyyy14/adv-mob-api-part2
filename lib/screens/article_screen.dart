// ignore_for_file: no_leading_underscores_for_local_identifiers

import 'package:api_part2/constants.dart';
import 'package:api_part2/models/article_model.dart';
import 'package:api_part2/widgets/custom_text.dart';
import 'package:flutter/material.dart';

class ArticleScreen extends StatefulWidget {
  final Article article;
  const ArticleScreen({super.key, required this.article});

  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.article.title)),
      body: Padding(
        padding: const EdgeInsets.all(kPadding),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                widget.article.id.toUpperCase(),
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 8),
              CustomText(
                widget.article.title,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
              const SizedBox(height: 4),
              CustomText('By ${widget.article.name} ', color: Colors.grey),
              const SizedBox(height: 16),
              // if (article.content.isNotEmpty)
              //   AspectRatio(
              //     aspectRatio: 16 / 9,
              //     child: Container(
              //       color: Colors.black12,
              //       child: const Center(child: Icon(Icons.image, size: 64)),
              //     ),
              //   ),
              const SizedBox(height: 16),
              CustomText(widget.article.content as String, fontSize: 16),
            ],
          ),
        ),
      ),
    );
  }

  
}
