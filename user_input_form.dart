//2.Widget Build User Input
//3.Thực hiện lưu UserInput vào Firebase/FireStore có tên Collection là User.

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'UserInput.dart';

class UserInputForm extends StatefulWidget {
  const UserInputForm({Key? key}) : super(key: key);

  @override
  State<UserInputForm> createState() => _UserInputFormState();
}

class _UserInputFormState extends State<UserInputForm> {
  // Tạo GlobalKey để validate Form
  final _formKey = GlobalKey<FormState>();

  // Các bộ điều khiển Text để lấy dữ liệu từ TextField
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _ageController = TextEditingController();

  bool _isLoading = false;

  // Hàm thực hiện lưu dữ liệu vào Firebase/Firestore 
  Future<void> _saveUserToFirestore() async {
    //  Kiểm tra dữ liệu nhập vào đã hợp lệ chưa
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      //  Thu thập dữ liệu từ Form và tạo đối tượng UserInput
      final user = UserInput(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        age: int.parse(_ageController.text.trim()),
      );

      //  Gọi Firestore và lưu vào Collection 'User'
      // .add() tự động tạo một Document ID ngẫu nhiên và duy nhất
      await FirebaseFirestore.instance.collection('User').add(user.toMap());

      //  Thông báo thành công và xóa dữ liệu cũ trên Form
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lưu dữ liệu User thành công! 🎉')),
      );
      _clearForm();
    } catch (e) {
      // Xử lý nếu có lỗi 
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã xảy ra lỗi: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _clearForm() {
    _nameController.clear();
    _emailController.clear();
    _ageController.clear();
  }

  @override
  void dispose() {
    // Hủy các controller khi không dùng tránh rò rỉ bộ nhớ
    _nameController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nhập thông tin User'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey, // Gán key cho Form
          child: ListView(
            children: [
              // --- Trường nhập Tên ---
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Họ và tên',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Vui lòng nhập họ và tên';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // --- Trường nhập Email ---
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Vui lòng nhập Email';
                  }
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                    return 'Email không hợp lệ';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // --- Trường nhập Tuổi ---
              TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Tuổi',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.cake),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Vui lòng nhập tuổi';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Tuổi phải là một số nguyên';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // --- Nút bấm Gửi dữ liệu ---
              ElevatedButton(
                onPressed: _isLoading ? null : _saveUserToFirestore,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 18),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Lưu vào Firebase'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
