import 'package:flutter/material.dart';

import '../data/database.dart';
import '../l10n/app_localizations.dart';

/// Tên danh mục theo ngôn ngữ; danh mục người dùng tự tạo dùng tên đã lưu.
String categoryName(AppL10n l, Category c) {
  if (c.code == null) return c.name ?? '';
  return switch (c.code!) {
    'food' => l.catFood,
    'market' => l.catMarket,
    'transport' => l.catTransport,
    'bills' => l.catBills,
    'home' => l.catHome,
    'kids' => l.catKids,
    'health' => l.catHealth,
    'shopping' => l.catShopping,
    'fun' => l.catFun,
    'gift' => l.catGift,
    'other' => l.catOther,
    'salary' => l.catSalary,
    'bonus' => l.catBonus,
    'otherIn' => l.catOtherIn,
    _ => c.name ?? c.code!,
  };
}

IconData categoryIcon(Category c) => switch (c.code) {
      'food' => Icons.restaurant_outlined,
      'market' => Icons.shopping_basket_outlined,
      'transport' => Icons.two_wheeler_outlined,
      'bills' => Icons.bolt_outlined,
      'home' => Icons.home_outlined,
      'kids' => Icons.child_care_outlined,
      'health' => Icons.favorite_border,
      'shopping' => Icons.shopping_bag_outlined,
      'fun' => Icons.celebration_outlined,
      'gift' => Icons.card_giftcard_outlined,
      'salary' => Icons.payments_outlined,
      'bonus' => Icons.emoji_events_outlined,
      _ => Icons.sell_outlined,
    };
