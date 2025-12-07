part of 'pages.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Skema warna
    final primaryBlue = Colors.blue.shade800;
    final lightBlueBg = Colors.blue.shade50;
    final backgroundColor = const Color(0xFFF8F9FA);

    return Scaffold(
      backgroundColor: backgroundColor,
      // AppBar transparan agar menyatu dengan header gradient
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("About App", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        // Hapus padding bawaan agar header bisa penuh ke atas
        padding: EdgeInsets.zero, 
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- HERO HEADER SECTION ---
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // Latar Belakang Gradient
                Container(
                  height: 240,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.blue.shade900, Colors.blue.shade600],
                    ),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(40),
                    ),
                  ),
                ),
                // Logo Mengambang
                Positioned(
                  bottom: -40, // Setengah keluar dari container biru
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.local_shipping_rounded,
                      size: 60,
                      color: primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
            
            // Memberi jarak untuk logo yang mengambang
            const SizedBox(height: 50),

            // Judul & Versi
            Column(
              children: [
                Text(
                  'RajaOngkir App',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: lightBlueBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.blue.shade100),
                  ),
                  child: Text(
                    'Version 1.0.0',
                    style: GoogleFonts.roboto(
                      fontSize: 12,
                      color: primaryBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // --- KONTEN UTAMA ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. SECTION: ABOUT (Card Sederhana)
                  _buildContentCard(
                    title: 'About This App',
                    icon: Icons.info_outline_rounded,
                    primaryColor: primaryBlue,
                    child: Text(
                      'Aplikasi untuk mengecek ongkos kirim domestik dan internasional menggunakan RajaOngkir API. Mendukung berbagai kurir seperti JNE, POS Indonesia, TIKI, Lion Parcel, dan SiCepat.',
                      style: GoogleFonts.roboto(
                        fontSize: 14, 
                        height: 1.6,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 2. SECTION: FEATURES (Card dengan List Item)
                  _buildContentCard(
                    title: 'Key Features',
                    icon: Icons.stars_rounded,
                    primaryColor: primaryBlue,
                    child: Column(
                      children: [
                        _buildFeatureItem(
                          Icons.map_rounded,
                          'Domestic Shipping',
                          'Cek ongkir pengiriman dalam negeri (Provinsi & Kota).',
                          lightBlueBg, primaryBlue
                        ),
                        const SizedBox(height: 12),
                        _buildFeatureItem(
                          Icons.public_rounded,
                          'International Shipping',
                          'Cek ongkir ke berbagai negara di dunia.',
                          lightBlueBg, primaryBlue
                        ),
                        const SizedBox(height: 12),
                        _buildFeatureItem(
                          Icons.receipt_long_rounded,
                          'Detailed Costs',
                          'Lihat estimasi waktu, jenis layanan, dan harga.',
                          lightBlueBg, primaryBlue
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 3. SECTION: POWERED BY (Card dengan Chips)
                  _buildContentCard(
                    title: 'Powered By',
                    icon: Icons.code_rounded,
                    primaryColor: primaryBlue,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildTechChip("Flutter", Colors.blue),
                        _buildTechChip("Dart", Colors.teal),
                        _buildTechChip("RajaOngkir API", Colors.orange),
                        _buildTechChip("Provider", Colors.purple),
                        _buildTechChip("Google Fonts", Colors.red),
                        _buildTechChip("HTTP", Colors.green),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),
                  
                  // FOOTER
                  Center(
                    child: Text(
                      '© 2025 RajaOngkir App',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPERS (Untuk membuat kode lebih rapi) ---

  // Helper: Kerangka Card Konten
  Widget _buildContentCard({
    required String title,
    required IconData icon,
    required Color primaryColor,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: primaryColor, size: 20),
              const SizedBox(width: 10),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  // Helper: Item Fitur Individual
  Widget _buildFeatureItem(IconData icon, String title, String desc, Color bgColor, Color iconColor) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
              Text(
                desc,
                style: GoogleFonts.roboto(
                  fontSize: 13,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Helper: Chip Teknologi (Pill shape)
  Widget _buildTechChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: GoogleFonts.roboto(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: color.withOpacity(0.9),
        ),
      ),
    );
  }
}