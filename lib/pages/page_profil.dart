import 'package:material_ui/material_ui.dart';
import 'package:esmtimes/widgets/titre_logo.dart';
import 'package:esmtimes/widgets/barre_bas.dart';

class PageProfil extends StatelessWidget {
  const PageProfil({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const TitreLogo()),
      bottomNavigationBar: const BarreBas(index: 2),
      body: const Center(child: Text('Mon profil étudiant')),
    );
  }
}
