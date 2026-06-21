import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart'; // Import intl untuk format angka

class PaymentPage extends StatefulWidget {
  final List<Map<String, dynamic>> cart;

  const PaymentPage({super.key, required this.cart});

  @override
  _PaymentPageState createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  late double totalAmount;

  @override
  void initState() {
    super.initState();
    // Menghitung total harga berdasarkan quantity dan price
    totalAmount = widget.cart.fold(0.0, (sum, item) {
      var quantity = int.tryParse(item['quantity'].toString()) ?? 0;
      var price = double.tryParse(item['price'].toString()) ?? 0.0;
      return sum + (quantity * price);
    });
  }

  Future<void> _updateStatistics() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Total Pendapatan Hari Ini
    double currentRevenue = prefs.getDouble('todayRevenue') ?? 0.0;
    await prefs.setDouble('todayRevenue', currentRevenue + totalAmount);

    // Jumlah Pelanggan
    int currentCustomers = prefs.getInt('customerCount') ?? 0;
    await prefs.setInt('customerCount', currentCustomers + 1);

    // Total Transaksi
    int currentTransactions = prefs.getInt('transactionCount') ?? 0;
    await prefs.setInt('transactionCount', currentTransactions + 1);
  }

  void _clearCart() {
    setState(() {
      widget.cart.clear();
    });
  }

  void _openPaymentDialog(BuildContext context) {
    final TextEditingController moneyController = TextEditingController();
    double change = 0.0;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Masukkan Jumlah Uang',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          content: TextField(
            controller: moneyController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(hintText: 'Jumlah Uang'),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () async {
                double enteredMoney = double.tryParse(moneyController.text) ?? 0;
                if (enteredMoney >= totalAmount) {
                  setState(() {
                    change = enteredMoney - totalAmount;
                  });
                  await _updateStatistics(); // Update statistik setelah pembayaran sukses
                  Navigator.pop(context);
                  _showPaymentSuccessDialog(context, change, true);
                } else {
                  Navigator.pop(context);
                  _showPaymentSuccessDialog(context, 0.0, false);
                }
              },
              child: Text('Oke', style: GoogleFonts.poppins()),
            ),
          ],
        );
      },
    );
  }

  void _showPaymentSuccessDialog(BuildContext context, double change, bool isSuccess) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isSuccess ? 'Pembayaran Sukses' : 'Pembayaran Gagal',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          content: isSuccess
              ? Text('Kembalian: Rp ${_formatCurrency(change)}',
                  style: GoogleFonts.poppins())
              : Text('Uang yang diberikan tidak cukup!',
                  style: GoogleFonts.poppins()),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                if (isSuccess) {
                  _clearCart(); // Hapus semua produk jika pembayaran sukses
                }
              },
              child: Text('Tutup', style: GoogleFonts.poppins()),
            ),
          ],
        );
      },
    );
  }

  // Fungsi untuk format currency menggunakan format lokal Indonesia
  String _formatCurrency(double amount) {
    final format = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');
    return format.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Pembayaran', style: GoogleFonts.poppins()),
        backgroundColor: const Color(0xFF3EB3E4),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: widget.cart.isEmpty
            ? const Center(child: Text('Keranjang Anda kosong'))
            : Column(
                children: [
                  Text(
                    'Total Produk: ${widget.cart.length}',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.builder(
                      itemCount: widget.cart.length,
                      itemBuilder: (context, index) {
                        var item = widget.cart[index];
                        return Card(
                          elevation: 5,
                          color: const Color(0xFFE0BBE4),
                          child: ListTile(
                            title: Text(
                              item['name'],
                              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text('Jumlah: ${item['quantity']}'),
                          ),
                        );
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8.0),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Total: ${_formatCurrency(totalAmount)}',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                _openPaymentDialog(context);
                              },
                              style: ElevatedButton.styleFrom(foregroundColor: Colors.white, backgroundColor: Colors.green),
                              child: Text('Bayar', style: GoogleFonts.poppins()),
                            ),
                            ElevatedButton(
                              onPressed: _clearCart,
                              style: ElevatedButton.styleFrom(foregroundColor: Colors.white, backgroundColor: Colors.red),
                              child: Text('Batal', style: GoogleFonts.poppins()),
                            ),
                            ElevatedButton(
                              onPressed: () async {
                                SharedPreferences prefs = await SharedPreferences.getInstance();
                                double todayRevenue = prefs.getDouble('todayRevenue') ?? 0.0;
                                int customerCount = prefs.getInt('customerCount') ?? 0;
                                int transactionCount = prefs.getInt('transactionCount') ?? 0;

                                // Tampilkan data dalam dialog
                                showDialog(
                                  context: context,
                                  builder: (context) {
                                    return AlertDialog(
                                      title: Text('Statistik', style: GoogleFonts.poppins()),
                                      content: Text(
                                        'Pendapatan Hari Ini: Rp ${_formatCurrency(todayRevenue)}\n'
                                        'Jumlah Pelanggan: $customerCount\n'
                                        'Total Transaksi: $transactionCount',
                                        style: GoogleFonts.poppins(),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context),
                                          child: Text('Tutup', style: GoogleFonts.poppins()),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                foregroundColor: Colors.white, backgroundColor: Colors.blue),
                              child: Text('Lihat Statistik', style: GoogleFonts.poppins()),
                            ),

                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
