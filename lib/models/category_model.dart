import 'package:flutter/material.dart';

class CategoryModel {
  final String name;
  final Color color;
  final IconData icon;

  const CategoryModel({
    required this.name,
    required this.color,
    required this.icon,
  });

  // Predefined categories
  static const List<CategoryModel> defaultCategories = [
    CategoryModel(
      name: 'General',
      color: Colors.blue,
      icon: Icons.note,
    ),
    CategoryModel(
      name: 'Personal',
      color: Colors.purple,
      icon: Icons.person,
    ),
    CategoryModel(
      name: 'Work',
      color: Colors.orange,
      icon: Icons.work,
    ),
    CategoryModel(
      name: 'Ideas',
      color: Colors.yellow,
      icon: Icons.lightbulb,
    ),
    CategoryModel(
      name: 'Todo',
      color: Colors.green,
      icon: Icons.check_circle,
    ),
    CategoryModel(
      name: 'Important',
      color: Colors.red,
      icon: Icons.star,
    ),
  ];

  // Get category by name
  static CategoryModel? getByName(String name) {
    try {
      return defaultCategories.firstWhere(
        (category) => category.name == name,
      );
    } catch (e) {
      return null;
    }
  }

  // Get all category names
  static List<String> getAllNames() {
    return defaultCategories.map((c) => c.name).toList();
  }
}

