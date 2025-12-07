part of 'pages.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // --- VARIABEL LOGIC (TIDAK DIUBAH) ---
  late HomeViewModel homeViewModel;
  final weightController = TextEditingController();
  final List<String> courierOptions = ["jne", "pos", "tiki", "lion", "sicepat"];
  String selectedCourier = "jne";

  int? selectedProvinceOriginId;
  int? selectedCityOriginId;
  int? selectedProvinceDestinationId;
  int? selectedCityDestinationId;

  // --- LIFECYCLE (TIDAK DIUBAH) ---
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeViewModel = Provider.of<HomeViewModel>(context, listen: false);
      if (homeViewModel.provinceList.status == Status.notStarted) {
        homeViewModel.getProvinceList();
      }
    });
  }

  @override
  void dispose() {
    weightController.dispose();
    super.dispose();
  }

  // --- HELPER: CUSTOM INPUT DECORATION (DESAIN BARU) ---
  InputDecoration _inputDecor(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
      prefixIcon: Icon(icon, color: Colors.blue[800], size: 20),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.blue.shade800, width: 2),
      ),
      filled: true,
      fillColor: Colors.grey.shade50,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Background abu-abu muda
      body: Stack(
        children: [
          // Background Header (Hiasan)
          Container(
            height: 180,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.blue.shade900, Colors.blue.shade700],
              ),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Text(
                    "Domestic Shipping", 
                    style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 20),

                  // --- FORM CARD ---
                  Card(
                    elevation: 8,
                    shadowColor: Colors.black.withOpacity(0.1),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // KURIR & BERAT
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: DropdownButtonFormField<String>(
                                  value: selectedCourier,
                                  decoration: _inputDecor("Courier", Icons.local_shipping_outlined),
                                  items: courierOptions.map((c) => DropdownMenuItem(value: c, child: Text(c.toUpperCase()))).toList(),
                                  onChanged: (v) => setState(() => selectedCourier = v ?? "jne"),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: TextField(
                                  controller: weightController,
                                  keyboardType: TextInputType.number,
                                  decoration: _inputDecor("Weight", Icons.scale_outlined).copyWith(suffixText: 'gr'),
                                ),
                              ),
                            ],
                          ),
                          
                          const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Divider()),

                          // ORIGIN (ASAL)
                          _buildSectionHeader("Origin (Asal)", Icons.flight_takeoff),
                          const SizedBox(height: 12),
                          Consumer<HomeViewModel>(
                            builder: (context, vm, _) {
                              return DropdownButtonFormField<int>(
                                value: selectedProvinceOriginId,
                                hint: const Text("Select Province"),
                                isExpanded: true,
                                decoration: _inputDecor("Province", Icons.map),
                                items: vm.provinceList.data?.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name!, overflow: TextOverflow.ellipsis))).toList() ?? [],
                                onChanged: (newId) {
                                  setState(() {
                                    selectedProvinceOriginId = newId;
                                    selectedCityOriginId = null;
                                  });
                                  if (newId != null) vm.getCityOriginList(newId);
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                          Consumer<HomeViewModel>(
                            builder: (context, vm, _) {
                              return DropdownButtonFormField<int>(
                                value: selectedCityOriginId,
                                hint: const Text("Select City"),
                                isExpanded: true,
                                decoration: _inputDecor("City", Icons.location_city),
                                items: vm.cityOriginList.data?.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name ?? '', overflow: TextOverflow.ellipsis))).toList() ?? [],
                                onChanged: (newId) => setState(() => selectedCityOriginId = newId),
                              );
                            },
                          ),

                          const SizedBox(height: 24),

                          // DESTINATION (TUJUAN)
                          _buildSectionHeader("Destination (Tujuan)", Icons.flight_land),
                          const SizedBox(height: 12),
                          Consumer<HomeViewModel>(
                            builder: (context, vm, _) {
                              return DropdownButtonFormField<int>(
                                value: selectedProvinceDestinationId,
                                hint: const Text("Select Province"),
                                isExpanded: true,
                                decoration: _inputDecor("Province", Icons.map),
                                items: vm.provinceList.data?.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name!, overflow: TextOverflow.ellipsis))).toList() ?? [],
                                onChanged: (newId) {
                                  setState(() {
                                    selectedProvinceDestinationId = newId;
                                    selectedCityDestinationId = null;
                                  });
                                  if (newId != null) vm.getCityDestinationList(newId);
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                          Consumer<HomeViewModel>(
                            builder: (context, vm, _) {
                              return DropdownButtonFormField<int>(
                                value: selectedCityDestinationId,
                                hint: const Text("Select City"),
                                isExpanded: true,
                                decoration: _inputDecor("City", Icons.location_city),
                                items: vm.cityDestinationList.data?.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name ?? '', overflow: TextOverflow.ellipsis))).toList() ?? [],
                                onChanged: (newId) {
                                  setState(() => selectedCityDestinationId = newId);
                                },
                              );
                            },
                          ),

                          const SizedBox(height: 32),

                          // TOMBOL HITUNG
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange[800],
                                foregroundColor: Colors.white,
                                elevation: 4,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () {
                                // LOGIC ASLI (TIDAK DIUBAH)
                                if (selectedCityOriginId != null &&
                                    selectedCityDestinationId != null &&
                                    weightController.text.isNotEmpty &&
                                    selectedCourier.isNotEmpty) {
                                  
                                  final weight = int.tryParse(weightController.text) ?? 0;
                                  
                                  if (weight <= 0) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Berat harus lebih dari 0'), backgroundColor: Colors.redAccent));
                                    return;
                                  }
                                  
                                  homeViewModel.checkShipmentCost(
                                    selectedCityOriginId!.toString(),
                                    "city",
                                    selectedCityDestinationId!.toString(),
                                    "city",
                                    weight,
                                    selectedCourier,
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lengkapi semua field!'), backgroundColor: Colors.redAccent));
                                }
                              },
                              child: Text(
                                "CHECK COST", 
                                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // HASIL ONGKIR (CARD)
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Result Cost", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                          const SizedBox(height: 16),
                          Consumer<HomeViewModel>(
                            builder: (context, vm, _) {
                              switch (vm.costList.status) {
                                case Status.loading:
                                  return const Center(child: CircularProgressIndicator());
                                case Status.error:
                                  return Center(child: Text(vm.costList.message ?? 'Error', style: const TextStyle(color: Colors.red)));
                                case Status.completed:
                                  if (vm.costList.data == null || vm.costList.data!.isEmpty) {
                                    return const Center(child: Text("Tidak ada data ongkir."));
                                  }
                                  return ListView.separated(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: vm.costList.data!.length,
                                    separatorBuilder: (_, __) => const Divider(),
                                    itemBuilder: (context, index) => CardCost(vm.costList.data!.elementAt(index)),
                                  );
                                default:
                                  return const Center(child: Text("Pilih kota dan klik Hitung Ongkir terlebih dulu."));
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // OVERLAY LOADING (TIDAK DIUBAH)
          Consumer<HomeViewModel>(
            builder: (context, vm, _) {
              if (vm.isLoading) {
                return Container(
                  color: Colors.black.withOpacity(0.5),
                  child: const Center(child: CircularProgressIndicator(color: Colors.white)),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  // Helper untuk Header Section
  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.blue.shade800),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.blue.shade900, fontSize: 16),
        ),
      ],
    );
  }
}