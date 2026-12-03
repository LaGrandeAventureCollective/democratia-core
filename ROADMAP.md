# Democratia Core — Feuille de route

**La Grande Aventure Collective · Democratia direta**  
Version 0.1 — 3 décembre 2026 — proposition évolutive à valider

## 1. Finalité et méthode

Cette feuille de route traduit [VISION.md](VISION.md) en travaux réalisables. Elle ne constitue ni une constitution ni un calendrier contractuel. Les phases décrivent des dépendances et des capacités à acquérir, plutôt qu'une succession rigide de dates. Les expérimentations humaines peuvent commencer sans attendre l'automatisation complète.

Chaque fonctionnalité doit passer par quatre niveaux distincts : conception discutée, implémentation, validation technique, expérimentation démocratique. Une fonctionnalité techniquement validée ne devient pas automatiquement une règle collective légitime.

Les décisions de conception sont consignées dans `DEVELOPMENT_LOG.md`; les contrats techniques et l'infrastructure dans `ARCHITECTURE.md` (documents à créer). Les changements de finalité doivent être discutés dans `VISION.md`.

## 2. Vue d'ensemble

| Phase | Capacité recherchée | État au 3 décembre 2026 | Dépendances principales |
| --- | --- | --- | --- |
| 1 | Infrastructure accessible | Opérationnelle, surveillance à poursuivre | — |
| 2 | Prototype sécurisé du parcours | Validé techniquement dans le périmètre testé | 1 |
| 3 | Documentation permanente | En cours | 1–2 |
| 4 | Parcours Moi → Nous → Agir ensemble | À concevoir en détail et développer | 2–3 |
| 5 | Senti et méta-senti | À spécifier et expérimenter | 4 pour intégration, essais manuels possibles avant |
| 6 | Cycle des initiatives | À développer | 4–5, règles communautaires |
| 7 | Moteur décisionnel | À spécifier et développer | 6, règles de légitimité validées |
| 8 | Mandats et action avec OpenProject | À intégrer | 6–7 pour automatisation |
| 9 | Communautés pilotes | À préparer dès la phase 4 | Capacités adaptées à chaque essai |
| 10 | Résilience et évolution | Transversale, à approfondir | Toutes les phases |

## 3. Phase 1 — Infrastructure technologique

**Objectif :** permettre l'accès aux espaces d'apprentissage, de délibération et d'action.

- [x] WordPress comme espace public d'information et d'apprentissage.
- [x] Discourse et plugin Democratia Core déployés.
- [x] OpenProject disponible comme espace d'organisation du travail.
- [x] Dépôt GitHub et chaîne de déploiement du plugin.
- [x] HTTPS du forum et redirection HTTP vers HTTPS vérifiés.
- [x] SMTP Proton Mail : réception des courriels d'activation et de récupération vérifiée.
- [ ] Formaliser les procédures de restauration et effectuer un essai de restauration isolé.
- [ ] Documenter la surveillance, les mises à jour, les capacités et les dépendances.

**Validation :** accès au forum, inscription, activation et récupération fonctionnels; sauvegardes disponibles. La restauration effective, la capacité sous charge et l'ensemble des intégrations externes restent à tester. Ne pas exposer de secrets dans le dépôt ou les journaux partagés.

## 4. Phase 2 — Prototype et consolidation technique

**Objectif :** établir une base fiable pour le véritable parcours démocratique.

- [x] Route du parcours et affichage Ember fonctionnels.
- [x] Redirection des membres non administrateurs non intégrés.
- [x] Progression persistante des étapes temporaires 0 à 4.
- [x] Contrôle serveur des transitions, de la complétion et des requêtes non authentifiées ou sans CSRF.
- [x] Retour au forum après complétion; reconnexion sans redirection répétée.
- [x] Tests de transitions invalides, de complétion prématurée et de requêtes concurrentes simples.
- [x] Consolidation HTTPS et Redis; dernière sauvegarde RDB réussie.
- [ ] Ajouter des tests automatisés de régression et de concurrence plus étendus.
- [ ] Resynchroniser proprement les onglets dont la progression est devenue obsolète.
- [ ] Définir le traitement des comptes existants et la migration du prototype.

**Limites :** les cinq étapes sont temporaires; l'exemption des administrateurs est technique et provisoire. La cause exacte du conflit Redis observé pendant une reconstruction n'est pas établie; aucun conflit actif n'a été constaté ensuite. La persistance du réglage mémoire après redémarrage de l'hôte reste à vérifier.

## 5. Phase 3 — Documentation permanente

- [x] `VISION.md` : finalité, principes et questions ouvertes; publié au commit `5afd293`.
- [ ] `ROADMAP.md` : valider et publier cette feuille de route.
- [ ] `ARCHITECTURE.md` : composants, routes, données, permissions, dépendances et procédures de déploiement.
- [ ] `DEVELOPMENT_LOG.md` : historique des changements, incidents, tests, arbitrages et travaux restants.

**Critère de sortie :** un nouveau développeur peut comprendre la finalité du projet, identifier la prochaine tâche et reprendre le travail sans dépendre d'une conversation antérieure. Les documents publics ne contiennent ni jetons, ni mots de passe, ni données personnelles de test.

## 6. Phase 4 — Le véritable parcours démocratique

### 4A. Concevoir le parcours et son modèle de progression

- Définir les écrans, leur objectif pédagogique, les conditions de passage et les possibilités de retour.
- Distinguer étape affichée, progression maximale atteinte et complétion d'une version du parcours.
- Prévoir une migration explicite des comptes ayant terminé le prototype; ne pas considérer cette complétion comme un consentement démocratique.
- Définir ce qui est enregistré, pourquoi, pendant combien de temps et qui peut y accéder.
- Prévoir navigation accessible, reprise après interruption, messages d'erreur et tests de permissions.

### 4B. Moi — Entrer librement

Inscription → vérification du courriel → première connexion → bienvenue → choix zéro.

Présenter la finalité de l'expérience et inviter à réfléchir à son intention de contribuer. Le choix zéro est intérieur, libre et non vérifiable : aucun score moral ni collecte obligatoire de convictions. Distinguer cette réflexion des engagements comportementaux explicites. La forme du rituel d'entrée demeure à valider.

### 4C. Nous — Comprendre et construire les bases communes

Présenter les régimes de participation libre, exploratoire et délibérative, puis les trois décisions fondamentales : réalité commune, valeurs communes et code de conduite. Concevoir des simulations pédagogiques distinctes des véritables décisions collectives. Un nouveau membre découvre le cadre existant et les moyens de le faire évoluer; il ne ratifie pas à lui seul les fondations du groupe.

### 4D. Agir ensemble — Première contribution

Présenter le cycle d'une initiative, permettre de découvrir un espace pertinent et faciliter une première contribution significative. La forme exacte de cette contribution et son éventuel caractère obligatoire doivent être discutés. Ne pas créer une obligation artificielle de publier pour accéder au collectif.

**Validation technique :** reprise, navigation arrière sans perte, transitions autorisées côté serveur, accès selon les permissions, gestion des erreurs, migration et tests de régression.

**Validation humaine :** les participants comprennent la différence entre senti, consultation et décision, les bases communes et les moyens d'agir; ils peuvent exprimer leurs difficultés sans être pénalisés. Observer les abandons et les obstacles d'accessibilité. Les critères quantitatifs seront définis avant le pilote.

## 7. Phase 5 — Senti et méta-senti

**Objectif :** rendre perceptible l'état du collectif et permettre d'ajuster son processus sans transformer les réactions en votes.

1. Définir la signification des réactions envisagées (😊 😐 🙁 et ❓ 🔍 💡 🧩), leur portée et leur contexte.
2. Déterminer les règles de modification, d'agrégation, de visibilité et de confidentialité; éviter les classements de personnes.
3. Prototyper le senti sur un espace limité, avec une alternative textuelle accessible.
4. Concevoir le méta-senti : évaluation du processus, modalités de déclenchement, réponses possibles et responsabilité de leur suivi.
5. Tester les signaux minoritaires, les absences de réponse, les usages abusifs et les effets de conformisme.

**Validation :** les signaux sont compris et distingués des décisions; les réserves restent visibles; une rétroaction peut effectivement conduire à clarifier, ralentir ou ajuster la démarche. Aucun seuil automatique de blocage n'est fixé à ce stade.

## 8. Phase 6 — Cycle des initiatives collectives

**Objectif :** transformer une préoccupation en compréhension, orientation et action suivie.

Exploration → Structuration → Décisions → Action → Synthèse → nouvel apprentissage.

- Définir la communauté mère, les groupes, les initiatives, leurs frontières et leurs droits respectifs.
- Définir les régimes de participation et les conditions de transition entre étapes, sans confondre régime et statut individuel.
- Permettre l'émergence d'idées, la reconnaissance d'une priorité, la construction d'une compréhension partagée, la co-création d'options et la consolidation d'une orientation.
- Structurer les synthèses : accords, divergences, incertitudes, sources et compromis.
- Prévoir retour en arrière, suspension, abandon et réouverture documentés.
- Relier les décisions aux mandats, aux résultats et aux apprentissages.

**Validation :** une initiative test peut traverser le cycle, revenir à une étape précédente et conserver son historique. Les transitions sont compréhensibles et contestables. Tant que le moteur décisionnel n'est pas validé, les décisions réelles utilisent une procédure humaine explicitement convenue et documentée.

## 9. Phase 7 — Moteur décisionnel démocratique

**Objectif :** rendre les décisions légitimes, compréhensibles, vérifiables et révisables.

### 7A. Spécification démocratique préalable

Distinguer consultation, senti, décision procédurale, décision d'action et décision fondamentale. Pour chaque type, définir l'électorat admissible, le quorum, le dénominateur du seuil, les abstentions, la durée, la confidentialité, les recours et les conditions de révision. Les règles simples pour les décisions ordinaires et le soutien de 90 % pour les décisions fondamentales sont des orientations de travail, pas des paramètres ratifiés. Étudier les méthodes envisagées dans la vision, dont le jugement majoritaire et le vote par approbation.

### 7B. Implémentation progressive

- Versionner les règles et les figer pour chaque scrutin ouvert.
- Définir l'admissibilité et empêcher les votes multiples non autorisés.
- Calculer séparément participation et soutien; gérer quorum non atteint, égalités, abstentions et clôture.
- Protéger le secret lorsqu'il est requis tout en permettant la vérification du résultat.
- Conserver une trace des décisions, corrections et recours sans divulguer les votes secrets.
- Tester les cas limites, les changements d'appartenance, les accès non autorisés et les tentatives de manipulation.

**Validation :** résultats reproductibles à partir de cas de test; règles connues avant le scrutin; aucune modification silencieuse des règles en cours de vote. Expérimenter d'abord sur des décisions simulées ou réversibles. Les règles institutionnelles doivent être validées par les personnes concernées avant usage contraignant.

## 10. Phase 8 — De la décision à l'action avec OpenProject

**Objectif :** éviter que la démocratie s'arrête au vote.

- Définir un mandat : décision source, objectif, périmètre, responsables, ressources, échéances et modalités de reddition de comptes.
- Tester d'abord le transfert manuel d'un mandat et le retour d'information vers le forum.
- Définir ensuite l'intégration technique : identités, permissions, identifiants de liaison, synchronisation et gestion des erreurs.
- Prévenir les créations en double et les transferts non autorisés; prévoir une reprise manuelle.
- Rendre visibles les résultats, écarts, difficultés et propositions de révision au collectif.

**Validation :** un mandat adopté devient une mission traçable, les responsables peuvent agir et le collectif peut vérifier l'avancement et réviser le mandat. OpenProject ne décide pas à la place de la communauté.

## 11. Phase 9 — Expérimentations avec les communautés pilotes

La préparation commence dès la conception du parcours. Les groupes envisagés comprennent notamment un exécutif syndical et des travailleurs du soutien à domicile; leur participation effective reste à confirmer. L'objectif initial d'environ 20 participants, puis 200 et 1 000 à douze mois, est une ambition, non un engagement de croissance automatique.

| Palier | Expérience proposée | Condition avant élargissement |
| --- | --- | --- |
| Pré-pilote | Simulations et essais avec un petit groupe volontaire | Parcours compréhensible, problèmes bloquants corrigés |
| Environ 20 | Bases communes, senti, initiative réelle à faible risque | Capacité à délibérer, décider et rendre compte; obstacles documentés |
| Vers 200 | Plusieurs initiatives et groupes | Coordination, modération, soutien et infrastructure soutenables |
| Vers 1 000 | Extension graduelle | Résilience, gouvernance, capacité technique et inclusion démontrées |

Indicateurs à construire avec les pilotes : compréhension des règles, diversité des contributions, sentiment d'être entendu, qualité des synthèses, réalisation des mandats, temps investi, abandons, incidents et recours. Ne pas confondre volume de messages ou taux de participation avec qualité démocratique. Recueillir les retours de manière proportionnée et protéger les données.

Après chaque expérimentation : documenter les résultats, les désaccords, les effets inattendus et les changements proposés; décider de poursuivre, corriger, suspendre ou élargir. Prévoir des voies non numériques ou accompagnées lorsque nécessaire.

## 12. Phase 10 — Résilience et évolution démocratiques

Cette phase est transversale et ne doit pas être repoussée après la croissance.

- Gouvernance polycentrique : préciser les compétences locales et communes, les mécanismes de coordination et les recours.
- Encadrer les pouvoirs des administrateurs, modérateurs, gardiens du débat et coordinateurs; séparer autorité technique et légitimité démocratique.
- Prévoir mandats explicites, révocabilité, prévention de la concentration du pouvoir et gestion des conflits d'intérêts.
- Préserver la mémoire collective, la portabilité des données, les sauvegardes et la continuité en cas de panne ou de départ d'un responsable.
- Étudier l'accessibilité, la sobriété, le financement transparent et l'indépendance technologique.
- Explorer les rencontres synchrones (Jitsi envisagé), les rituels et le média social démocratique sans présumer de leur forme définitive.
- Encadrer les usages éventuels de l'IA : assistance à la synthèse sous contrôle humain, possibilité de contestation et absence de pouvoir décisionnel autonome.

**Validation continue :** exercices de restauration, revue des permissions, scénarios de captation du pouvoir et de crise, bilan de soutenabilité et révision des règles avec les communautés. Les mécanismes institutionnels plus avancés restent à concevoir et à expérimenter.

## 13. Prochaine séquence de travail

Après publication de cette feuille de route :

1. Produire et valider `ARCHITECTURE.md`.
2. Produire et valider `DEVELOPMENT_LOG.md`.
3. Reprendre la conception du parcours réel, phase 4A, écran par écran, avant de modifier le code.
4. Valider les règles de progression, de retour et de migration des comptes.
5. Développer par petits incréments testables, puis préparer les simulations et le pré-pilote.

Les phases 5 à 8 peuvent faire l'objet de conception et d'essais manuels parallèles; leur automatisation dépend de règles suffisamment clarifiées. Ne pas lancer une reconstruction du forum pour une simple modification documentaire.

## 14. Discipline de développement et critères communs

Pour chaque tâche : définir la finalité démocratique, les personnes concernées, les permissions, les données nécessaires, les risques et les critères d'acceptation. Identifier les décisions encore ouvertes avant de coder. Préférer les changements petits, réversibles et testables.

Avant déploiement : vérifier les différences de code, tester les cas normaux et les refus attendus, sauvegarder selon le risque, vérifier l'espace disque et prévoir la récupération. Après déploiement : vérifier le service et les parcours concernés, consigner le commit, les tests et les limites. Ne jamais publier de secrets. Une sauvegarde vérifiée en lecture n'est pas une restauration testée.

Les statuts de cette feuille de route doivent être actualisés sur la base de preuves. Un travail n'est déclaré terminé que dans le périmètre effectivement vérifié. Les choix démocratiques non ratifiés restent identifiés comme tels.

**Référence principale :** [VISION.md](VISION.md), version 0.1, et échanges de développement jusqu'au 3 décembre 2026. L'ordre détaillé, les critères de sortie et les tâches nouvelles de cette feuille de route sont des propositions à valider; aucun calendrier ferme ni seuil démocratique supplémentaire n'est adopté par ce document.
