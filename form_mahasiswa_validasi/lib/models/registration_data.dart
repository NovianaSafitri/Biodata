// lib/models/registration_data.dart

class RegistrationData {
  String name = '';
  String email = '';
  String phone = '';
  String password = '';
  String? gender;
  String? jurusan;
  double semester = 1;
  
  // Kita buat list ini tetap bisa dimodifikasi
  List<String> hobbies = []; 
  
  bool agreement = false;

  // FUNGSI toMap YANG BENAR (SINKRON DENGAN DETAIL PAGE)
  Map<String, dynamic> toMap() {
    return {
      // Gunakan key bahasa Inggris huruf kecil (sesuai panggilan di DetailPage)
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
      'gender': gender,
      'jurusan': jurusan,
      'semester': semester,
      
      // PENTING: Jangan di-join! Biarkan tetap List agar bisa jadi Chip di DetailPage
      'hobbies': hobbies, 
      
      'agreement': agreement,
    };
  }
}