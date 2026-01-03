import 'package:flutter/material.dart';
import 'recipe.dart';
import 'recipe_service.dart';
import 'add_recipe_page.dart';
import 'recipe_details_page.dart';
import '_empty_state.dart';

class RecipeListPage extends StatefulWidget {
  const RecipeListPage({super.key});

  @override
  State<RecipeListPage> createState() => _RecipeListPageState();
}

class _RecipeListPageState extends State<RecipeListPage> {
  List<Recipe> _recipes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  Future<void> _loadRecipes() async {
    setState(() => _isLoading = true);
    final recipes = await RecipeService.fetchRecipes();
    setState(() {
      _recipes = recipes;
      _isLoading = false;
    });
  }

  Future<void> _addRecipe(Recipe recipe) async {
    final success = await RecipeService.addRecipe(recipe);
    if (success) {
      _loadRecipes(); // Refresh the list
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Recipe added successfully!')),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Failed to add recipe')));
      }
    }
  }

  void _deleteRecipe(Recipe recipe) async {
    if (recipe.id != null) {
      final success = await RecipeService.deleteRecipe(recipe.id!);
      if (success) {
        _loadRecipes(); // Refresh the list
      }
    } else {
      setState(() {
        _recipes.remove(recipe);
      });
    }
  }

  void _openAddRecipePage() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddRecipePage(onSave: _addRecipe),
      ),
    );
  }

  void _openDetailsPage(Recipe recipe) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => RecipeDetailsPage(
          recipe: recipe,
          onDelete: () {
            _deleteRecipe(recipe);
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Modern SliverAppBar with gradient
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: const Color(0xFF2E7D32),
            flexibleSpace: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [const Color(0xFF2E7D32), const Color(0xFF1B5E20)],
                ),
              ),
              child: FlexibleSpaceBar(
                title: const Text(
                  'Culinary Companion',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 20,
                  ),
                ),
                centerTitle: true,
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF2E7D32),
                        const Color(0xFF1B5E20),
                      ],
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.restaurant_menu,
                      size: 48,
                      color: Colors.white24,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Header section with stats
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E7D32).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.restaurant,
                              size: 16,
                              color: const Color(0xFF2E7D32),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${_recipes.length} Recipe${_recipes.length != 1 ? 's' : ''}',
                              style: const TextStyle(
                                color: Color(0xFF2E7D32),
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      if (_recipes.isNotEmpty)
                        IconButton(
                          onPressed: () {
                            // Could add search/filter functionality
                          },
                          icon: const Icon(
                            Icons.search,
                            color: Color(0xFF666666),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _recipes.isEmpty
                        ? 'Start Your Culinary Journey'
                        : 'Your Recipe Collection',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1C1C1C),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _recipes.isEmpty
                        ? 'Create your first recipe and begin exploring the world of cooking!'
                        : 'Discover delicious recipes in your personal collection',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF666666),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Recipe list or empty state
          _isLoading
              ? SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(50),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                )
              : _recipes.isEmpty
              ? const SliverToBoxAdapter(child: EmptyState())
              : SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final recipe = _recipes[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => _openDetailsPage(recipe),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 60,
                                        height: 60,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          gradient: const LinearGradient(
                                            colors: [
                                              Color(0xFF2E7D32),
                                              Color(0xFF4CAF50),
                                            ],
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.restaurant,
                                          color: Colors.white,
                                          size: 28,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              recipe.title,
                                              style: theme.textTheme.titleMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: const Color(
                                                      0xFF1C1C1C,
                                                    ),
                                                  ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              recipe.description,
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                    color: const Color(
                                                      0xFF666666,
                                                    ),
                                                    height: 1.3,
                                                  ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_forward_ios,
                                        size: 16,
                                        color: const Color(0xFF999999),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(
                                            0xFFFF8F00,
                                          ).withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.shopping_basket,
                                              size: 14,
                                              color: const Color(0xFFFF8F00),
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${recipe.ingredients.split('\n').length} ingredients',
                                              style: const TextStyle(
                                                color: Color(0xFFFF8F00),
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(
                                            0xFFD32F2F,
                                          ).withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.timer,
                                              size: 14,
                                              color: const Color(0xFFD32F2F),
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${recipe.steps.split('\n').length} steps',
                                              style: const TextStyle(
                                                color: Color(0xFFD32F2F),
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }, childCount: _recipes.length),
                  ),
                ),

          // Bottom padding for FAB
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddRecipePage,
        icon: const Icon(Icons.add, size: 24),
        label: const Text(
          'New Recipe',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: const Color(0xFFFF8F00),
        foregroundColor: Colors.white,
        elevation: 8,
      ),
    );
  }
}
