import 'package:path_sentinel/features/domain/entities/signature.dart';

class SignatureSupabaseModel extends Signature {
  const SignatureSupabaseModel({
    super.id,
    super.software,
    super.severity,
    super.cve,
    super.description,
    super.remediation,
    super.normalizedTree,
    super.structureHash,
  });

  // Noms de colonnes supposés : à adapter à la table vulnerability_signatures.
  factory SignatureSupabaseModel.fromMap({required Map<String, dynamic> map}) {
    String text(String key) => ((map[key] ?? "") as String).trim();

    return SignatureSupabaseModel(
      id: (map["id"] ?? 0) as int,
      software: text("software"),
      severity: text("severity").toUpperCase(),
      cve: text("cve"),
      description: text("description"),
      remediation: text("remediation"),
      normalizedTree: text("normalized_tree"),
      structureHash: text("structure_hash").toLowerCase(),
    );
  }
}