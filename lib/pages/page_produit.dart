import 'package:esmtimes/components/drawer_perso.dart';
import 'package:esmtimes/widgets/titre_logo.dart';
import 'package:material_ui/material_ui.dart';

class PageProduit extends StatefulWidget {
  const new({super.key});

  @override
  State<PageProduit> createState() => _PageProduitState();
}

class _PageProduitState extends State<PageProduit> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: DrawerPerso(),
      appBar: AppBar(
        title: const TitreLogo(),
      ),
      body: const Center(
        child: Text(
          "Contenu de la page des produits",
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}