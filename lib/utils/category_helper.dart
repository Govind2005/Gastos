import 'package:hive/hive.dart';
import '../models/category_model.dart';

class CategoryHelper {
  static Box<CategoryModel> getBox() => Hive.box<CategoryModel>('categories');

  static Future<void> addCategory(CategoryModel category) async {
    await getBox().put(category.id, category);
  }

  static List<CategoryModel> getAllCategories() {
    return getBox().values.toList();
  }
}
