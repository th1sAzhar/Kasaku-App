import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'management_produk.dart';
import 'management_varian.dart';

void main() {
  runApp(const MaterialApp(home: ManagementPage()));
}

class ManagementPage extends StatelessWidget {
  const ManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Management', style: GoogleFonts.poppins()),
        backgroundColor: const Color(0xFF3EB3E4),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: GridView.count(
          crossAxisCount: 2, // 2 kolom
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: [
            _buildMenuButton(
              context,
              'Management Stock',
              Icons.inventory,
              () => _navigateWithAnimation(context, const ManagementStockPage()), // Perpindahan ke halaman ManagementStockPage
            ),
            _buildMenuButton(
              context,
              'Laporan Keuangan',
              Icons.attach_money,
              () => _navigateWithAnimation(context, const FinancialReportPage()),
            ),
            _buildMenuButton(
              context,
              'Laporan Produk',
              Icons.bar_chart,
              () => _navigateWithAnimation(context, const ProductReportPage()),
            ),
            _buildMenuButton(
              context,
              'Langganan',
              Icons.subscriptions,
              () => _showSubscriptionPopup(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Colors.blue),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  void _showSubscriptionPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Berlangganan', style: GoogleFonts.poppins()),
          content: const Text(
            'Dukung developer dengan berlangganan aplikasi ini seharga Rp 50.000 per bulan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.red)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Berlangganan berhasil!')),
                );
              },
              child: const Text('Langganan', style: TextStyle(color: Colors.lightGreen)),
            ),
          ],
        );
      },
    );
  }

  void _navigateWithAnimation(BuildContext context, Widget page) {
    Navigator.of(context).push(PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0); // Mulai dari kanan
        const end = Offset.zero; // Akhir di posisi normal
        const curve = Curves.easeInOut;

        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        var offsetAnimation = animation.drive(tween);

        return SlideTransition(
          position: offsetAnimation,
          child: child,
        );
      },
    ));
  }
}

//management produk page
class ManagementStockPage extends StatelessWidget {
  const ManagementStockPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Management Stock', style: GoogleFonts.poppins()),
        backgroundColor: const Color(0xFF3EB3E4),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListView(
          children: [
            _buildStockButton(
              context,
              'Produk',
              Icons.production_quantity_limits,
              () => _navigateToPage(context,  const ProductPage()), // Navigasi ke halaman Produk
            ),
            const SizedBox(height: 50), // Untuk memberi jarak antar tombol
            _buildStockButton(
              context,
              'Varian',
              Icons.category,
              () => _navigateToPage(context, const VariantPage()), // Navigasi ke halaman Varian
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStockButton(BuildContext context, String title, IconData icon, VoidCallback onTap) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      width: 227, // Ukuran 6cm -> 227px
      height: 50, // Ukuran 2cm -> 75px
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 186, 155, 241),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5), // Warna bayangan hitam dengan transparansi
            spreadRadius: 2, // Menentukan sebaran bayangan
            blurRadius: 8, // Menentukan tingkat blur
            offset: const Offset(2, 4), // Offset bayangan (horizontal dan vertical)
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 25, color: Colors.black),
            const SizedBox(width: 7), // Jarak antara ikon dan teks
            Text(
              title,
              style: const TextStyle(fontSize: 18, color: Colors.white),
            ),
          ],
        ),
      ),
    ),
  );
}


  void _navigateToPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page), // Navigasi ke halaman yang sesuai
    );
  }
}

class FinancialReportPage extends StatelessWidget {
  const FinancialReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Laporan Keuangan', style: GoogleFonts.poppins()),
        backgroundColor: const Color(0xFF3EB3E4),
      ),
      body: Column(
        children: [
          // Ringkasan Keuangan
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryBox('Pemasukan', 'Rp1.000.000', const Color.fromARGB(137, 2, 32, 1)),
                _buildSummaryBox('Pemasukan Lain', 'Rp500.000', const Color.fromARGB(137, 2, 32, 1)),
                _buildSummaryBox('Total Pemasukan', 'Rp1.500.000', const Color.fromARGB(137, 2, 32, 1)),
              ],
            ),
          ),
          // Dropdown untuk Periode
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Hari ini',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Hari ini', child: Text('Hari ini')),
                      DropdownMenuItem(value: 'Minggu ini', child: Text('Minggu ini')),
                      DropdownMenuItem(value: 'Bulan ini', child: Text('Bulan ini')),
                    ],
                    onChanged: (value) {},
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.filter_alt_outlined),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Tabel Data
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Table(
                border: TableBorder.all(color: Colors.blue),
                columnWidths: const {
                  0: FractionColumnWidth(0.25),
                  1: FractionColumnWidth(0.25),
                  2: FractionColumnWidth(0.25),
                  3: FractionColumnWidth(0.25),
                },
                children: [
                  // Header Tabel
                  TableRow(
                    children: [
                      _buildTableHeader('Tanggal'),
                      _buildTableHeader('Jumlah barang'),
                      _buildTableHeader('Nominal'),
                      _buildTableHeader('Keterangan'),
                    ],
                  ),
                  // Baris Kosong (placeholder)
                  TableRow(
                    children: [
                      _buildTableCell(''),
                      _buildTableCell(''),
                      _buildTableCell(''),
                      _buildTableCell(''),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Tombol Tambah Pemasukan
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Align(
              alignment: Alignment.bottomRight,
              child: FloatingActionButton.extended(
                onPressed: () {
                  // Tambahkan aksi ketika tombol ditekan
                },
                icon: const Icon(Icons.add),
                label: const Text('Tambah Pemasukan'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryBox(String title, String amount, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          colors: [Colors.blueAccent, Colors.lightBlueAccent],
        ),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 14, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            amount,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(String title) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      color: Colors.blue[100],
      child: Center(
        child: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildTableCell(String content) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      child: Center(
        child: Text(content),
      ),
    );
  }
}

class ProductReportPage extends StatelessWidget {
  const ProductReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Produk'),
        backgroundColor: const Color(0xFF3EB3E4),
      ),
      body: const Center(
        child: Text('Grafik produk laku dan tidak laku akan ditampilkan di sini.'),
      ),
    );
  }
}
