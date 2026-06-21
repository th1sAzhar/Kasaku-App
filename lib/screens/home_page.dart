import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Management Screen/management_page.dart';
import 'settings_page.dart';
import 'Management Screen/cart_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _businessName;
  String? _businessField;
  final String _profileImage = 'assets/profile1.png'; // Default profile image
  String? _userEmail; // Field untuk email pengguna

  final List<String> _businessFields = [
    'Retail',
    'Food and Beverage',
    'Fashion',
    'Technology',
    'Healthcare',
    'Education',
    'Transportation',
  ];

  String? _selectedBusinessField;

  final TextEditingController _businessNameController = TextEditingController();

  double todayRevenue = 0.0;
  int customerCount = 0;
  int transactionCount = 0;

  @override
  void initState() {
    super.initState();
    _checkUserDetails();
    _loadUserEmail(); // Panggil fungsi untuk memuat email pengguna
    _loadStatistics(); // Panggil fungsi untuk memuat statistik
    _selectedBusinessField = _businessFields.isNotEmpty ? _businessFields[0] : null;
  }

  // Fungsi untuk memuat email pengguna
  Future<void> _loadUserEmail() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? email = prefs.getString('userEmail');
    setState(() {
      _userEmail = email;
    });
  }

  // Fungsi untuk memuat statistik
  Future<void> _loadStatistics() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      todayRevenue = prefs.getDouble('todayRevenue') ?? 0.0;
      customerCount = prefs.getInt('customerCount') ?? 0;
      transactionCount = prefs.getInt('transactionCount') ?? 0;
    });
  }

  Future<void> _checkUserDetails() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedBusinessName = prefs.getString('businessName');
    String? savedBusinessField = prefs.getString('businessField');

    if (savedBusinessName == null || savedBusinessField == null) {
      _showSetupDialog();
    } else {
      setState(() {
        _businessName = savedBusinessName;
        _businessField = savedBusinessField;
        _selectedBusinessField = savedBusinessField;
      });
    }
  }

  Future<void> _saveBusinessDetails(String name, String field) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('businessName', name);
    await prefs.setString('businessField', field);

    setState(() {
      _businessName = name;
      _businessField = field;
      _selectedBusinessField = field;
    });
  }

  void _showSetupDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('Setup Usaha Anda'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _businessNameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Usaha',
                  hintText: 'Masukkan nama usaha',
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _selectedBusinessField,
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedBusinessField = newValue;
                  });
                },
                items: _businessFields.map((String field) {
                  return DropdownMenuItem<String>(
                    value: field,
                    child: Text(field),
                  );
                }).toList(),
                decoration: const InputDecoration(
                  labelText: 'Bidang Usaha',
                  hintText: 'Pilih bidang usaha',
                ),
                validator: (value) => value == null ? 'Bidang usaha tidak boleh kosong' : null,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                String name = _businessNameController.text.trim();
                String? field = _selectedBusinessField;

                if (name.isNotEmpty && field != null) {
                  _saveBusinessDetails(name, field);
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Semua kolom harus diisi!')),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  void _navigateTo(String page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) {
        switch (page) {
          case 'home':
            return const HomePage();
          case 'management':
            return const ManagementPage();
          case 'settings':
            return const SettingsPage();
          case 'cart':
            return const CartPage();
          default:
            return const HomePage();
        }
      }),
    );
  }

  String _formatCurrency(double amount) {
    return 'Rp ${amount.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _businessName == null || _businessField == null
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundImage: AssetImage(_profileImage),
                              radius: 50,
                            ),
                            const SizedBox(width: 20),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _businessName!,
                                  style: GoogleFonts.poppins(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  _businessField!,
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.monetization_on, color: Colors.green),
                            title: const Text('Total Pendapatan Hari Ini'),
                            subtitle: Text(_formatCurrency(todayRevenue)),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.people, color: Colors.blue),
                            title: const Text('Jumlah Pelanggan'),
                            subtitle: Text('$customerCount'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.shopping_cart, color: Colors.orange),
                            title: const Text('Total Transaksi'),
                            subtitle: Text('$transactionCount'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: MediaQuery.of(context).size.width,
                          height: 12.5 * MediaQuery.of(context).size.height / 100,
                          color: Colors.grey[300],
                          child: const Center(
                            child: Text(
                              'Iklan di sini',
                              style: TextStyle(fontSize: 20, color: Colors.black),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: MediaQuery.of(context).size.width,
                    height: MediaQuery.of(context).size.height * 0.1,
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage('assets/taskbardown.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () {
                              _navigateTo('management');
                            },
                            child: Text(
                              'Management',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        CircleAvatar(
                          backgroundColor: const Color(0xFF128DC4),
                          radius: 35,
                          child: IconButton(
                            icon: const Icon(Icons.shopping_basket_rounded, color: Colors.black),
                            onPressed: () {
                              _navigateTo('cart');
                            },
                          ),
                        ),
                        Expanded(
                          child: TextButton(
                            onPressed: () {
                              _navigateTo('settings');
                            },
                            child: Text(
                              'Pengaturan',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
