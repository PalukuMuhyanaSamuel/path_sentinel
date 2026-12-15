import 'package:path_sentinel/features/data/services/remote_db_service.dart';
import 'package:path_sentinel/features/domain/entities/signature.dart';
import 'package:path_sentinel/utils/exceptions.dart';

/// Utilisé quand le fichier .env est absent : l'application fonctionne hors ligne.
class UnavailableRemoteService implements RemoteDbService {
  @override
  Future<List<Signature>> readSignatures() async {
    throw ServerException(reason: "Configuration Supabase manquante (fichier .env).");
  }
}