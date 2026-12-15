import 'dart:convert';

import 'package:crypto/crypto.dart';
const treeSeparator = '|&|';
const _excludedNames = {'thumbs.db', 'desktop.ini', '.ds_store', '.git'};

/// Fichiers/dossiers ignorés : temporaires ou système.
bool isExcluded(String name) {
  final n = name.trim().toLowerCase();
  return _excludedNames.contains(n) || n.endsWith('.tmp') || n.startsWith('~\$');
}

/// trim + minuscules, tri alphabétique, séparateur |&|
String buildNormalizedTree(Iterable<String> names) {
  final normalized = names
      .where((n) => !isExcluded(n))
      .map((n) => n.trim().toLowerCase())
      .where((n) => n.isNotEmpty)
      .toList()
    ..sort();
  return normalized.join(treeSeparator);
}

String structureHash(String normalizedTree) =>
    sha256.convert(utf8.encode(normalizedTree)).toString();