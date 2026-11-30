import 'package:flutter/material.dart';

/// Парсинг і форматування дат з природномовних фраз (українська / англійська).
class DateParser {
  static bool _isEn(Locale locale) => locale.languageCode == 'en';

  static DateTime? parse(String text, {Locale locale = const Locale('uk')}) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;

    final lower = trimmed.toLowerCase();
    final isEn = _isEn(locale);
    final now = DateTime.now();

    if (isEn) {
      if (lower.contains('today') || lower.contains('now')) {
        return DateTime(now.year, now.month, now.day);
      }
      if (lower.contains('yesterday')) {
        final d = now.subtract(const Duration(days: 1));
        return DateTime(d.year, d.month, d.day);
      }
      if (lower.contains('day before yesterday')) {
        final d = now.subtract(const Duration(days: 2));
        return DateTime(d.year, d.month, d.day);
      }
      final daysAgoEn = RegExp(r'(\d+)\s*days?\s*ago').firstMatch(lower);
      if (daysAgoEn != null) {
        final days = int.tryParse(daysAgoEn.group(1) ?? '');
        if (days != null && days >= 0) {
          final d = now.subtract(Duration(days: days));
          return DateTime(d.year, d.month, d.day);
        }
      }
    } else {
      if (lower.contains('сьогодні') || lower.contains('зараз')) {
        return DateTime(now.year, now.month, now.day);
      }
      if (lower.contains('вчора')) {
        final d = now.subtract(const Duration(days: 1));
        return DateTime(d.year, d.month, d.day);
      }
      if (lower.contains('позавчора')) {
        final d = now.subtract(const Duration(days: 2));
        return DateTime(d.year, d.month, d.day);
      }
      final daysAgoMatch = RegExp(r'(\d+)\s*дн').firstMatch(lower);
      if (daysAgoMatch != null) {
        final days = int.tryParse(daysAgoMatch.group(1) ?? '');
        if (days != null && days >= 0) {
          final d = now.subtract(Duration(days: days));
          return DateTime(d.year, d.month, d.day);
        }
      }
    }

    // DD.MM.YYYY / D.M.YY
    final fullMatch =
        RegExp(r'^(\d{1,2})[./](\d{1,2})[./](\d{2,4})$').firstMatch(trimmed);
    if (fullMatch != null) {
      final day = int.tryParse(fullMatch.group(1) ?? '');
      final month = int.tryParse(fullMatch.group(2) ?? '');
      var year = int.tryParse(fullMatch.group(3) ?? '');
      if (day != null &&
          month != null &&
          year != null &&
          month >= 1 &&
          month <= 12) {
        if (year < 100) year += 2000;
        try {
          return DateTime(year, month, day);
        } catch (_) {
          return null;
        }
      }
    }

    if (isEn) {
      const monthsEn = {
        'january': 1,
        'february': 2,
        'march': 3,
        'april': 4,
        'may': 5,
        'june': 6,
        'july': 7,
        'august': 8,
        'september': 9,
        'october': 10,
        'november': 11,
        'december': 12,
        'jan': 1,
        'feb': 2,
        'mar': 3,
        'apr': 4,
        'jun': 6,
        'jul': 7,
        'aug': 8,
        'sep': 9,
        'sept': 9,
        'oct': 10,
        'nov': 11,
        'dec': 12,
      };
      for (final entry in monthsEn.entries) {
        final match = RegExp(r'(\d+)\s*' + entry.key).firstMatch(lower);
        if (match != null) {
          final day = int.tryParse(match.group(1) ?? '');
          if (day != null && day >= 1 && day <= 31) {
            try {
              final today = DateTime(now.year, now.month, now.day);
              var candidate = DateTime(now.year, entry.value, day);
              if (candidate.isAfter(today)) {
                candidate = DateTime(now.year - 1, entry.value, day);
              }
              return candidate;
            } catch (_) {
              continue;
            }
          }
        }
      }
    } else {
      const monthsUk = {
        'січня': 1,
        'лютого': 2,
        'березня': 3,
        'квітня': 4,
        'травня': 5,
        'червня': 6,
        'липня': 7,
        'серпня': 8,
        'вересня': 9,
        'жовтня': 10,
        'листопада': 11,
        'грудня': 12,
      };
      for (final entry in monthsUk.entries) {
        final match = RegExp(r'(\d+)\s*' + entry.key).firstMatch(lower);
        if (match != null) {
          final day = int.tryParse(match.group(1) ?? '');
          if (day != null && day >= 1 && day <= 31) {
            try {
              final today = DateTime(now.year, now.month, now.day);
              var candidate = DateTime(now.year, entry.value, day);
              if (candidate.isAfter(today)) {
                candidate = DateTime(now.year - 1, entry.value, day);
              }
              return candidate;
            } catch (_) {
              continue;
            }
          }
        }
      }
    }

    // "16.05" or "16/05" (current year)
    final numMatch = RegExp(r'(\d{1,2})[./](\d{1,2})').firstMatch(trimmed);
    if (numMatch != null && fullMatch == null) {
      final day = int.tryParse(numMatch.group(1) ?? '');
      final month = int.tryParse(numMatch.group(2) ?? '');
      if (day != null &&
          month != null &&
          month >= 1 &&
          month <= 12 &&
          day >= 1 &&
          day <= 31) {
        try {
          return DateTime(now.year, month, day);
        } catch (_) {
          return null;
        }
      }
    }

    return null;
  }

  /// Форматування дати для відображення користувачу.
  static String format(DateTime date, {Locale locale = const Locale('uk')}) {
    final isEn = _isEn(locale);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    final diff = today.difference(d).inDays;
    if (diff == 0) return isEn ? 'today' : 'сьогодні';
    if (diff == 1) return isEn ? 'yesterday' : 'вчора';

    if (isEn) {
      const months = [
        '',
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December',
      ];
      if (date.year != now.year) {
        return '${months[date.month]} ${date.day}, ${date.year}';
      }
      return '${months[date.month]} ${date.day}';
    }

    const monthsUk = [
      '',
      'січня',
      'лютого',
      'березня',
      'квітня',
      'травня',
      'червня',
      'липня',
      'серпня',
      'вересня',
      'жовтня',
      'листопада',
      'грудня',
    ];
    if (date.year != now.year) {
      return '${date.day} ${monthsUk[date.month]} ${date.year} року';
    }
    return '${date.day} ${monthsUk[date.month]}';
  }
}
