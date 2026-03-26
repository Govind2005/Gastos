  import 'package:hive/hive.dart';
  import 'package:flutter/material.dart';

  part 'category_model.g.dart'; // Required for code generation

  @HiveType(typeId: 0) // Unique ID for this model
  class CategoryModel extends HiveObject {
    @HiveField(0)
    String id; // Unique ID

    @HiveField(1)
    String name;

    @HiveField(2)
    int colorValue; // Store color as int

    @HiveField(3)
    int iconCodePoint; // Store icon as int (IconData.codePoint)

    CategoryModel({
      required this.id,
      required this.name,
      required this.colorValue,
      required this.iconCodePoint,
    });

    // Convenience getters
    Color get color => Color(colorValue);
    IconData get icon => IconData(iconCodePoint, fontFamily: 'MaterialIcons');
  }
