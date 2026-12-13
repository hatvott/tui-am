/// Gợi ý danh mục có sẵn từ ghi chú/nội dung tin, bằng từ khoá Việt + Anh không dấu.
/// Chuyển từ docs/_nhap/nlp/category.py, ánh xạ sang mã danh mục của app. Không khớp -> null.
library;

import 'search.dart';

// (mã danh mục, từ khoá). Thứ tự = ưu tiên khi hai cụm dài bằng nhau.
const _rules = <(String, List<String>)>[
  ('market', ['di cho', 'rau', 'thit', 'ca tuoi', 'bach hoa xanh', 'winmart', 'coopmart', 'sieu thi', 'trai cay']),
  ('food', [
    'hu tieu', 'xoi', 'banh cuon', 'chao', 'sinh to', 'lau', 'kem', 'mi tom', 'oc', 'burger', 'an vat', 'nuoc mia', 'che',
    'ga ran', 'nuong', 'banh', 'bun cha', 'com tam', 'cha gio', 'snack', 'quan an', 'tiem banh', 'grabfood', 'shopeefood',
    'baemin', 'an pho', 'pho', 'bun', 'bun bo', 'com', 'banh mi', 'an sang', 'an trua', 'an toi', 'an uong', 'an khuya',
    'nhau', 'ca phe', 'cafe', 'coffee', 'tra sua', 'tra da', 'highlands', 'starbucks', 'phuc long', 'pizza', 'lunch',
    'dinner', 'breakfast', 'restaurant', 'nha hang', 'do an', 'kfc', 'lotteria', 'nuoc ngot', 'bia',
  ]),
  ('health', [
    'tiem', 'vac xin', 'vitamin', 'xet nghiem', 'kham rang', 'rang', 'bac si', 'benh', 'nha khoa', 'kham benh',
    'benh vien', 'thuoc', 'nha thuoc', 'long chau', 'pharmacity', 'gym', 'yoga', 'vien phi', 'bao hiem y te', 'doctor',
    'hospital', 'pharmacy', 'kham',
  ]),
  ('kids', [
    'hoc boi', 'hoc ve', 'hoc nhac', 'hoc tieng', 'sach giao khoa', 'hoc phi con', 'hoc phi', 'khoa hoc', 'tuition',
    'sach vo', 'vo cho con', 'mua vo', 'truong', 'lop hoc', 'gia su', 'hoc them', 'bim', 'sua bot', 'ta giay',
  ]),
  ('gift', [
    'tang qua', 'bieu', 'thoi noi', 'tan gia', 'dam gio', 'dam hoi', 'qua tet', 'mung cuoi', 'dam cuoi', 'dam ma',
    'phung dieu', 'li xi', 'mung tuoi', 'qua sinh nhat', 'sinh nhat', 'qua tang', 'ung ho', 'tu thien', 'gift', 'wedding',
    'hieu hi', 'hieu hy', 'mung',
  ]),
  ('salary', ['tien luong', 'luong', 'salary']),
  ('bonus', ['tien thuong', 'thuong', 'bonus']),
  ('otherIn', ['lai tiet kiem', 'lai ngan hang', 'lai tien gui', 'ban hang', 'thu nhap', 'income', 'freelance', 'hoan tien']),
  ('transport', [
    'thay nhot', 'metro', 'bus', 'bom xe', 've tau', 'grabcar', 'grabbike', 'grab bike', 'dang kiem', 'bao hiem xe',
    'xe may', 'tien xe', 'grab', 'be', 'xanh sm', 'gojek', 'taxi', 'xang', 'do xang', 'gui xe', 've xe', 'xe buyt',
    've may bay', 'may bay', 'cau duong', 'rua xe', 'sua xe', 'bao duong', 'fuel', 'parking', 'xe om',
  ]),
  ('bills', [
    'tien rac', 'cuoc', 'truyen hinh cap', 'cap quang', 'phi quan ly', 'tien mang', '4g', 'tien dien', 'hoa don dien',
    'dien luc', 'evn', 'tien nuoc', 'nuoc', 'wifi', 'internet', 'fpt', 'viettel', 'vnpt', 'nap tien dien thoai',
    'tien gas', 'gas', 'truyen hinh', 'electricity', 'bill', 'dien nuoc', 'dien',
  ]),
  ('home', [
    'tien tro', 'may giat', 'dieu hoa', 'tu lanh', 'thue nha', 'tien nha', 'bep', 'thue phong', 'tien phong', 'nha tro',
    'noi that', 'sua nha', 'rent', 'chung cu',
  ]),
  ('fun', [
    'bong da', 'ca nhac', 've xem', 'choi game', 'bida', 'pickleball', 'cau ca', 'xem phim', 'phim', 'cgv', 'netflix',
    'spotify', 'youtube premium', 'karaoke', 'du lich', 'steam', 'game', 'cinema', 'concert', 'tour', 'khach san', 'hotel',
  ]),
  ('shopping', [
    'tai nghe', 'tui xach', 'balo', 'my pham', 'laptop', 'ao khoac', 'giay dep', 'dong ho', 'shopee', 'lazada', 'tiki',
    'mua ao', 'mua giay', 'quan ao', 'quan jean', 'ao', 'giay', 'do choi', 'iphone', 'mua sam', 'mua do', 'circle k',
    'shopping',
  ]),
];

final _compiled = [
  for (final (code, kws) in _rules)
    (code, [for (final k in kws) (k, RegExp('(?<![a-z0-9])${RegExp.escape(k)}(?![a-z0-9])'))]),
];

/// Mã danh mục có sẵn (food, market, ...) hoặc null. Cụm dài hơn thắng; bằng nhau thì theo thứ tự.
String? suggestCategoryCode(String text) {
  final f = foldVi(text);
  if (f.isEmpty) return null;
  (int, int, String)? best;
  for (var rank = 0; rank < _compiled.length; rank++) {
    final (code, kws) = _compiled[rank];
    var len = 0;
    for (final (k, re) in kws) {
      if (k.length > len && re.hasMatch(f)) len = k.length;
    }
    if (len > 0 && (best == null || len > best.$1 || (len == best.$1 && rank < best.$2))) best = (len, rank, code);
  }
  if (best != null) return best.$3;
  if (RegExp(r'(?<![a-z0-9])mua(?![a-z0-9])').hasMatch(f)) return 'shopping';
  return null;
}
