import 'package:hive/hive.dart';

part 'transaction_model.g.dart'; // Hive generates this adapter

@HiveType(typeId: 1) // Make sure typeId is unique across your models
class TransactionModel extends HiveObject {
  @HiveField(0)
  int amountInPaise;

  @HiveField(1)
  String? merchant;

  @HiveField(2)
  String? categoryId;

  @HiveField(3)
  DateTime dateTime;

  @HiveField(4)
  String? type;

  @HiveField(5)
  bool? confirmCategory;

  TransactionModel({
    required this.amountInPaise,
    this.merchant,
    this.categoryId,
    required this.dateTime,
    this.type,
    this.confirmCategory,
  });
}
