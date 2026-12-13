String _dua(int n) => n.toString().padLeft(2, '0');

// Format untuk disimpan di database: 2026-10-26 12:45:00
String tanggalSql(DateTime d) =>
    '${d.year}-${_dua(d.month)}-${_dua(d.day)} ${_dua(d.hour)}:${_dua(d.minute)}:${_dua(d.second)}';

// 2026-10-26
String tanggalHariSql(DateTime d) =>
    '${d.year}-${_dua(d.month)}-${_dua(d.day)}';

const _bulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
];

// Untuk tampilan: 26 Okt 2026, 12:45 WIB
String tanggalIndo(DateTime d) =>
    '${d.day} ${_bulan[d.month - 1]} ${d.year}, ${_dua(d.hour)}:${_dua(d.minute)} WIB';
    // 1 Okt 2026
String tanggalPendek(DateTime d) =>
    '${d.day} ${_bulan[d.month - 1]} ${d.year}';
const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const _bulanPanjang = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
];

// Selasa, 24 Oktober 2026
String tanggalLengkap(DateTime d) =>
    '${_hari[d.weekday - 1]}, ${d.day} ${_bulanPanjang[d.month - 1]} ${d.year}';

// Sen, Sel, Rab, ...
String hariSingkat(DateTime d) => _hari[d.weekday - 1].substring(0, 3);