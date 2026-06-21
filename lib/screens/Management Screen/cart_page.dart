import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart'; // Import untuk NumberFormat
import 'payment_page.dart'; // Import PaymentPage untuk navigasi

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  _CartPageState createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  Map<String, List<Map<String, String>>> productsByCategory = {};
  List<Map<String, dynamic>> cart = []; // Menyimpan produk yang ditambahkan ke keranjang

  @override
  void initState() {
    super.initState();
    _loadProductsFromCart(); // Memuat produk yang ada di cart
  }

  // Fungsi untuk memuat produk dari SharedPreferences
  Future<void> _loadProductsFromCart() async {
    final prefs = await SharedPreferences.getInstance();
    final String? productData = prefs.getString('products');

    if (productData != null) {
      var data = json.decode(productData);

      setState(() {
        // Filter produk yang stoknya lebih dari 2
        productsByCategory = {};
        for (var item in data) {
          if (int.tryParse(item['stock'] ?? '0') != null && int.parse(item['stock']!) > 2) {
            String category = item['category'] ?? 'Other'; // Assign category, or use 'Other' if none
            if (productsByCategory[category] == null) {
              productsByCategory[category] = [];
            }
            productsByCategory[category]?.add(Map<String, String>.from(item));
          }
        }
      });
    }
  }

  // Fungsi untuk menambah produk ke keranjang
  void _addProductToCart(Map<String, String> product, int quantity) async {
    setState(() {
      cart.add({
        'name': product['name'],
        'price': product['price'],
        'quantity': quantity.toString(),
      });
    });

    // Perbarui stok produk di SharedPreferences
    await _updateProductStock(product, quantity);

    // Simpan keranjang yang telah diperbarui
    await _saveCart();
  }

  // Fungsi untuk menyimpan keranjang ke SharedPreferences
  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cart', json.encode(cart));
  }

  // Fungsi untuk memperbarui stok produk di SharedPreferences
  Future<void> _updateProductStock(Map<String, String> product, int quantity) async {
    final prefs = await SharedPreferences.getInstance();
    final String? productData = prefs.getString('products');

    if (productData != null) {
      var data = json.decode(productData);

      // Cari produk yang dipilih dan kurangi stoknya
      for (var item in data) {
        if (item['name'] == product['name']) {
          int currentStock = int.tryParse(item['stock'] ?? '0') ?? 0;
          int newStock = currentStock - quantity;
          item['stock'] = newStock.toString(); // Update stok produk

          // Break setelah update stok
          break;
        }
      }

      // Simpan kembali data produk yang telah diperbarui ke SharedPreferences
      await prefs.setString('products', json.encode(data));

      // Panggil setState() agar tampilan dapat diperbarui
      setState(() {
        // Memuat ulang produk setelah stok diupdate
        _loadProductsFromCart();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Keranjang Belanja', style: GoogleFonts.poppins()),
        backgroundColor: const Color(0xFF3EB3E4),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: productsByCategory.isEmpty
            ? const Center(child: Text('Keranjang Anda kosong'))
            : ListView.builder(
                itemCount: productsByCategory.keys.length,
                itemBuilder: (context, index) {
                  String category = productsByCategory.keys.elementAt(index);
                  var products = productsByCategory[category];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      // Category header
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          category,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      // List of products under this category
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: products?.length ?? 0,
                        itemBuilder: (context, index) {
                          var product = products![index];

                          // Format harga produk menjadi format Rupiah
                          var price = int.tryParse(product['price'] ?? '0');
                          var formattedPrice = price != null
                              ? NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(price)
                              : 'Rp 0';

                          return Card(
                            elevation: 5,
                            color: const Color(0xFFE0BBE4),
                            child: ListTile(
                              title: Text(
                                product['name']!,
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Text(
                                'Harga: $formattedPrice | Stok: ${product['stock']}',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                ),
                              ),
                              onTap: () => _showQuantityDialog(context, product),
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigasi ke halaman payment page
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => PaymentPage(cart: cart)),
          );
        },
        child: const Icon(Icons.shopping_cart),
        backgroundColor: const Color(0xFF3EB3E4),
      ),
    );
  }

  // Fungsi untuk menampilkan dialog input jumlah produk
  void _showQuantityDialog(BuildContext context, Map<String, String> product) {
    int quantity = 1;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Tambah ${product['name']} ke Keranjang'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text('Stok tersedia: ${product['stock']}'),
              TextField(
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'Jumlah'),
                onChanged: (value) {
                  quantity = int.tryParse(value) ?? 1;
                },
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Batal'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Tambah'),
              onPressed: () {
                // Menambahkan produk ke keranjang
                _addProductToCart(product, quantity);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
