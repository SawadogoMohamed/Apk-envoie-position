import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../database.dart';
import '../utils/bus_storage.dart';
import 'select_bus.dart';

class TrackBusPage extends StatefulWidget {
  final int busId;
  final DatabaseHelper db;

  const TrackBusPage({Key? key, required this.busId, required this.db}) : super(key: key);

  @override
  State<TrackBusPage> createState() => _TrackBusPageState();
}

class _TrackBusPageState extends State<TrackBusPage> {
  bool isActive = false;
  Timer? timer;
  Position? lastPosition;

  final Color greenSotraco = const Color(0xFF008037);
  final Color yellowSotraco = const Color(0xFFFFEB3B);

  @override
  void initState() {
    super.initState();
    startTracking(); // démarre le suivi automatiquement si la page est ouverte
  }

  /// Lancer le suivi GPS
  void startTracking() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showSnack("⚠️ Permission de localisation refusée");
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        _showSnack("🚫 Permission refusée définitivement");
        return;
      }
      bool isServiceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isServiceEnabled) {
        _showSnack("⚠️ Le GPS est désactivé");
        return;
      }

      timer = Timer.periodic(const Duration(seconds: 5), (_) async {
        try {
          final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
          if (!mounted) return;
          setState(() => lastPosition = position);

          await widget.db.updatePosition(widget.busId, position.latitude, position.longitude);
        } catch (e) {
          debugPrint("❌ Erreur GPS : $e");
        }
      });

      setState(() => isActive = true);
      _showSnack("🚍 Suivi activé");
    } catch (e) {
      _showSnack("Erreur : $e");
    }
  }

  void stopTracking() {
    timer?.cancel();
    timer = null;
    if (mounted) setState(() => isActive = false);
    _showSnack("🛑 Suivi arrêté");
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    stopTracking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: greenSotraco,
      appBar: AppBar(
        backgroundColor: greenSotraco,
        title: const Text("Position du Bus", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Carte info bus
            Card(
              color: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: Icon(Icons.directions_bus, color: greenSotraco, size: 32),
                title: Text("Bus ID : ${widget.busId}", style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(lastPosition != null
                    ? "📍 ${lastPosition!.latitude}, ${lastPosition!.longitude}"
                    : "Aucune position détectée pour l’instant"),
              ),
            ),
            const SizedBox(height: 30),

            // Boutons activer / arrêter / changer bus
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: yellowSotraco,
                    foregroundColor: Colors.black,
                    minimumSize: const Size(140, 48),
                    side: const BorderSide(color: Colors.white, width: 2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: isActive ? null : startTracking,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text("Activer"),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(140, 48),
                    side: const BorderSide(color: Colors.white, width: 2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: isActive ? stopTracking : null,
                  icon: const Icon(Icons.stop),
                  label: const Text("Arrêter"),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Bouton changer de bus
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: greenSotraco,
                minimumSize: const Size(180, 48),
                side: const BorderSide(color: Colors.white, width: 2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.swap_horiz),
              label: const Text("Changer de bus"),
              onPressed: () async {
                await BusStorage.clearBus();
                if (!mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const SelectBusPage()),
                      (route) => false,
                );
              },
            ),

            const SizedBox(height: 40),

            Text(
              isActive ? "🟢 Suivi en cours..." : "🔴 Suivi arrêté",
              style: TextStyle(
                  color: isActive ? yellowSotraco : Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
