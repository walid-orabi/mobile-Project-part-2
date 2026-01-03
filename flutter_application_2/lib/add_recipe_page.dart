import 'package:flutter/material.dart';
import 'recipe.dart';

class AddRecipePage extends StatefulWidget {
  final void Function(Recipe) onSave;

  const AddRecipePage({
    super.key,
    required this.onSave,
  });

  @override
  State<AddRecipePage> createState() => _AddRecipePageState();
}

class _AddRecipePageState extends State<AddRecipePage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _ingredientsController = TextEditingController();
  final _stepsController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState?.validate() != true) return;

    final recipe = Recipe(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      ingredients: _ingredientsController.text.trim(),
      steps: _stepsController.text.trim(),
    );

    widget.onSave(recipe);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    InputDecoration inputDecoration(String label, {String? hint}) {
      return InputDecoration(
        labelText: label,
        hintText: hint,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Recipe'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text(
                'Recipe info',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: inputDecoration('Title', hint: 'e.g. Pancakes'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                decoration: inputDecoration(
                  'Description',
                  hint: 'Short description of the dish',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 24),
              Text(
                'Ingredients',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _ingredientsController,
                decoration: inputDecoration(
                  'Ingredients (one per line)',
                  hint: 'Flour\nEggs\nMilk\nSugar',
                ),
                maxLines: 5,
              ),
              const SizedBox(height: 24),
              Text(
                'Steps',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _stepsController,
                decoration: inputDecoration(
                  'Steps (one per line)',
                  hint: '1. Mix ingredients\n2. Heat pan\n3. Cook both sides',
                ),
                maxLines: 6,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: const Text('Save recipe'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
