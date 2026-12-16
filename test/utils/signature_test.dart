import 'package:flutter_test/flutter_test.dart';
import 'package:path_sentinel/utils/signature.dart';

void main() {
  group('buildNormalizedTree', () {
    test('met en minuscules, retire les espaces et trie', () {
      expect(buildNormalizedTree(['Skins', ' LUA ', 'plugins', 'Locale']),
          'locale|&|lua|&|plugins|&|skins');
    });

    test('ne dépend pas de l\'ordre de lecture du disque', () {
      expect(buildNormalizedTree(['b', 'a', 'c']), buildNormalizedTree(['c', 'a', 'b']));
    });

    test('ignore les fichiers temporaires et système', () {
      const noise = ['Thumbs.db', 'desktop.ini', '.DS_Store', '.git', 'cache.TMP', '~\$brouillon.docx'];
      expect(buildNormalizedTree([...noise, 'bin']), 'bin');
    });

    test('dossier sans élément exploitable : chaîne vide', () {
      expect(buildNormalizedTree(['Thumbs.db', '.git']), '');
      expect(buildNormalizedTree([]), '');
    });
  });

  group('structureHash', () {
    test('vecteur connu (SHA-256)', () {
      expect(structureHash('locale|&|lua|&|plugins|&|skins'), '7b21d938552f9e8303991e55856762ded78cc0f58fbcf1874b10a56a784e10f9');
    });

    test('64 caractères hexadécimaux en minuscules', () {
      expect(structureHash('x'), matches(RegExp(r'^[0-9a-f]{64}$')));
    });

    test('une différence d\'un caractère change le hash', () {
      expect(structureHash('bin|&|conf'), isNot(structureHash('bin|&|conf2')));
    });
  });
}
