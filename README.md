# 💰 KasAku App — Sistem Informasi Keuangan & Inventaris UMKM

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-brightgreen?style=for-the-badge" alt="Platform">
</p>

## 📌 Sekilas Tentang Proyek

**KasAku App** adalah solusi pembukuan digital berbasis *mobile* yang dirancang khusus untuk membantu pelaku Usaha Mikro, Kecil, dan Menengah (UMKM) keluar dari ketergantungan pencatatan manual. Aplikasi ini mengintegrasikan pelacakan **Arus Kas (Cash Flow)** dan **Manajemen Stok Barang (Inventory)** dalam satu ekosistem yang intuitif.

### 🔴 Masalah yang Diselesaikan
* **Human Error:** Meminimalisir salah hitung akibat pencatatan manual di buku fisik.
* **Asimetri Stok:** Mencegah selisih antara stok riil di toko dengan laporan pembukuan.
* **Efisiensi Waktu:** Mempercepat pemilik usaha dalam melihat laba/rugi bulanan tanpa perlu merekap ulang.

---

## ✨ Fitur Unggulan

* **📦 Manajemen Inventaris Riil:** Pencatatan otomatis setiap kali ada barang masuk (pembelian) atau keluar (penjualan).
* **💸 Pencatatan Arus Kas Ganda:** Pembukuan pengeluaran operasional dan pemasukan omzet secara terpisah dengan sistem kategori.
* **📊 Dashboard Analitik:** Visualisasi ringkas mengenai total saldo, total pengeluaran, dan grafik profitabilitas bulanan.
* **📑 Riwayat & Filter Data:** Fitur pencarian riwayat transaksi berdasarkan rentang tanggal tertentu untuk kebutuhan audit mandiri.

---

## 🏗️ Struktur Direktori Proyek

Aplikasi ini menggunakan struktur folder berbasis fitur (*screen-based structure*) untuk mempermudah navigasi antarmuka dan manajemen integrasi API.

```text
lib/
├── api/                   # Integrasi layanan jaringan dan HTTP Request (API Service)
├── screens/               # Kumpulan modul halaman/antarmuka aplikasi (UI)
│   ├── Management Screen/ # Modul pengelolaan produk, varian, keranjang, dan pembayaran
│   └── Startup/           # Modul autentikasi awal (Sign Up & Welcome screen)
├── home_page.dart         # Halaman utama aplikasi (Dashboard)
├── settings_page.dart     # Halaman pengaturan aplikasi
└── main.dart              # Titik masuk utama (Entry point) aplikasi Flutter