//1.xây dựng UserInput.dart
class UserInput {
  String? id; // lưu document id từ firestore 
  final String name;
  final String email;
  final int age;

  UserInput({
    this.id,
    required this.name,
    required this.email,
    required this.age,
  });

  // chuyển đổi đối tượng UserInput thành map để lưu vào firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'age': age,
      'createdAt': DateTime.now(),
    };
  }

  // khởi tạo từ Firestore document
  factory UserInput.fromMap(Map<String, dynamic> map, String documentId) {
    return UserInput(
      id: documentId,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      age: map['age'] ?? 0,
    );
  }
}
