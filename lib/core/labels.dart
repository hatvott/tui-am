import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/database.dart';
import '../l10n/app_localizations.dart';

/// Tên danh mục theo ngôn ngữ; danh mục người dùng tự tạo dùng tên đã lưu.
String categoryName(AppL10n l, Category c) {
  if (c.name != null && c.name!.isNotEmpty) return c.name!;
  if (c.code == null) return '';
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
    _ => c.code!,
  };
}

/// Biểu tượng chọn được cho danh mục (khoá lưu trong DB, không lưu mã icon).
const kCategoryIcons = <String, IconData>{
  'food': Icons.restaurant_outlined,
  'coffee': Icons.local_cafe_outlined,
  'market': Icons.shopping_cart_outlined,
  'transport': Icons.two_wheeler_outlined,
  'fuel': Icons.local_gas_station_outlined,
  'bills': Icons.bolt_outlined,
  'water': Icons.water_drop_outlined,
  'wifi': Icons.wifi,
  'phone': Icons.smartphone_outlined,
  'home': Icons.home_outlined,
  'kids': Icons.sentiment_satisfied_alt_outlined,
  'school': Icons.school_outlined,
  'health': Icons.medical_services_outlined,
  'shopping': Icons.shopping_bag_outlined,
  'clothes': Icons.checkroom_outlined,
  'beauty': Icons.spa_outlined,
  'fun': Icons.celebration_outlined,
  'travel': Icons.flight_outlined,
  'gift': Icons.card_giftcard_outlined,
  'parents': Icons.elderly_outlined,
  'pet': Icons.pets_outlined,
  'insurance': Icons.health_and_safety_outlined,
  'charity': Icons.volunteer_activism_outlined,
  'loan': Icons.swap_horiz,
  'salary': Icons.payments_outlined,
  'bonus': Icons.emoji_events_outlined,
  'business': Icons.storefront_outlined,
  'invest': Icons.trending_up,
  'savings': Icons.savings_outlined,
  'other': Icons.sell_outlined,
};

IconData categoryIcon(Category c) =>
    kCategoryIcons[c.icon] ?? kCategoryIcons[c.code] ?? Icons.sell_outlined;

/// "Tháng 12/2026" (vi) hoặc "December 2026" (en).
String monthTitle(AppL10n l, String locale, DateTime m) =>
    locale.startsWith('vi') ? l.monthTitle(m.month, m.year) : DateFormat.yMMMM(locale).format(m);

/// "Thứ Bảy 12/12" (vi) hoặc "Sat, Dec 12" (en); khác năm hiện tại thì thêm năm.
String dayTitle(String locale, DateTime d, {DateTime? now}) {
  final n = now ?? DateTime.now();
  if (locale.startsWith('vi')) {
    final wd = DateFormat('EEEE', 'vi').format(d);
    final cap = wd.split(' ').map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1)).join(' ');
    return d.year == n.year ? '$cap ${d.day}/${d.month}' : '$cap ${d.day}/${d.month}/${d.year}';
  }
  return d.year == n.year ? DateFormat.MMMEd(locale).format(d) : DateFormat.yMMMEd(locale).format(d);
}
