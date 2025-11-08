import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../../providers/app_state.dart';
import '../../models/category.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final t = appState.localizations.t;
    
    final expenseCategories = appState.getExpenseCategories();
    final incomeCategories = appState.getIncomeCategories();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t('categories')),
          bottom: TabBar(
            tabs: [
              Tab(text: t('expense_categories')),
              Tab(text: t('income_categories')),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildCategoryList(expenseCategories, false),
            _buildCategoryList(incomeCategories, true),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showCategoryDialog(context),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildCategoryList(List<Category> categories, bool isIncome) {
    if (categories.isEmpty) {
      return const Center(
        child: Text('No categories'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Color(category.colorHex),
              child: Icon(
                _getIconData(category.iconName),
                color: Colors.white,
              ),
            ),
            title: Text(category.name),
            subtitle: category.monthlyLimit != null
                ? Text('Limit: ${category.monthlyLimit!.toStringAsFixed(2)}')
                : null,
            trailing: category.isDefault
                ? const Chip(label: Text('Default'), visualDensity: VisualDensity.compact)
                : IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _showCategoryDialog(context, category: category),
                  ),
            onTap: () => _showCategoryDialog(context, category: category),
          ),
        );
      },
    );
  }

  Future<void> _showCategoryDialog(BuildContext context, {Category? category}) async {
    final appState = Provider.of<AppState>(context, listen: false);
    final t = appState.localizations.t;
    
    final nameController = TextEditingController(text: category?.name);
    final limitController = TextEditingController(
      text: category?.monthlyLimit?.toString() ?? '',
    );
    
    Color selectedColor = category != null 
        ? Color(category.colorHex) 
        : Colors.blue;
    String selectedIcon = category?.iconName ?? 'category';
    bool isIncome = category?.isIncome ?? false;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(category == null ? t('add_category') : t('edit_category')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: t('category_name'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Type Toggle
                if (category == null)
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: SizedBox(
                            width: double.infinity,
                            child: Text(t('expense'), textAlign: TextAlign.center),
                          ),
                          selected: !isIncome,
                          onSelected: (selected) {
                            if (selected) setState(() => isIncome = false);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          label: SizedBox(
                            width: double.infinity,
                            child: Text(t('income'), textAlign: TextAlign.center),
                          ),
                          selected: isIncome,
                          onSelected: (selected) {
                            if (selected) setState(() => isIncome = true);
                          },
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 16),
                
                // Color Picker
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(t('select_color')),
                  leading: CircleAvatar(backgroundColor: selectedColor),
                  onTap: () async {
                    await showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(t('select_color')),
                        content: SingleChildScrollView(
                          child: BlockPicker(
                            pickerColor: selectedColor,
                            onColorChanged: (color) {
                              selectedColor = color;
                              setState(() {});
                            },
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(t('ok')),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                
                // Icon Selector
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(t('select_icon')),
                  leading: Icon(_getIconData(selectedIcon)),
                  onTap: () async {
                    final icon = await showDialog<String>(
                      context: context,
                      builder: (context) => _IconPickerDialog(selectedIcon: selectedIcon),
                    );
                    if (icon != null) {
                      selectedIcon = icon;
                      setState(() {});
                    }
                  },
                ),
                
                const SizedBox(height: 16),
                TextField(
                  controller: limitController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: t('monthly_limit'),
                    hintText: '0.00',
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            if (category != null && !category.isDefault)
              TextButton(
                onPressed: () => Navigator.of(context).pop({'delete': true}),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: Text(t('delete')),
              ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(t('cancel')),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop({
                'name': nameController.text,
                'color': selectedColor.value,
                'icon': selectedIcon,
                'isIncome': isIncome,
                'limit': double.tryParse(limitController.text),
              }),
              child: Text(t('save')),
            ),
          ],
        ),
      ),
    );

    if (result == null) return;

    if (result['delete'] == true && category != null) {
      await _deleteCategory(context, category);
      return;
    }

    final name = result['name'] as String?;
    if (name == null || name.isEmpty) return;

    try {
      if (category == null) {
        await appState.addCategory(
          Category(
            name: name,
            colorHex: result['color'] as int,
            iconName: result['icon'] as String,
            isIncome: result['isIncome'] as bool,
            monthlyLimit: result['limit'] as double?,
          ),
        );
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t('category_added'))),
        );
      } else {
        await appState.updateCategory(
          category.copyWith(
            name: name,
            colorHex: result['color'] as int,
            iconName: result['icon'] as String,
            monthlyLimit: result['limit'] as double?,
          ),
        );
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t('category_updated'))),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${t('error')}: $e')),
      );
    }
  }

  Future<void> _deleteCategory(BuildContext context, Category category) async {
    final appState = Provider.of<AppState>(context, listen: false);
    final t = appState.localizations.t;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t('confirm_delete')),
        content: Text(t('confirm_delete_category')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(t('delete')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await appState.deleteCategory(category.id);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t('category_deleted'))),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${t('error')}: $e')),
        );
      }
    }
  }

  IconData _getIconData(String iconName) {
    final iconMap = {
      'restaurant': Icons.restaurant,
      'directions_car': Icons.directions_car,
      'shopping_cart': Icons.shopping_cart,
      'movie': Icons.movie,
      'receipt': Icons.receipt,
      'local_hospital': Icons.local_hospital,
      'school': Icons.school,
      'more_horiz': Icons.more_horiz,
      'payments': Icons.payments,
      'trending_up': Icons.trending_up,
      'attach_money': Icons.attach_money,
      'home': Icons.home,
      'phone': Icons.phone,
      'electric_bolt': Icons.electric_bolt,
      'water_drop': Icons.water_drop,
      'wifi': Icons.wifi,
      'sports_esports': Icons.sports_esports,
      'fitness_center': Icons.fitness_center,
      'pets': Icons.pets,
      'child_care': Icons.child_care,
    };
    return iconMap[iconName] ?? Icons.category;
  }
}

class _IconPickerDialog extends StatelessWidget {
  final String selectedIcon;

  const _IconPickerDialog({required this.selectedIcon});

  @override
  Widget build(BuildContext context) {
    final icons = {
      'restaurant': Icons.restaurant,
      'directions_car': Icons.directions_car,
      'shopping_cart': Icons.shopping_cart,
      'movie': Icons.movie,
      'receipt': Icons.receipt,
      'local_hospital': Icons.local_hospital,
      'school': Icons.school,
      'more_horiz': Icons.more_horiz,
      'payments': Icons.payments,
      'trending_up': Icons.trending_up,
      'attach_money': Icons.attach_money,
      'home': Icons.home,
      'phone': Icons.phone,
      'electric_bolt': Icons.electric_bolt,
      'water_drop': Icons.water_drop,
      'wifi': Icons.wifi,
      'sports_esports': Icons.sports_esports,
      'fitness_center': Icons.fitness_center,
      'pets': Icons.pets,
      'child_care': Icons.child_care,
    };

    return AlertDialog(
      title: const Text('Select Icon'),
      content: SizedBox(
        width: double.maxFinite,
        child: GridView.builder(
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: icons.length,
          itemBuilder: (context, index) {
            final entry = icons.entries.elementAt(index);
            final isSelected = entry.key == selectedIcon;
            
            return InkWell(
              onTap: () => Navigator.of(context).pop(entry.key),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isSelected ? Colors.blue : Colors.grey,
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(entry.value, size: 32),
              ),
            );
          },
        ),
      ),
    );
  }
}

