/// Tìm kiếm không dấu cho tiếng Việt.
library;

const _from = 'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
const _to = 'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';

/// Chữ thường, bỏ dấu, gộp khoảng trắng: "Cà Phê Đá" -> "ca phe da".
String foldVi(String s) {
  final lower = s.toLowerCase();
  final b = StringBuffer();
  for (final ch in lower.split('')) {
    final i = _from.indexOf(ch);
    b.write(i < 0 ? ch : _to[i]);
  }
  return b.toString().trim().replaceAll(RegExp(r'\s+'), ' ');
}

/// Khớp khi mọi từ của [query] có trong ghi chú, tên danh mục hoặc số tiền (không dấu).
bool matchesQuery(String query, {required String note, required String categoryName, int? amount}) {
  final q = foldVi(query);
  if (q.isEmpty) return true;
  final hay = '${foldVi(note)} ${foldVi(categoryName)} ${amount ?? ''}';
  return q.split(' ').every(hay.contains);
}
