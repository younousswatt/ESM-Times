import 'dart:convert';
import 'package:http/http.dart' as http;

final class ApiServices {
  // Variable qui stocke l'instance unique de la classe ApiServices
  static final ApiServices _instance = ApiServices._internal();

  // Constructeur privé pour empêcher la création d'instances supplémentaires
  ApiServices._internal();

  // Méthode pour obtenir l'instance unique de la classe ApiServices
  factory ApiServices() {
    return _instance;
  }

  // Méthode pour effectuer une requête GET à l'API
  Future<dynamic> fetchData(String url) async {
    try {
      // Simuler une requête GET à l'API
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        // Traiter la réponse de l'API
        print('Données récupérées avec succès : ${response.body}');
        // Retourner les données sous forme de JSON
        return jsonDecode(response.body);
      } else {
        print('Erreur lors de la récupération des données : ${response.statusCode}');
        print("Raison : ${response.reasonPhrase}");
      }
    } catch (e, stackTrace) {
      print('Erreur lors de la récupération des données : $e');
      print('Trace de la pile : $stackTrace');
    }
  }
}