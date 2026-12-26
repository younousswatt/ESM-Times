import 'package:app_boutique_api/components/drawer_perso.dart';
import 'package:material_ui/material_ui.dart';

class PageContact extends StatefulWidget {
  const new({super.key});

  @override
  State<PageContact> createState() => _PageContactState();
}

class _PageContactState extends State<PageContact> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: DrawerPerso(),
      appBar: AppBar(
        title: const Text("Nous contacter"),
      ),
      body: const Center(
        child: Text(
          "Contenu de la page de contact",
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}