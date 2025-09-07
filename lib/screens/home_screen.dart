// ignore_for_file: no_leading_underscores_for_local_identifiers
import 'package:api_part2/models/article_model.dart';
import 'package:api_part2/services/article_service.dart';
import 'package:api_part2/widgets/custom_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = ArticleService();
  final _searchCtrl = TextEditingController();
  List<Article> _allArticles = [];
  List<Article> _filtered = [];
  bool _loading = true;
  final String _selectedCategory = 'All';
  late Future<void> _articlesFuture;
  final List<String> _categories = ['All', 'Technology', 'Sports', 'Lifestyle'];

  @override
  void initState() {
    super.initState();
    _articlesFuture = _loadArticles();
    // _searchCtrl.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadArticles() async {
    setState(() => _loading = true);
    final list = await _service.fetchAllArticles();

    // Sort articles by publishedAt (newest first)
    // list.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));

    setState(() {
      _allArticles = list;
      _filtered = list;
      _loading = false;
    });
  }

  // void _onSearchChanged() {
  //   _applyFilters();
  // }

  void _applyFilters() {
    final query = _searchCtrl.text.toLowerCase();
    setState(() {
      _filtered = _allArticles.where((a) {
        final matchesCategory = _selectedCategory == 'All' || a.category == _selectedCategory;
        final matchesSearch = a.title.toLowerCase().contains(query);
        return matchesCategory && matchesSearch;
      }).toList();
    });
  }

  Future<void> _openAddArticleDialog(BuildContext context) async {
    final titleController = TextEditingController();
    final authorController = TextEditingController();
    final contentController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isSaving = false;
    bool isActive = true;

    await showDialog<void>(
      context: context,
      barrierDismissible: !isSaving,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setLocalState) {
            List<String> _toList(String raw) {
              return raw
                  .split(RegExp(r'[\n,]'))
                  .map((s) => s.trim())
                  .where((s) => s.isNotEmpty)
                  .toList();
            }

            Future<void> save() async {
              if (isSaving) return;
              if (!formKey.currentState!.validate()) return;

              setLocalState(() => isSaving = true);
              try {
                final payload = {
                  'title': titleController.text.trim(),
                  'name': authorController.text.trim(),
                  'content': _toList(contentController.text),
                  'isActive': isActive,
                };

                final Map res = await ArticleService().createArticle(payload);

                final created = (res['article'] ?? res);
                final newArticle = Article.fromJson(created);

                setState(() {
                  _allArticles.insert(0, newArticle);
                  _applyFilters();
                });

                if (ctx.mounted) Navigator.of(ctx).pop();
                if (ctx.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Article added successfully')),
                  );
                }
              } catch (e) {
                setLocalState(() => isSaving = false);
                if (mounted) {
                  // ignore: use_build_context_synchronously
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to add article')),
                  );
                }
              }
            }

            return AlertDialog(
              title: const Text('Add Article'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextFormField(
                            controller: titleController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Title',
                              border: OutlineInputBorder(),
                            ),
                            validator:
                                (v) =>
                                    (v == null || v.trim().isEmpty)
                                        ? 'required'
                                        : null,
                          ),

                          SizedBox(height: 12.h),
                          TextFormField(
                            controller: authorController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Author / Name',
                              border: OutlineInputBorder(),
                            ),
                            validator:
                                (v) =>
                                    (v == null || v.trim().isEmpty)
                                        ? 'required'
                                        : null,
                          ),

                          SizedBox(height: 12.h),
                          TextFormField(
                            controller: contentController,
                            textInputAction: TextInputAction.newline,
                            keyboardType: TextInputType.multiline,
                            minLines: 4,
                            maxLines: 8,
                            decoration: const InputDecoration(
                              labelText:
                                  'Content (separate paragraphs by new line)',
                              alignLabelWithHint: true,
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) {
                              final items =
                                  v == null
                                      ? []
                                      : v
                                          .trim()
                                          .split(RegExp(r'[\n,]'))
                                          .where((s) => s.trim().isNotEmpty)
                                          .toList();
                              return items.isEmpty
                                  ? 'Atleast one content item'
                                  : null;
                            },
                          ),
                          SizedBox(height: 8.h),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            value: isActive,
                            onChanged:
                                (val) => setLocalState(() => isActive = val),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.of(ctx).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton.icon(
                  onPressed: save,
                  label: const Text('Save'),
                  icon:
                      isSaving
                          ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : const Icon(Icons.save),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _statusChip(bool active) {
    return Chip(
      label: Text(active ? 'Active' : 'Inactive'),
      visualDensity: VisualDensity.compact,
      side: BorderSide(color: active ? Colors.green : Colors.grey),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddArticleDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      appBar: AppBar(
        title: const Text('Articles'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20.h),

            SizedBox(height: 10.h),

            FutureBuilder(
              future: _articlesFuture,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return SizedBox(
                    height: ScreenUtil().screenHeight * 0.6,
                    child: const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CustomText('No equipment article to display...'),
                      ),
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return SizedBox(
                    height: ScreenUtil().screenHeight * 0.6,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator.adaptive(
                            strokeWidth: 3,
                          ),
                          SizedBox(height: 10.h),
                          const CustomText(
                            'Waiting for the equipment articles to display...',
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (_filtered.isEmpty) {
                  return Padding(
                    padding: EdgeInsets.only(top: 20.h),
                    child: const Center(
                      child: CustomText('No equipment article to display...'),
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  shrinkWrap: true,
                  itemCount: _filtered.length,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final article = _filtered[index];
                    final preview =
                        article.content.isNotEmpty ? article.content.first : '';
                    return Card(
                      elevation: 1,
                      child: InkWell(
                        onTap: () {
                          debugPrint('Tapped index: $index: ${article.id}');
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: ScreenUtil().setWidth(15),
                            vertical: ScreenUtil().setHeight(15),
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: CustomText(
                                            article.title.isEmpty
                                                ? 'Untitled'
                                                : article.title,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            maxLines: 2,
                                          ),
                                        ),
                                        _statusChip(article.isActive),
                                      ],
                                    ),

                                    SizedBox(height: 4.h),
                                    CustomText(article.name, fontSize: 13.sp),
                                    if (preview.isNotEmpty) ...[
                                      SizedBox(height: 6.h),
                                      CustomText(
                                        preview,
                                        fontSize: 12.sp,
                                        maxLines: 2,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
