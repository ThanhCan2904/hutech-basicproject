class LabDepartmentConfig {
  static List<String> getDepartmentsByEmail(String email) {
    if (email == "doctor_xn_a@gmail.com") {
      return [
        "Tim mạch",
        "Mắt",
      ];
    }

    if (email == "doctor_xn_b@gmail.com") {
      return [
        "Nội tiết",
      ];
    }

    return [];
  }
}
