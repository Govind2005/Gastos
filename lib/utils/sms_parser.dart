import 'package:hive/hive.dart';

class SmsParseResult {
  final bool isValid;
  final String? error;

  final int? amountInPaise;
  final String? merchant;
  final DateTime? dateTime;
  final String? categoryId;

  SmsParseResult.invalid(this.error)
      : isValid = false,
        amountInPaise = null,
        merchant = null,
        dateTime = null,
        categoryId = null;

  SmsParseResult.valid({
    required this.amountInPaise,
    required this.merchant,
    required this.dateTime,
    required this.categoryId,
  })  : isValid = true,
        error = null;
}

class SmsParser {
  static SmsParseResult parse(String smsText) {
    final text = smsText.trim();

    // ---- amount ----
    final amountMatch =
        RegExp(r'debited by (\d+(\.\d+)?)', caseSensitive: false)
            .firstMatch(text);

    if (amountMatch == null) {
      return SmsParseResult.invalid('Invalid SMS: amount not found');
    }

    final amountInPaise =
        (double.parse(amountMatch.group(1)!) * 100).round();

    // ---- merchant ----
    final merchantMatch =
        RegExp(r'trf to (.+?) Refno', caseSensitive: false)
            .firstMatch(text);

    if (merchantMatch == null) {
      return SmsParseResult.invalid('Invalid SMS: merchant not found');
    }

    final merchant = merchantMatch.group(1)!.trim();

    // ---- date ----
    final dateMatch =
        RegExp(r'on date (\d{2})([A-Za-z]{3})(\d{2})')
            .firstMatch(text);

    if (dateMatch == null) {
      return SmsParseResult.invalid('Invalid SMS: date not found');
    }

    final day = int.parse(dateMatch.group(1)!);
    final monthStr = dateMatch.group(2)!;
    final year = 2000 + int.parse(dateMatch.group(3)!);

    const months = {
      'Jan': 1,
      'Feb': 2,
      'Mar': 3,
      'Apr': 4,
      'May': 5,
      'Jun': 6,
      'Jul': 7,
      'Aug': 8,
      'Sep': 9,
      'Oct': 10,
      'Nov': 11,
      'Dec': 12,
    };

    final month = months[monthStr];
    if (month == null) {
      return SmsParseResult.invalid('Invalid SMS: month not recognized');
    }

    final now = DateTime.now();
    final dateTime = DateTime(
      year,
      month,
      day,
      now.hour,
      now.minute,
      now.second,
    );


    // ---- category lookup ----
    final merchantBox = Hive.box<String>('merchantCategory');
    final normalizedMerchant = merchant.toLowerCase().trim();

    final categoryId =
        merchantBox.get(normalizedMerchant) ?? 'other';

    // ---- success ----
    return SmsParseResult.valid(
      amountInPaise: amountInPaise,
      merchant: merchant,
      dateTime: dateTime,
      categoryId: categoryId,
    );
  }
}
