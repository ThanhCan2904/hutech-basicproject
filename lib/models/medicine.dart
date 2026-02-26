class Medicine {
  final String id;
  final String tenThuoc;
  final String dang;
  final int giaCa;
  final String hamLuong;
  final String moTa;
  final List<String> thoiGianSuDung;

  Medicine({
    required this.id,
    required this.tenThuoc,
    required this.dang,
    required this.giaCa,
    required this.hamLuong,
    required this.moTa,
    required this.thoiGianSuDung,
  });

  factory Medicine.fromMap(Map<String, dynamic> map, String id) {
    return Medicine(
      id: id,
      tenThuoc: map['TenThuoc'] ?? '',
      dang: map['Dang'] ?? '',
      giaCa: map['GiaCa'] ?? 0,
      hamLuong: map['HamLuong'] ?? '',
      moTa: map['MoTa'] ?? '',
      thoiGianSuDung:
      List<String>.from(map['ThoiGianSuDung'] ?? []),
    );
  }
}
