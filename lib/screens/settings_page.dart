import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'Startup/welcome_page.dart';  // Pastikan sudah mengimpor halaman WelcomePage

// Halaman SettingsPage
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {

  // Show Rating and Feedback Popup
  _showRatingDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        TextEditingController feedbackController = TextEditingController();
        int rating = 1;

        return AlertDialog(
          title: const Text("Berikan Rating & Feedback"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Rating (1-5):"),
              Slider(
                value: rating.toDouble(),
                min: 1,
                max: 5,
                divisions: 4,
                label: rating.toString(),
                onChanged: (value) {
                  setState(() {
                    rating = value.toInt();
                  });
                },
              ),
              TextField(
                controller: feedbackController,
                maxLength: 250,
                decoration: const InputDecoration(
                  labelText: "Feedback",
                  hintText: "Berikan feedback singkat",
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _submitRating(rating, feedbackController.text);
              },
              child: const Text("Kirim"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text("Batal"),
            ),
          ],
        );
      },
    );
  }

  // Submit rating and feedback
  _submitRating(int rating, String feedback) {
    // Kirim rating dan feedback ke server atau proses lebih lanjut
    print("Rating: $rating, Feedback: $feedback");
    // Logic untuk menyimpan rating dan feedback
    _showSuccessMessage("Rating dan feedback berhasil dikirim!");
  }

  // Show success message
  _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: Colors.green,
    ));
  }

  // Navigate to the Business Profile page
  _navigateToBusinessProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const BusinessProfilePage()),
    );
  }

  // Function to log out the user with confirmation dialog
  _logout() async {
    // Show confirmation dialog before logging out
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Konfirmasi"),
          content: const Text("Apakah Anda yakin ingin keluar?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text("Batal", style: TextStyle(color: Colors.black)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Close the dialog
                SharedPreferences prefs = await SharedPreferences.getInstance();
                // Remove user data from SharedPreferences
                await prefs.remove('userEmail');
                // Navigate to the WelcomePage for login
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const WelcomePage()),
                );
              },
              child: const Text("Keluar", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan Akun')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              child: ElevatedButton(
                onPressed: _navigateToBusinessProfile,
                child: const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Pengaturan Profile Usaha', style: TextStyle(color: Colors.black)),
                )
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              child: ElevatedButton(
                onPressed: _showRatingDialog,
                child: const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Berikan Rating & Feedback', style: TextStyle(color: Colors.lightGreen)),
                )
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              child: ElevatedButton(
                onPressed: _logout,
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(Colors.red), // Latar belakang merah
                ),
                child: const Text(
                  'Log Out',
                  style: TextStyle(color: Colors.white), // Warna teks putih
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Halaman untuk mengatur profile usaha (email, phone, password)
class BusinessProfilePage extends StatefulWidget {
  const BusinessProfilePage({super.key});

  @override
  _BusinessProfilePageState createState() => _BusinessProfilePageState();
}

class _BusinessProfilePageState extends State<BusinessProfilePage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchUserInfo();
  }

  // Fetch user information from the backend
  _fetchUserInfo() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var email = prefs.getString('userEmail'); // Ambil email dari SharedPreferences

    if (email == null) {
      // Jika email tidak ditemukan di SharedPreferences, tampilkan pesan kesalahan
      _showErrorMessage('User not logged in');
      return;
    }

    try {
      var response = await http.get(Uri.parse('http://92.112.192.30/app/get_user_info.php?email=$email'));

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          setState(() {
            _emailController.text = data['user']['email'];
            _phoneController.text = data['user']['phone'];
          });
        } else {
          _showErrorMessage('User not found');
        }
      } else {
        _showErrorMessage('Failed to load user data (Status Code: ${response.statusCode})');
      }
    } catch (e) {
      _showErrorMessage('Error: $e');
    }
  }

  // Function to update user info
  _updateUserInfo() async {
    String email = _emailController.text;
    String phone = _phoneController.text;
    String password = _passwordController.text;

    var url = Uri.parse('http://92.112.192.30/app/update_user_info.php');
    var response = await http.post(url, body: jsonEncode({
      'email': email,
      'phone': phone,
      'password': password.isNotEmpty ? password : null
    }), headers: {
      'Content-Type': 'application/json'
    });

    var data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['status'] == 'success') {
      _showSuccessMessage('Profile updated successfully');
    } else {
      _showErrorMessage('Failed to update profile');
    }
  }

  // Show success message
  _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  // Show error message
  _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile Usaha')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'), 
            ),
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(labelText: 'Phone'),
            ),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            ElevatedButton(
              onPressed: _updateUserInfo, // Call the function to update user info
              child: const Text("Simpan Profil"),
            ),
          ],
        ),
      ),
    );
  }
}