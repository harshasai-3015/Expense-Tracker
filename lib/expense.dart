import 'package:hive/hive.dart';

part 'expense.g.dart';

@HiveType(typeId: 0)
class Expense extends HiveObject {

  @HiveField(0)
  String title;

  @HiveField(1)
  double amount;

  @HiveField(2)
  String type;

  Expense({
    required this.title,
    required this.amount,
    required this.type,
  });
}