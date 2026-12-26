import 'package:app_boutique_api/components/drawer_perso.dart';
import 'package:app_boutique_api/services/api_service.dart';
import 'package:material_ui/material_ui.dart';

class PageAccueil extends StatefulWidget {
  const PageAccueil({super.key});

  @override
  State<PageAccueil> createState() => _PageAccueilState();
}

class _PageAccueilState extends State<PageAccueil> {
  List<Map<String, dynamic>> utilisateurs = [];
  final ApiServices apiServices = ApiServices();

  // Chargeur
  bool _isLoading = false;

  // Messages d'erreur
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _isLoading = true;
    // Appel de la méthode fetchData pour récupérer les données de l'API
    String url = 'https://jsonplaceholder.typicode.com/users';
    apiServices.fetchData(url).then((data) {
      _isLoading = false;
      if (data != null && data is List) {
        setState(() {
          utilisateurs = List<Map<String, dynamic>>.from(data);
        });
      } else {
        setState(() {
          _errorMessage = 'Erreur lors de la récupération des données';
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: DrawerPerso(),
      appBar: AppBar(title: const Text('Page d\'accueil')),
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : _errorMessage != null
            ? Text(_errorMessage!)
            : ListView.builder(
                itemCount: utilisateurs.length,
                itemBuilder: (context, index) {
                  final utilisateur = utilisateurs[index];
                  return ListTile(
                    onTap: () {
                      // Naviguer vers la page de profil avec les arguments
                      Navigator.pushNamed(
                        context,
                        'page-profil',
                        arguments: utilisateur,
                      );
                    },
                    leading: Hero(
                      tag: "${utilisateur['id']}",
                      child: CircleAvatar(
                        backgroundImage: NetworkImage(
                          // Image générée par une api d'avatars aléatoires
                          'https://api.dicebear.com/9.x/avataaars/png?seed=${utilisateur['id']}',
                        ), // NetworkImage
                      ), // CircleAvatar
                    ), // Hero
                    title: Text(utilisateur['name'] ?? 'Nom inconnu'),
                    subtitle: Text(utilisateur['email'] ?? 'Email inconnu'),
                  ); // ListTile
                },
              ), // ListView.builder
      ), // Center
    ); // Scaffold
  }
}