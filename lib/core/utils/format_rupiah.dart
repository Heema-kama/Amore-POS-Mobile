// 28000 -> "Rp 28.000"
String formatRupiah(int angka) {
  final negatif = angka < 0;
  final s = angka.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return '${negatif ? '-' : ''}Rp $buf';
}