import 'package:esmtimes/services/auth_service.dart';
import 'package:esmtimes/services/cafeteria_service.dart';
import 'package:esmtimes/services/commande_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';

/// Installe un faux Firebase où Awa est déjà connectée avec ce [role].
Future<FakeFirebaseFirestore> connecterEnTest({
  String role = 'etudiant',
}) async {
  final firestore = FakeFirebaseFirestore();
  await firestore.collection('utilisateurs').doc('u1').set({
    'nom': 'Awa',
    'email': 'awa@esmt.sn',
    'role': role,
  });
  AuthService.instance = AuthService(
    auth: MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'u1', email: 'awa@esmt.sn'),
    ),
    firestore: firestore,
  );
  CommandeService.instance = CommandeService(firestore: firestore);
  CafeteriaService.instance = CafeteriaService(firestore: firestore);
  await AuthService.instance.restaurerSession();
  return firestore;
}
