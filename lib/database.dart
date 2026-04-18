import 'dart:convert';
import 'package:http/http.dart' as http;

class DatabaseHelper {
  static const String baseUrl = "https://innovweb.org/api";

  /// 🚍 Récupération de la liste des bus
  Future<List<Map<String, dynamic>>> getBuses() async {
    final url = Uri.parse("$baseUrl/buses");

    try {
      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is List) {
          return decoded.map<Map<String, dynamic>>((e) => {
            'id': e['id'],
            'numero_bus': e['numero_bus'],
          }).toList();
        } else {
          throw Exception("Format JSON invalide");
        }
      } else {
        throw Exception(
          "Erreur serveur (${response.statusCode}) : ${response.body}",
        );
      }
    } catch (e) {
      throw Exception("Erreur de connexion à l'API : $e");
    }
  }

  /// 📡 Mise à jour de la position du bus (CORRIGÉ)
  Future<void> updatePosition(int busId, double lat, double lng) async {
    final url = Uri.parse("$baseUrl/positions/update/$busId");

    try {
      final response = await http.post(
        url,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "latitude": lat,
          "longitude": lng,
        }),
      );

      if (response.statusCode == 200) {
        print("✅ Position mise à jour");
      } else {
        throw Exception(
          "Erreur serveur (${response.statusCode}) : ${response.body}",
        );
      }
    } catch (e) {
      throw Exception("Erreur réseau ou API : $e");
    }
  }
}
