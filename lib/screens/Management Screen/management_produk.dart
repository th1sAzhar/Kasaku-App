import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';  // Tambahkan import ini
import 'cart_page.dart'; // Import halaman CartPage

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  _ProductPageState createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  TextEditingController searchController = TextEditingController();
  List<Map<String, String>> products = [];

  @override
  void initState() {
    super.initState();
    _loadProducts(); // Memuat data produk yang disimpan di SharedPreferences
  }

  // Fungsi untuk memuat produk dari SharedPreferences
  Future<void> _loadProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final String? productData = prefs.getString('products');

    if (productData != null) {
      var data = json.decode(productData);
      setState(() {
        products = List<Map<String, String>>.from(
          data.map((item) => Map<String, String>.from(item))
        );
      });
    }
  }

  // Fungsi untuk menambah produk
  Future<void> _addProduct(String name, String price, String stock, String description, String category) async {
    final newProduct = {
      'name': name,
      'price': price,
      'stock': stock,
      'description': description,
      'category': category,  // Menambahkan kategori pada produk
    };

    setState(() {
      products.add(newProduct); // Menambah produk ke dalam daftar
    });

    final prefs = await SharedPreferences.getInstance();
    final updatedProducts = json.encode(products);
    await prefs.setString('products', updatedProducts); // Menyimpan produk baru ke SharedPreferences
  }

  // Fungsi untuk mengedit produk
  Future<void> _editProduct(int index) async {
    final TextEditingController priceController = TextEditingController(text: products[index]['price']);
    final TextEditingController stockController = TextEditingController(text: products[index]['stock']);
    final TextEditingController descriptionController = TextEditingController(text: products[index]['description']);
    final TextEditingController categoryController = TextEditingController(text: products[index]['category']);

    // Format harga otomatis menambahkan titik ribuan
    priceController.addListener(() {
      String text = priceController.text.replaceAll('.', ''); // Menghapus titik jika ada
      if (text.isNotEmpty) {
        final formattedPrice = NumberFormat('#,###', 'id_ID').format(int.parse(text));
        priceController.value = priceController.value.copyWith(
          text: formattedPrice,
          selection: TextSelection.collapsed(offset: formattedPrice.length),
        );
      }
    });

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Edit Produk'),
          content: Column(
            children: [
              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: 'Harga Produk (ex : 10.000)'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: stockController,
                decoration: const InputDecoration(labelText: 'Stok Produk'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Deskripsi Produk'),
              ),
              TextField(
                controller: categoryController,
                decoration: const InputDecoration(labelText: 'Kategori Produk'),  // Menambahkan field kategori untuk edit
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Tutup dialog
              },
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                setState(() {
                  products[index]['price'] = priceController.text.replaceAll('.', '');
                  products[index]['stock'] = stockController.text;
                  products[index]['description'] = descriptionController.text;
                  products[index]['category'] = categoryController.text; // Update kategori
                });

                // Menyimpan perubahan ke SharedPreferences
                final prefs = await SharedPreferences.getInstance();
                final updatedProducts = json.encode(products);
                await prefs.setString('products', updatedProducts);

                Navigator.of(context).pop(); // Tutup dialog setelah mengedit produk
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  // Fungsi untuk menghapus produk
  Future<void> _deleteProduct(int index) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Hapus Produk'),
          content: const Text('Apakah Anda yakin ingin menghapus produk ini?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Tutup konfirmasi
              },
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                setState(() {
                  products.removeAt(index); // Hapus produk dari daftar
                });

                // Simpan perubahan setelah menghapus produk
                final prefs = await SharedPreferences.getInstance();
                final updatedProducts = json.encode(products);
                await prefs.setString('products', updatedProducts);

                Navigator.of(context).pop(); // Tutup konfirmasi setelah menghapus
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Produk', style: GoogleFonts.poppins()), 
        backgroundColor: const Color(0xFF3EB3E4),
        centerTitle: true,
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: ProductSearchDelegate(products),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView( // Membungkus seluruh body dengan SingleChildScrollView
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: <Widget>[
              ElevatedButton(
                onPressed: () {
                  _showAddProductDialog(); // Tampilkan dialog untuk menambah produk
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  fixedSize: const Size(200, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Tambah Produk',
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 10), // Spasi antara tombol dan list produk
              // Menggunakan GridView.builder
              products.isEmpty
                  ? const Center(child: CircularProgressIndicator()) // Menampilkan loading saat data kosong
                  : GridView.builder(
                      shrinkWrap: true,  // Mengatur GridView untuk tidak mengambil ruang penuh
                      physics: const NeverScrollableScrollPhysics(), // Matikan scroll pada GridView
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, // Menentukan jumlah kolom pada Grid
                        crossAxisSpacing: 10, // Spasi antar kolom
                        mainAxisSpacing: 10, // Spasi antar baris
                      ),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        var product = products[index];
                        return Card(
                          elevation: 5,
                          color: const Color(0xFFE0BBE4), // Mengatur warna latar belakang
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  product['name']!,
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Text(
                                  'Harga: ${product['price']!.replaceAllMapped(RegExp(r'(\d{3})(?=\d)'), (match) => '${match[1]}.')}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Text(
                                  'Stok: ${product['stock']}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Text(
                                  'Kategori: ${product['category']}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () => _editProduct(index),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: () => _deleteProduct(index),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }

  
  // Dialog untuk menambah produk baru
  void _showAddProductDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController priceController = TextEditingController();
    final TextEditingController stockController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();
    final TextEditingController categoryController = TextEditingController();

    // Format harga otomatis menambahkan titik ribuan
    priceController.addListener(() {
      String text = priceController.text.replaceAll('.', ''); // Menghapus titik jika ada
      if (text.isNotEmpty) {
        final formattedPrice = NumberFormat('#,###', 'id_ID').format(int.parse(text));
        priceController.value = priceController.value.copyWith(
          text: formattedPrice,
          selection: TextSelection.collapsed(offset: formattedPrice.length),
        );
      }
    });

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Tambah Produk'),
          content: Column(
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nama Produk'),
              ),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: 'Harga Produk'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: stockController,
                decoration: const InputDecoration(labelText: 'Stok Produk'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Deskripsi Produk'),
              ),
              TextField(
                controller: categoryController,
                decoration: const InputDecoration(labelText: 'Kategori Produk'),  // Menambahkan kategori pada form
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Tutup dialog
              },
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                // Menambah produk ke dalam daftar
                await _addProduct(
                  nameController.text,
                  priceController.text.replaceAll('.', ''),
                  stockController.text,
                  descriptionController.text,
                  categoryController.text,
                );

                Navigator.of(context).pop(); // Tutup dialog setelah menambah produk
              },
              child: const Text('Tambah'),
            ),
          ],
        );
      },
    );
  }
}

class ProductSearchDelegate extends SearchDelegate<String> {
  final List<Map<String, String>> products;

  ProductSearchDelegate(this.products);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = ''; // Menghapus teks pencarian
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, ''); // Menutup pencarian
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = products.where((product) {
      return product['name']!.toLowerCase().contains(query.toLowerCase());
    }).toList();

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        var product = results[index];
        return ListTile(
          title: Text(product['name']!),
          subtitle: Text('Harga: ${product['price']}'),
          onTap: () {
            close(context, product['name']!); // Menutup pencarian dan memberikan hasil
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = products.where((product) {
      return product['name']!.toLowerCase().contains(query.toLowerCase());
    }).toList();

    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        var product = suggestions[index];
        return ListTile(
          title: Text(product['name']!),
          subtitle: Text('Harga: ${product['price']}'),
          onTap: () {
            query = product['name']!;
            showResults(context); // Menampilkan hasil pencarian ketika item diklik
          },
        );
      },
    );
  }
}
