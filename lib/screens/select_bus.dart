import 'package:flutter/material.dart';
import '../database.dart';
import 'track_bus.dart';
import '../utils/bus_storage.dart';

class SelectBusPage extends StatefulWidget {
  const SelectBusPage({super.key});

  @override
  State<SelectBusPage> createState() => _SelectBusPageState();
}

class _SelectBusPageState extends State<SelectBusPage> {
  final DatabaseHelper db = DatabaseHelper();
  List<Map<String, dynamic>> buses = [];
  int? selectedBus;
  bool isLoading = true;

  // Couleurs SOTRACO
  final Color greenSotraco = const Color(0xFF008037);
  final Color yellowSotraco = const Color(0xFFFFEB3B);

  @override
  void initState() {
    super.initState();
    checkSavedBus();
  }

  /// Vérifie si un bus est déjà sélectionné
  Future<void> checkSavedBus() async {
    final savedBus = await BusStorage.getSavedBus();
    if (savedBus != null && mounted) {
      // Aller directement à TrackBusPage
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => TrackBusPage(busId: savedBus, db: db),
        ),
      );
    } else {
      loadBuses();
    }
  }

  /// Charger les bus depuis la base
  Future<void> loadBuses() async {
    try {
      final data = await db.getBuses();
      setState(() {
        buses = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors du chargement des bus : $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: greenSotraco,
      appBar: AppBar(
        backgroundColor: greenSotraco,
        title: const Text(
          "Sélectionner un bus",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(color: Colors.white),
      )
          : buses.isEmpty
          ? const Center(
        child: Text(
          "Aucun bus disponible",
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      )
          : Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Dropdown
            Container(
              width: 260,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButton<int>(
                isExpanded: true,
                hint: const Text("Choisissez un bus"),
                value: selectedBus,
                underline: const SizedBox(),
                items: buses.map((bus) {
                  return DropdownMenuItem<int>(
                    value: bus['id'],
                    child: Text(bus['numero_bus'].toString()),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() => selectedBus = val);
                },
              ),
            ),

            const SizedBox(height: 25),

            // Bouton Valider
            ElevatedButton.icon(
              icon: const Icon(Icons.directions_bus, color: Colors.black),
              label: const Text(
                "Valider",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: yellowSotraco,
                minimumSize: const Size(220, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: selectedBus == null
                  ? null
                  : () async {
                await BusStorage.saveBus(selectedBus!);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TrackBusPage(busId: selectedBus!, db: db),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
