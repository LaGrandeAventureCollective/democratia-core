# Democratia Core — Journal de développement

**La Grande Aventure Collective · Democratia direta**  
Version 0.1 — 3 décembre 2026

## 1. Finalité

Ce journal conserve la mémoire opérationnelle du projet : changements, motivations, incidents, tests, résultats et limites. Il complète [VISION.md](VISION.md), [ROADMAP.md](ROADMAP.md) et [ARCHITECTURE.md](ARCHITECTURE.md). Il ne remplace ni Git ni les décisions démocratiques de la communauté.

Les événements anciens sont reconstitués à partir des échanges disponibles. Les résultats rapportés correspondent aux vérifications effectuées à l'époque, et non à un nouvel audit du serveur. Les dates et identifiants non confirmés ne doivent pas être inventés.

## 2. Fondation de l'écosystème — juin et juillet 2026

- WordPress : espace public de découverte, d'éducation et de présentation du projet.
- Discourse : espace communautaire de discussion et de délibération.
- Democratia Core : extension destinée à porter progressivement les mécanismes démocratiques.
- OpenProject : organisation du travail et réalisation des missions collectives.

Le serveur Ubuntu héberge Discourse et OpenProject avec Docker. Caddy assure le rôle de proxy inverse. L'intégration fonctionnelle entre les plateformes reste à développer; leur coexistence ne constitue pas encore un système démocratique intégré.

Le dépôt `LaGrandeAventureCollective/democratia-core` est créé. Le plugin est chargé par Discourse à travers le mécanisme `after_code` de la configuration Docker. Le squelette Ruby, les routes, les paramètres et les traductions française et anglaise sont introduits. Les journaux et Rails confirment le chargement du plugin.

### Incident initial : page blanche du parcours

Après connexion, le participant est redirigé vers `/democratia/onboarding`, mais la page devient blanche. Plusieurs vérifications de chargement du plugin, de reconstruction du conteneur et de récupération du code sont réalisées en juillet. Le problème demeure alors non résolu. La chronologie exhaustive des essais de cette période reste à reconstituer depuis Git si nécessaire.

## 3. Reprise et résolution — 2 décembre 2026

### 3.1 Consolidation de l'environnement

- Mise à niveau de discourse_docker de `0059511` à `e00572d`.
- Image de base observée : `discourse/base:2.0.20261126-1309`, Ruby 4.0.10.
- Suppression des images Docker pendantes avec `docker image prune -f` : environ 32 Go récupérés; environ 41 Go disponibles sur 75 Go après nettoyage.
- Sauvegarde préalable, reconstruction avec application arrêtée, remplacement du conteneur et vérification HTTP 200.

L'augmentation de capacité du serveur n'a pas été nécessaire à cette étape. Une reconstruction peut entraîner des migrations de base de données : le retour à une ancienne image ne garantit pas un retour arrière complet.

### 3.2 Correction du parcours Ember

| Commit | Changement |
|---|---|
| `85990be` | Ajout du template parent avec outlet pour les routes Democratia |
| `72a9a32` | Correction du contrôleur pour charger le layout Ember de Discourse |

Le contrôleur de page ne force plus `layout false` ni le contournement de `preload_json`. Il utilise `raise ::ApplicationController::RenderEmpty.new`, conformément au mécanisme de rendu employé dans ce contexte Discourse. Le template parent fournit l'outlet nécessaire à la route enfant.

Résultat : la page du parcours s'affiche. Le défaut de layout était une cause probable de l'incident; les changements combinés ont résolu le symptôme sans isoler expérimentalement chaque facteur.

## 4. Prototype du parcours — 2 et 3 décembre 2026

### 4.1 Changements significatifs

| Commit | Changement |
|---|---|
| `55fff5e` | Sécurisation de la redirection et exemption des administrateurs |
| `28d2885` | Persistance de la progression et chargement du statut |
| `bdd4f28` | Parcours interactif et contrôle des transitions |
| `b9cc9d3` | Achèvement sécurisé et redirection vers le forum |

Le prototype comprend cinq étapes numérotées de 0 à 4. Elles sont des emplacements techniques temporaires, et non les cinq étapes définitives d'une expérience démocratique.

Deux champs utilisateur sont enregistrés : `democratia_onboarding_step` (entier) et `democratia_onboarding_completed` (booléen). Le serveur constitue la source de vérité. La progression est protégée par un verrou utilisateur lors des écritures. Le client charge le statut, transmet les transitions et affiche les erreurs.

| Méthode | Route | Fonction |
|---|---|---|
| GET | `/democratia/onboarding` | Page Ember |
| GET | `/democratia/onboarding/status` | Statut de l'utilisateur connecté |
| PUT | `/democratia/onboarding/progress` | Progression contrôlée |
| PUT | `/democratia/onboarding/complete` | Achèvement autorisé à l'étape 4 |

L'initialiseur vérifie le statut lors de la navigation et redirige les participants non exemptés dont le parcours est incomplet. Les administrateurs sont temporairement exemptés. Les visiteurs anonymes ne sont pas soumis à cette redirection. Cette logique côté client n'est pas une barrière d'autorisation générale pour toutes les ressources du forum.

### 4.2 Tests de progression et de sécurité

| Vérification | Résultat observé |
|---|---|
| Connexion d'un compte non administrateur | Redirection vers le parcours |
| Connexion d'un administrateur | Exemption fonctionnelle |
| Passage à l'étape suivante | Progression enregistrée |
| Déconnexion et reconnexion | Progression conservée |
| Réinitialisation administrative à 0 | Étape 0 affichée |
| Étape négative, supérieure à 4 ou non numérique | HTTP 422 |
| Saut de plusieurs étapes | HTTP 422 |
| Retour forcé à une étape inférieure | HTTP 422 |
| Lecture du statut sans connexion | HTTP 403 |
| Écriture sans jeton CSRF valide | HTTP 403 |
| Deux requêtes simultanées vers l'étape 1 | Deux HTTP 200, progression finale 1 |
| Onglet obsolète tentant une transition dépassée | Erreur affichée; rechargement resynchronise |
| Achèvement prématuré à l'étape 2 | HTTP 422 |
| Bouton final à l'étape 4 | Libellé d'achèvement affiché |
| Achèvement à l'étape 4 | Redirection vers le forum |
| Lecture des champs persistants après achèvement | Étape 4, completed true |
| Reconnexion après achèvement | Accès direct au forum |
| Répétition de l'achèvement | HTTP 200, completed true |
| Achèvement sans CSRF | HTTP 403 |

Ces tests manuels valident le périmètre du prototype. Ils ne constituent pas une suite automatisée exhaustive ni un audit de sécurité.

### 4.3 Limites restantes

- Distinguer la progression maximale atteinte de l'étape actuellement consultée afin de permettre la relecture sans perdre les acquis.
- Améliorer la resynchronisation des onglets et les messages d'erreur.
- Approfondir les tests de concurrence, de permissions et de transitions.
- Définir les règles d'exemption et de reprise du parcours avant usage communautaire.
- Remplacer les étapes temporaires par les véritables expériences Moi, Nous et Agir ensemble.
- Ne pas confondre achèvement technique et consentement démocratique.

## 5. Consolidation des courriels — 3 décembre 2026

### 5.1 Situation initiale

La récupération de mot de passe ne produisait pas de courriel. Discourse avait été installé avec la configuration de courriel ignorée. Un compte de test a pu être récupéré via la console Rails avec saisie masquée du nouveau mot de passe. La tâche Rake initialement envisagée n'existait pas dans la version installée.

### 5.2 Solution retenue

Utilisation du service SMTP Proton Mail déjà disponible avec le domaine du projet. Les enregistrements MX, SPF, DKIM et DMARC étaient indiqués comme vérifiés dans l'interface Proton. Une adresse dédiée aux notifications et un jeton SMTP spécifique ont été créés. Le port 587 avec STARTTLS a été retenu; la connexion TLS a été vérifiée.

La configuration Docker a été sauvegardée, modifiée, puis validée comme YAML. Deux erreurs de manipulation du fichier ont été corrigées avant reconstruction. Les permissions du fichier ont été vérifiées.

### 5.3 Incident d'authentification SMTP

Après une première reconstruction, les paramètres SMTP étaient présents, mais l'envoi échouait avec `535 5.7.8 Error: authentication failed`. Un test SMTP direct depuis le conteneur a reproduit le refus. Un nouveau jeton a été créé, testé directement avec saisie masquée, puis enregistré dans la configuration. L'authentification a été vérifiée à partir du YAML sans afficher le secret. Une nouvelle sauvegarde et reconstruction ont suivi. L'ancien jeton a été révoqué.

### 5.4 Validation

- Forum accessible : HTTP 200.
- Courriel de récupération reçu.
- Création d'un nouveau compte en navigation privée.
- Courriel d'activation reçu et activation réussie.
- Redirection du nouveau participant vers l'étape 0.

La configuration SMTP est opérationnelle pour ces usages. La délivrabilité à grande échelle, les quotas et les rebonds restent à évaluer avant une ouverture importante. Aucun jeton, mot de passe ou contenu de configuration sensible ne doit être enregistré dans ce journal public.

## 6. Consolidation HTTPS et Redis — 3 décembre 2026

### 6.1 HTTPS

Caddy redirige HTTP vers HTTPS (308); le forum répond en HTTPS (HTTP 200). Des références HTTP internes ont été observées dans le navigateur. Les cinq ressources examinées étaient accessibles en HTTPS. Le paramètre Discourse `force_https` a été activé. Les vérifications suivantes montrent une réponse HTTPS 200, une politique CSP `upgrade-insecure-requests` et la disparition des avertissements de contenu mixte observés.

Des avertissements de fonctionnalités Permissions-Policy non reconnues par le navigateur subsistent; aucun impact fonctionnel n'a été constaté. Les intégrations externes n'ont pas toutes été testées.

### 6.2 Redis

Pendant une reconstruction, Redis a signalé une configuration mémoire défavorable (`vm.overcommit_memory=0`) et un conflit d'écoute sur le port 6379. La reconstruction a néanmoins abouti.

Correction : `vm.overcommit_memory=1` appliqué au système et enregistré dans `/etc/sysctl.d/99-redis-overcommit.conf`. Ce réglage concerne l'hôte entier. Sa persistance après redémarrage n'a pas encore été testée.

Vérifications dans le conteneur actif :

- `redis-cli ping` : PONG.
- Une seule instance Redis observée.
- `loading:0`, `async_loading:0`.
- `rdb_bgsave_in_progress:0`, `rdb_last_bgsave_status:ok`.
- `aof_enabled:0` : AOF désactivé, sauvegardes RDB observées.
- Journal : `Background saving terminated with success`.

Aucun dysfonctionnement actuel n'a été constaté. Le conflit de port semble limité à la reconstruction, mais sa cause exacte n'a pas été démontrée. Ne pas changer le port ni reconstruire uniquement pour ce symptôme historique sans nouvelle preuve.

## 7. Documentation permanente — 3 décembre 2026

| Étape | Fichier | Commit | Statut |
|---|---|---|---|
| 2.7.1 | VISION.md | `5afd293` | Publié sur main |
| 2.7.2 | ROADMAP.md | `c979fe0` | Publié sur main |
| 2.7.3 | ARCHITECTURE.md | `7029114` | Publié sur main |
| 2.7.4 | DEVELOPMENT_LOG.md | À renseigner après publication | Première version |

Ces documents sont des références évolutives. Les modifications documentaires seules ne nécessitent pas de reconstruction du forum. Le commit documentaire le plus récent n'est pas nécessairement celui du code exécuté dans le conteneur.

## 8. Pratiques opérationnelles à préserver

- Travailler dans `/root/democratia-core` pour le dépôt et `/var/discourse` pour le lanceur Docker. Utiliser les chemins explicites après reconnexion SSH.
- Procéder par petits changements, vérifier les différences et ne publier que les fichiers attendus.
- Pour Rails en production, exécuter les commandes avec l'utilisateur `discourse` dans le conteneur; l'exécution en root a rencontré un problème d'authentification PostgreSQL.
- Pour la sauvegarde Discourse, la commande `docker exec app discourse backup` a fonctionné; l'exécution avec `-u discourse` a rencontré un problème sudo.
- Avant reconstruction : vérifier l'espace disque, effectuer une sauvegarde adaptée et vérifier son intégrité. Une vérification gzip ne remplace pas un test de restauration.
- Ne pas faire fonctionner simultanément une reconstruction susceptible de migrer les données et l'application active sur les mêmes données persistantes.
- Après reconstruction : vérifier le démarrage, HTTP, les parcours touchés et les journaux ciblés.
- Ne jamais partager la configuration Docker brute, les variables d'environnement complètes ni les journaux susceptibles d'exposer des secrets. Le lanceur peut afficher des variables SMTP lors du démarrage.
- Ne pas modifier OpenProject ou d'autres services sans nécessité et sans vérifier les conséquences.

## 9. Point de reprise

### État au 3 décembre 2026

Infrastructure opérationnelle dans le périmètre testé. Prototype du parcours validé manuellement. SMTP, HTTPS et Redis consolidés. Trois documents permanents publiés; le quatrième est en cours d'intégration. Le dernier commit de code fonctionnel identifié est `b9cc9d3`; le dernier commit documentaire publié avant ce journal est `7029114`.

### Prochaine étape proposée

Après publication de ce journal, passer de la validation technique à la conception détaillée du véritable parcours démocratique :

1. Relire VISION.md et ROADMAP.md et clarifier les règles du parcours Moi → Nous → Agir ensemble.
2. Définir la bienvenue, le choix zéro, les régimes de participation, les trois décisions fondamentales (réalité commune, valeurs communes, code de conduite), la découverte du cycle collectif et la première contribution.
3. Distinguer les expériences individuelles, les décisions collectives, les permissions et les données réellement nécessaires. Le choix zéro doit rester intérieur, libre et non vérifiable.
4. Concevoir les états et transitions avant de remplacer les cinq étapes temporaires. Prévoir la relecture, la reprise et les erreurs.
5. Valider une première tranche fonctionnelle avec des tests techniques puis des participants pilotes, sans attendre l'ensemble des futurs modules.

L'ordre précis et les règles démocratiques de cette prochaine étape restent à valider. Le senti, le méta-senti, le moteur décisionnel et l'intégration OpenProject ne sont pas encore des fonctionnalités opérationnelles du plugin.

## 10. Convention pour les prochaines entrées

Ajouter une entrée datée après chaque changement significatif. Ne pas réécrire silencieusement les résultats anciens; corriger les erreurs par une note explicite.

```text
Date : AAAA-MM-JJ
Étape / objectif :
Situation initiale :
Décision et justification :
Changements / fichiers :
Commit(s) :
Déploiement : non requis / prévu / effectué
Tests et résultats observés :
Limites et incidents :
Risques / récupération :
Prochaine action :
```

Les identifiants de commits et résultats de tests doivent provenir de preuves observées. Ne pas inscrire de secrets ni de renseignements personnels de comptes de test. Les décisions de conception non approuvées doivent demeurer identifiées comme propositions.
