# Sources du Labo de lecture

Le Sprint 1 contient 49 exemples distincts. Les 10 voyelles ont une fiche et au moins un mot illustratif. Les quatre mots introductifs utilisés dans les leçons sur l’accent et la réduction sont comptés une seule fois. Les deux sens de замок sont comptés séparément.

## Accents et sens

- [OpenRussian, données du dictionnaire](https://github.com/Badestrand/russian-dictionary/tree/50e210c4803237779cb562bc1abcea529066031c), attribution OpenRussian et contributeurs, CC BY-SA 4.0. Les graphies accentuées des 49 exemples ont été contrôlées dans les tables de mots et de flexions. Une seule voyelle porte nécessairement l’accent des exemples monosyllabiques. Les formes мя́л, нёс, бы́л et би́л ont été vérifiées dans les conjugaisons. Les sens de за́мок et замо́к ont été vérifiés séparément. Les traductions françaises et les explications sont rédigées pour le Labo. Les tables du dictionnaire servent à la vérification hors jeu.

## Prononciation

- [RuTranscript 2.2.0](https://pypi.org/project/RuTranscript/2.2.0/) a servi à comparer les transcriptions allophoniques des exemples à partir de leur accent donné. Le Labo utilise une transcription API pédagogique qui omet des détails comme la labialisation ou le dévoisement partiel de consonnes finales. Elle conserve les contrastes enseignés. La sortie automatique varie notamment entre [ʌ] et l’écriture pédagogique [ə] sur certains а et о finaux. Pour хорошо́, le dernier [o] suit la lecture manuelle de ForeverRusse et l’accent final du dictionnaire, malgré la sortie automatique divergente.
- [Wiktionnaire anglophone, documentation de ru-IPA](https://github.com/benwing2/RuNounChanges/blob/cbf09ea71c5d9495931613d81d6fb699b52c44d7/ru-IPA-doc) et [exemples de contrôle](https://github.com/benwing2/RuNounChanges/blob/cbf09ea71c5d9495931613d81d6fb699b52c44d7/lua/ru-pron-testcases.lua) ont servi de référence complémentaire pour la réduction, la notation des consonnes palatalisées et l’effet du contexte. Les repères de prononciation en français restent approximatifs. Les divisions servent à repérer les syllabes toniques.
- Les ressources en ligne de Cambridge, Duke et Yale étaient inaccessibles depuis l’environnement de validation. Les contrôles linguistiques ci-dessus reposent sur les sources effectivement consultées.

Le ZIP contient seulement les fiches originales du Labo avec les formes courantes vérifiées, les explications et les transcriptions pédagogiques. Il ne distribue ni dictionnaire complet, ni code de transcription, ni enregistrement. Aucun son n’a été ajouté au Labo pour ce sprint. La synthèse du client utilisée ailleurs dans ForeverRusse ne garantit pas la distinction de deux accentuations comme за́мок et замо́к.
