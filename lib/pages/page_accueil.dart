import 'package:material_ui/material_ui.dart';
import 'package:esmtimes/components/drawer_perso.dart';
import 'package:esmtimes/models/panier.dart';
import 'package:esmtimes/services/api_service.dart';
import 'package:esmtimes/utils/routeur.dart';
import 'package:esmtimes/widgets/titre_logo.dart';
import 'package:esmtimes/widgets/barre_bas.dart';

const vert = Color(0xFF123C2A); // notre vert principal

class PageAccueil extends StatefulWidget {
  const PageAccueil({super.key});
  @override
  State<PageAccueil> createState() => _PageAccueilState();
}

class _PageAccueilState extends State<PageAccueil> {
  List produits = []; // vide au début

  @override
  void initState() {
    super.initState();
    chargerProduits(); // à l'ouverture de la page
  }

  // Lire les produits sur GitHub
  void chargerProduits() async {
    final data = await ApiServices().fetchData(
        'https://raw.githubusercontent.com/younousswatt/ESM-Times/main/api/produits.json');
    if (data is List) {
      setState(() => produits = data);
    }
  }

  // La bannière : texte à gauche, photo à droite
  Widget banniere() {
    return Container(
      height: 160,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
          color: vert, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          const Expanded(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('PAUSE DE 10 H',
                      style: TextStyle(color: Color(0xFFDCEB9B))),
                  Text('Moins de file,\nplus de pause.',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          Image.asset('assets/images/sandwich_viande.jpeg',
              width: 140, height: 160, fit: BoxFit.cover),
        ],
      ),
    );
  }

  // Une carte produit
  Widget carte(p) {
    return Card(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Image.asset('assets/images/${p['image']}',
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) =>
                    const Center(child: Icon(Icons.fastfood))),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
            child: Text(p['nom'],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: vert, fontWeight: FontWeight.bold)),
          ),
          Row(
            children: [
              const SizedBox(width: 8),
              Expanded(
                child: Text('${p['prix']} F CFA',
                    style: const TextStyle(color: vert)),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle, color: vert),
                onPressed: () => setState(
                    () => panier.add(Map<String, dynamic>.from(p))),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: DrawerPerso(),
      appBar: AppBar(
        title: const TitreLogo(),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () =>
                Navigator.pushNamed(context, Routeur.routeProfil),
          ),
          const EndDrawerButton(),
        ],
      ),
      bottomNavigationBar: const BarreBas(index: 0),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: vert,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.shopping_cart),
        label: Text('${panier.length}'),
        onPressed: () async {
          await Navigator.pushNamed(context, Routeur.routePanier);
          setState(() {});
        },
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          banniere(),
          const SizedBox(height: 16),
          const Text('Les favoris',
              style: TextStyle(
                  color: vert, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),

          // Seulement les 4 premiers produits
          GridView.extent(
            maxCrossAxisExtent: 200,
            childAspectRatio: 0.8,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [for (final p in produits.take(4)) carte(p)],
          ),
          const SizedBox(height: 12),

          // Bouton vers toute la carte
          FilledButton(
            onPressed: () =>
                Navigator.pushNamed(context, Routeur.routeOffres),
            child: const Text('Voir toute la carte'),
          ),
          const SizedBox(height: 12),

          // Le message du bas
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1E7D7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text('Retrait express au comptoir de la cafétéria'),
          ),
        ],
      ),
    );
  }
}