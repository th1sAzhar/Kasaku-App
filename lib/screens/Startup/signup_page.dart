import 'package:flutter/material.dart';
import 'welcome_page.dart';
import '../../api/api_service.dart'; // Pastikan API Service sudah terhubung ke server

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  _SignUpPageState createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();

  // Fungsi untuk submit data ke API
  void _submitForm() {
    final nama = _namaController.text;
    final email = _emailController.text;
    final password = _passwordController.text;
    final phone = _phoneController.text;

    // Panggil fungsi API untuk membuat user
    createUser(nama, email, password, phone).then((response) {
      // Debugging: Cetak respon dari API
      print('API Response: $response');

      // Tindakan setelah sukses
      if (response['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User created!')));
        // Setelah berhasil registrasi, arahkan ke halaman login atau home
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const WelcomePage()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to create user')));
      }
    }).catchError((e) {
      // Tindakan jika gagal
      print('Error: $e');  // Debugging error
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign Up', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF29ABE2), // Warna background sesuai dengan desain
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 30), // Spasi atas
              const Text(
                'Sign Up',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF29ABE2), // Warna teks sesuai dengan desain
                ),
              ),
              const SizedBox(height: 20),
              _buildTextField(_namaController, 'Nama', Icons.person),
              _buildTextField(_emailController, 'Email', Icons.email),
              _buildTextField(_passwordController, 'Password', Icons.lock, obscureText: true),
              _buildTextField(_phoneController, 'No. Handphone', Icons.phone),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF29ABE2), // Warna tombol sesuai desain
                  minimumSize: const Size(double.infinity, 50), // Tombol penuh
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text('Sign Up', style: TextStyle(fontSize: 18, color:  Colors.white), ),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const WelcomePage()),
                  );
                },
                child: const Text(
                  'Already have an account? Login',
                  style: TextStyle(
                    color: Color(0xFF29ABE2),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool obscureText = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: const Color.fromARGB(255, 102, 32, 221)),
          labelText: label,
          labelStyle: const TextStyle(color: Color.fromARGB(255, 102, 32, 221)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
            borderSide: const BorderSide(color: Color.fromARGB(255, 102, 32, 221)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
            borderSide: const BorderSide(color: Color.fromARGB(255, 102, 32, 221)),
          ),
        ),
        obscureText: obscureText,
      ),
    );
  }
}
