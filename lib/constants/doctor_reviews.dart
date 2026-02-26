class DoctorReview {
  final String bacSi;
  final String nhom;
  final int sao;
  final String binhLuan;

  DoctorReview({
    required this.bacSi,
    required this.nhom,
    required this.sao,
    required this.binhLuan,
  });
}

final List<DoctorReview> doctorReviews = [

  DoctorReview(
    bacSi: "Phan Quốc Anh",
    nhom: "Nhi đồng",
    sao: 5,
    binhLuan: "Bác sĩ Anh khám nhi rất giỏi, bé nhà mình rất hợp bác sĩ.",
  ),
  DoctorReview(
    bacSi: "Phan Quốc Anh",
    nhom: "Nhi đồng",
    sao: 5,
    binhLuan: "Kê đơn thuốc hiệu quả, bé bớt sốt nhanh.",
  ),
  DoctorReview(
    bacSi: "Phan Quốc Anh",
    nhom: "Nhi đồng",
    sao: 4,
    binhLuan: "Bác sĩ vui tính, làm các bé không sợ khi đi khám.",
  ),

  DoctorReview(
    bacSi: "Nguyễn Thị Mai",
    nhom: "Nhi đồng",
    sao: 5,
    binhLuan: "Bác sĩ Mai rất hiền, nói chuyện với trẻ rất nhẹ nhàng.",
  ),
];
