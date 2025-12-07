part of 'pages.dart';

class InternationalPage extends StatefulWidget {
  const InternationalPage({super.key});

  @override
  State<InternationalPage> createState() => _InternationalPageState();
}

class _InternationalPageState extends State<InternationalPage> {
  // --- LOGIC VARIABLES (TIDAK DIUBAH) ---
  late HomeViewModel homeViewModel;
  final weightController = TextEditingController();
  final List<String> courierOptions = ["jne", "pos", "tiki"];
  String selectedCourier = "jne";

  String originType = "domestic";
  String destinationType = "international";

  int? selectedProvinceOriginId;
  int? selectedCityOriginId;
  int? selectedProvinceDestId;
  int? selectedCityDestId;

  int? selectedCountryOriginId;
  int? selectedCountryDestId;

  String originFilterText = "";
  String destFilterText = "";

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

  // --- HELPER: CUSTOM INPUT DECORATION ---
  InputDecoration _inputDecor(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
      prefixIcon: Icon(icon, color: Colors.blue.shade700, size: 20),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
      ),
      filled: true,
      fillColor: Colors.grey.shade50,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Stack(
        children: [
          // Background Header
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: Colors.blue.shade800,
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Judul Halaman
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20, left: 4),
                    child: Text(
                      "International Shipping",
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  // MAIN FORM CARD
                  Card(
                    elevation: 4,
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
                            crossAxisAlignment: CrossAxisAlignment.start,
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

                          // FROM SECTION
                          _buildSectionHeader("From (Origin)", Icons.flight_takeoff),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            value: originType,
                            decoration: _inputDecor("Origin Type", Icons.category),
                            items: const [
                              DropdownMenuItem(value: "domestic", child: Text("Domestic (Indonesia)")),
                              DropdownMenuItem(value: "international", child: Text("International")),
                            ],
                            onChanged: (value) {
                              setState(() {
                                originType = value ?? "domestic";
                                selectedProvinceOriginId = null;
                                selectedCityOriginId = null;
                                selectedCountryOriginId = null;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          // Dynamic Content Origin
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: originType == "domestic" 
                                ? _buildDomesticOriginFields() 
                                : _buildInternationalOriginFields(),
                          ),

                          const SizedBox(height: 24),

                          // TO SECTION
                          _buildSectionHeader("To (Destination)", Icons.flight_land),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            value: destinationType,
                            decoration: _inputDecor("Destination Type", Icons.category),
                            items: const [
                              DropdownMenuItem(value: "domestic", child: Text("Domestic (Indonesia)")),
                              DropdownMenuItem(value: "international", child: Text("International")),
                            ],
                            onChanged: (value) {
                              setState(() {
                                destinationType = value ?? "international";
                                selectedProvinceDestId = null;
                                selectedCityDestId = null;
                                selectedCountryDestId = null;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          // Dynamic Content Destination
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: destinationType == "domestic" 
                                ? _buildDomesticDestFields() 
                                : _buildInternationalDestFields(),
                          ),

                          const SizedBox(height: 32),

                          // BUTTON
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              onPressed: _calculateShipping,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange.shade800,
                                foregroundColor: Colors.white,
                                elevation: 4,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: Text(
                                "Check International Cost",
                                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // RESULT CARD
                  Consumer<HomeViewModel>(
                    builder: (context, vm, _) {
                      // Jika belum ada data atau loading, return kosong biar bersih
                      if (vm.internationalCostList.status == Status.notStarted) return const SizedBox.shrink();

                      return Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        color: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Calculation Result",
                                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                              const SizedBox(height: 16),
                              _buildResultContent(vm),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),

          // LOADING OVERLAY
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

  // --- WIDGET LOGIC RESULT ---
  Widget _buildResultContent(HomeViewModel vm) {
    if (vm.internationalCostList.status == Status.loading) {
      return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()));
    }
    
    if (vm.internationalCostList.status == Status.error) {
      return Center(
        child: Text(
          vm.internationalCostList.message ?? 'Unknown Error',
          style: const TextStyle(color: Colors.red),
          textAlign: TextAlign.center,
        ),
      );
    }

    if (vm.internationalCostList.data == null || vm.internationalCostList.data!.isEmpty) {
      return Center(
        child: Column(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange.shade300, size: 40),
            const SizedBox(height: 8),
            const Text("Data tidak ditemukan atau rute tidak tersedia."),
          ],
        ),
      );
    }

    // List Result
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: vm.internationalCostList.data!.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (context, index) {
        final cost = vm.internationalCostList.data![index];
        return CardCost(cost); // Menggunakan widget CardCost yang sudah ada
      },
    );
  }

  // --- WIDGET BUILDERS (LOGIC ASLI DIPERTAHANKAN) ---

  Widget _buildDomesticOriginFields() {
    return Consumer<HomeViewModel>(
      builder: (context, vm, _) {
        return Column(
          children: [
            _buildProvinceDropdown(vm.provinceList, selectedProvinceOriginId, (newId) {
              setState(() {
                selectedProvinceOriginId = newId;
                selectedCityOriginId = null;
              });
              if (newId != null) vm.getCityOriginList(newId);
            }),
            const SizedBox(height: 12),
            _buildCityDropdown(vm.cityOriginList, selectedCityOriginId, (newId) => setState(() => selectedCityOriginId = newId)),
          ],
        );
      },
    );
  }

  Widget _buildDomesticDestFields() {
    return Consumer<HomeViewModel>(
      builder: (context, vm, _) {
        return Column(
          children: [
            _buildProvinceDropdown(vm.provinceList, selectedProvinceDestId, (newId) {
              setState(() {
                selectedProvinceDestId = newId;
                selectedCityDestId = null;
              });
              if (newId != null) vm.getCityDestinationList(newId);
            }),
            const SizedBox(height: 12),
            _buildCityDropdown(vm.cityDestinationList, selectedCityDestId, (newId) => setState(() => selectedCityDestId = newId)),
          ],
        );
      },
    );
  }

  Widget _buildInternationalOriginFields() {
    return Consumer<HomeViewModel>(
      builder: (context, vm, _) {
        return _buildFilterableCountryDropdown(
          vm.originInternationalList,
          selectedCountryOriginId,
          originFilterText,
          'Search Origin Country...',
          (newId) => setState(() => selectedCountryOriginId = newId),
          (filterText) {
            setState(() => originFilterText = filterText);
            if (filterText.isNotEmpty) {
              homeViewModel.getOriginInternationalList(search: filterText);
            }
          },
        );
      },
    );
  }

  Widget _buildInternationalDestFields() {
    return Consumer<HomeViewModel>(
      builder: (context, vm, _) {
        return _buildFilterableCountryDropdown(
          vm.internationalDestList,
          selectedCountryDestId,
          destFilterText,
          'Search Destination Country...',
          (newId) => setState(() => selectedCountryDestId = newId),
          (filterText) {
            setState(() => destFilterText = filterText);
            if (filterText.isNotEmpty) {
              homeViewModel.getInternationalDestList(search: filterText);
            }
          },
        );
      },
    );
  }

  Widget _buildProvinceDropdown(ApiResponse<List<Province>> provinceList, int? selectedId, Function(int?) onChanged) {
    // Style logic remains similar but wrapped in cleaner UI
    if (provinceList.status == Status.loading) return const LinearProgressIndicator();
    
    final provinces = provinceList.data ?? [];
    return DropdownButtonFormField<int>(
      value: selectedId,
      hint: const Text("Select Province"),
      isExpanded: true,
      decoration: _inputDecor("Province", Icons.map),
      items: provinces.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name ?? '', overflow: TextOverflow.ellipsis))).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildCityDropdown(ApiResponse<List<City>> cityList, int? selectedId, Function(int?) onChanged) {
    if (cityList.status == Status.loading) return const LinearProgressIndicator();
    if (cityList.status == Status.notStarted) return const SizedBox.shrink(); // Hide if not started

    final cities = cityList.data ?? [];
    // Validate value exists
    final validIds = cities.map((c) => c.id).toSet();
    final validValue = validIds.contains(selectedId) ? selectedId : null;

    return DropdownButtonFormField<int>(
      value: validValue,
      hint: const Text("Select City"),
      isExpanded: true,
      decoration: _inputDecor("City", Icons.location_city),
      items: cities.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name ?? '', overflow: TextOverflow.ellipsis))).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildFilterableCountryDropdown(
    ApiResponse<List<City>> countryList,
    int? selectedId,
    String filterText,
    String hint,
    Function(int?) onChanged,
    Function(String) onFilterChanged,
  ) {
    final allCountries = countryList.data ?? [];
    final selectedCountry = selectedId != null
        ? allCountries.firstWhere((c) => c.id == selectedId, orElse: () => const City())
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          decoration: _inputDecor(selectedCountry?.name ?? hint, Icons.public).copyWith(
            suffixIcon: filterText.isNotEmpty
                ? IconButton(icon: const Icon(Icons.clear), onPressed: () => onFilterChanged(''))
                : const Icon(Icons.search),
          ),
          onChanged: onFilterChanged,
        ),
        
        if (filterText.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            constraints: const BoxConstraints(maxHeight: 200),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: countryList.status == Status.loading
              ? const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: allCountries.length,
                  itemBuilder: (context, index) {
                    final country = allCountries[index];
                    // Filter Logic (Client Side Filter for smoothness if list is loaded)
                    if (!country.name!.toLowerCase().contains(filterText.toLowerCase())) return const SizedBox.shrink();

                    return ListTile(
                      title: Text(country.name ?? ''),
                      onTap: () {
                        onChanged(country.id);
                        onFilterChanged(''); // Close list
                      },
                    );
                  },
                ),
          ),
        ]
      ],
    );
  }

  void _calculateShipping() {
    // LOGIC ASLI (TIDAK DIUBAH, HANYA ALERT DI DESIGN)
    if (originType == "domestic" && destinationType == "domestic") {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Domestic to Domestic shipping is only available on the Domestic page!'), backgroundColor: Colors.redAccent));
      return;
    }

    final weight = int.tryParse(weightController.text) ?? 0;
    if (weight <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Weight must be greater than 0'), backgroundColor: Colors.redAccent));
      return;
    }

    bool validOrigin = originType == "domestic" ? (selectedCityOriginId != null) : (selectedCountryOriginId != null);
    bool validDest = destinationType == "domestic" ? (selectedCityDestId != null) : (selectedCountryDestId != null);

    if (!validOrigin || !validDest) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select all required fields!'), backgroundColor: Colors.redAccent));
      return;
    }

    if (destinationType == "international") {
      final originId = originType == "domestic" ? selectedCityOriginId! : selectedCountryOriginId!;
      homeViewModel.checkInternationalCost(originId, selectedCountryDestId!, weight, selectedCourier);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('International to Domestic not yet supported by API'), backgroundColor: Colors.orange));
    }
  }
}