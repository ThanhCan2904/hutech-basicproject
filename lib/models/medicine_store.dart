class MedicineStore {
  final String id;
  final String tenThuoc;
  final String dang;
  final String hamLuong;
  final String lieuDung;
  final String moTa;
  final int giaCa;
  final int soLuongTonKho;
  final int soNgaySuDung;
  final List<String> thoiGianSuDung;

  MedicineStore({
    required this.id,
    required this.tenThuoc,
    required this.dang,
    required this.hamLuong,
    required this.lieuDung,
    required this.moTa,
    required this.giaCa,
    required this.soLuongTonKho,
    required this.soNgaySuDung,
    required this.thoiGianSuDung,
  });

  factory MedicineStore.fromMap(String id, Map<String, dynamic> json) {
    return MedicineStore(
      id: id,
      tenThuoc: json['TenThuoc'] ?? '',
      dang: json['Dang'] ?? '',
      hamLuong: json['HamLuong'] ?? '',
      lieuDung: json['LieuDung'] ?? '',
      moTa: json['MoTa'] ?? '',
      giaCa: (json['GiaCa'] ?? 0).toInt(),
      soLuongTonKho: json['SoLuongTonKho'] ?? 0,
      soNgaySuDung: json['SoNgaySuDung'] ?? 1,
      thoiGianSuDung:
      List<String>.from(json['ThoiGianSuDung'] ?? []),
    );
  }
}
