# Democratia Core — Architecture technique

**La Grande Aventure Collective · Democratia direta**  
Version 0.1 — 3 décembre 2026 — référence évolutive

## 1. Finalité et statut

Ce document décrit les composants techniques au service de [VISION.md](VISION.md) et de [ROADMAP.md](ROADMAP.md). Il distingue les éléments vérifiés lors des travaux de développement, les limites connues et les propositions d'architecture cible. Il ne constitue pas une spécification démocratique ratifiée.

L'objectif est de rendre le système compréhensible, maintenable, réversible et transmissible. La logique démocratique doit rester indépendante du fournisseur d'hébergement et, autant que possible, des logiciels utilisés.

## 2. Architecture générale

```mermaid
flowchart TD
    W[WordPress : comprendre et apprendre] --> D[Discourse : communauté et délibération]
    D --- C[Democratia Core : mécanismes démocratiques]
    C -. intégration future .-> O[OpenProject : organiser l'action]
    O -. retour des résultats à concevoir .-> D
    D --> P[(PostgreSQL)]
    D --> R[(Redis)]
```

| Composant | Responsabilité | Statut |
|---|---|---|
| WordPress | Bibliothèque, éducation, présentation du projet | Existant |
| Discourse | Comptes, discussions, catégories, groupes, communauté | Opérationnel |
| Democratia Core | Extension des parcours et mécanismes démocratiques | Prototype d'intégration validé |
| OpenProject | Organisation des missions, tâches et suivi de l'action | Installé; intégration à concevoir |
| PostgreSQL | Persistance des données Discourse | Existant |
| Redis | Cache et services techniques de Discourse | Opérationnel |
| Caddy | Proxy inverse et terminaison HTTPS | Opérationnel |
| Proton Mail | Envoi des notifications et courriels transactionnels | Testé |

Les flèches pointillées représentent des intégrations futures, et non des échanges automatisés actuellement disponibles. L'hébergement de WordPress et les modalités d'identité partagée entre les trois applications restent à documenter.

## 3. Infrastructure opérationnelle

Le forum est hébergé sur un serveur Ubuntu chez Hetzner. Discourse est installé avec discourse_docker. OpenProject est également hébergé sur ce serveur. Le dépôt du plugin est public : https://github.com/LaGrandeAventureCollective/democratia-core.

| Élément | Référence opérationnelle |
|---|---|
| Forum | https://forum.lagrandeaventurecollective.com |
| Gestion des projets | https://projets.lagrandeaventurecollective.com |
| Installation Discourse | `/var/discourse` |
| Configuration du conteneur | `/var/discourse/containers/app.yml` |
| Conteneur Discourse | `app` |
| Données persistantes Discourse | `/var/discourse/shared/standalone` |
| Sauvegardes Discourse | `/var/discourse/shared/standalone/backups/default` |
| Copie de travail du plugin | `/root/democratia-core` |
| Branche principale | `main` |
| Configuration Caddy | `/etc/caddy/Caddyfile` |

Les chemins sont des références d'administration, pas des interfaces publiques. Les adresses IP, secrets, jetons, clés SSH et configurations complètes contenant des identifiants ne doivent jamais être publiés dans Git.

### 3.1 Réseau et HTTPS

Caddy redirige le trafic HTTP vers HTTPS et transmet les requêtes du forum au service local sur le port 8081, celles d'OpenProject au port 8080. Le réglage Discourse `force_https` a été activé. Les vérifications HTTP 308, HTTPS 200 et l'absence de l'avertissement de contenu mixte précédemment observé ont réussi.

Cela ne constitue pas un audit réseau complet : exposition effective des ports, pare-feu, renouvellement des certificats, intégrations externes et accès administratifs restent à vérifier périodiquement.

### 3.2 Courriels

Discourse utilise SMTP Proton Mail, port 587, STARTTLS et authentification login, avec un jeton dédié conservé dans la configuration privée du serveur. La récupération de mot de passe et l'activation d'un nouveau compte ont été testées avec succès. L'ancien jeton défaillant a été révoqué. Ne jamais afficher le mot de passe SMTP ni les sorties de commandes susceptibles de l'inclure.

### 3.3 Persistance et Redis

PostgreSQL conserve notamment les comptes et les champs personnalisés utilisés par le prototype. Redis est un composant technique distinct : il ne doit pas devenir la seule source de vérité des décisions démocratiques.

Le 3 décembre 2026, Redis répondait `PONG`, une seule instance était active et la dernière sauvegarde RDB était réussie. AOF était désactivé. Le réglage système `vm.overcommit_memory=1` a été appliqué et inscrit dans `/etc/sysctl.d/99-redis-overcommit.conf`. Sa persistance après redémarrage du serveur n'a pas été testée. Un conflit de port 6379 pendant une reconstruction n'a pas été reproduit dans le conteneur en service; sa cause exacte reste inconnue.

## 4. Organisation du plugin

Arborescence des fichiers identifiés lors du développement (non exhaustive) :

```text
 democratia-core/
 ├── plugin.rb
 ├── lib/democratia_core/engine.rb
 ├── config/
 │   ├── routes.rb
 │   ├── settings.yml
 │   └── locales/
 │       ├── server.en.yml
 │       └── server.fr.yml
 ├── app/controllers/democratia_core/onboarding_controller.rb
 ├── assets/javascripts/discourse/
 │   ├── democratia-route-map.js
 │   ├── initializers/democratia-onboarding.js
 │   ├── routes/democratia/onboarding.js
 │   ├── templates/democratia.gjs
 │   ├── templates/democratia/onboarding.gjs
 │   └── components/democratia-onboarding.gjs
 ├── VISION.md
 ├── ROADMAP.md
 ├── ARCHITECTURE.md
 └── DEVELOPMENT_LOG.md (prévu)
```

`plugin.rb` initialise le plugin, enregistre les champs personnalisés et monte le moteur Rails sous `/democratia`. `engine.rb` définit le moteur. `routes.rb` associe les routes aux actions du contrôleur. `settings.yml` contient notamment `democratia_core_enabled`, activé par défaut et accessible au client. Les fichiers de traduction préparent la localisation; la couverture linguistique complète reste à vérifier.

Le serveur Rails doit rester l'autorité pour les permissions et les transitions. Les composants Ember/Glimmer présentent l'interface et communiquent avec le serveur; ils ne constituent pas une barrière de sécurité suffisante à eux seuls.

## 5. Parcours d'intégration : architecture actuelle

### 5.1 Flux

```mermaid
flowchart TD
    A[Connexion Discourse] --> B{Compte anonyme ou administrateur?}
    B -- Oui --> F[Navigation normale]
    B -- Non --> C[GET status]
    C --> D{Parcours terminé?}
    D -- Oui --> F
    D -- Non --> E[Page onboarding]
    E --> G[Charger la progression]
    G --> H[PUT progress : étape suivante]
    H --> I{Étape 4?}
    I -- Non --> G
    I -- Oui --> J[PUT complete]
    J --> F
```

L'initialiseur utilise l'API plugin de Discourse, vérifie le statut de l'utilisateur et redirige les comptes ordinaires non complétés vers `/democratia/onboarding`. Il évite notamment de relancer la redirection sur cette page. L'exemption des administrateurs est temporaire et destinée au développement.

Le parcours est un prototype de cinq étapes numérotées de 0 à 4. Il valide la mécanique de navigation et de persistance, pas le contenu réel de Moi → Nous → Agir ensemble. La redirection est un mécanisme d'expérience utilisateur; elle ne garantit pas à elle seule l'interdiction de toutes les autres actions via API.

### 5.2 Contrat des routes

| Méthode | Route | Fonction |
|---|---|---|
| GET | `/democratia/onboarding` | Charger la page Ember |
| GET | `/democratia/onboarding/status` | Lire le statut du compte connecté |
| PUT | `/democratia/onboarding/progress` | Enregistrer une transition autorisée |
| PUT | `/democratia/onboarding/complete` | Terminer le parcours à l'étape 4 |

Le statut renvoie `onboarding_completed` (booléen) et `onboarding_step` (entier). La mise à jour reçoit `step` et renvoie `onboarding_step`. La complétion renvoie `onboarding_completed: true`. Les transitions invalides et la complétion prématurée renvoient HTTP 422. Les tests sans authentification ou sans jeton CSRF ont produit HTTP 403 dans les cas vérifiés.

### 5.3 Persistance

| Champ utilisateur | Type | Signification |
|---|---|---|
| `democratia_onboarding_step` | entier | Dernière étape enregistrée, 0 par défaut à la lecture |
| `democratia_onboarding_completed` | booléen | Parcours terminé, vrai uniquement après complétion |

Les champs sont enregistrés dans les champs personnalisés Discourse via `save_custom_fields`. Le contrôleur utilise `current_user`, et non un identifiant de compte fourni par le client. Les écritures sont encadrées par `current_user.with_lock`. Les valeurs non entières, négatives, supérieures à 4, les sauts d'étapes et les retours en arrière sont refusés. Une répétition de la même étape est acceptée. La complétion répétée à l'étape 4 est acceptée.

### 5.4 Interface

La route Ember charge le statut par AJAX. Le template parent contient un outlet; le template enfant instancie le composant Glimmer avec les données du modèle. Le composant conserve l'étape, l'état d'enregistrement et l'erreur, désactive le bouton pendant l'écriture et affiche « Terminer le parcours » à l'étape 4. Après complétion, il redirige vers la racine du forum.

Le correctif de la page blanche a notamment consisté à rétablir le chargement normal du layout Discourse dans le contrôleur (`raise ::ApplicationController::RenderEmpty.new`) et à ajouter le template parent. Ne pas réintroduire `layout false` sans comprendre ses effets sur le chargement de l'application Ember.

### 5.5 Tests et limites

Les essais manuels ont validé la redirection, l'exemption administrateur, la progression, la persistance après reconnexion, le refus des transitions invalides, la complétion, la redirection finale et la protection CSRF dans les scénarios testés. Deux requêtes simultanées identiques ont réussi sans progression incohérente. Un onglet devenu obsolète a affiché une erreur générique; son rechargement a récupéré le statut correct.

À consolider : tests automatisés, resynchronisation des onglets, messages d'erreur accessibles, reprise après interruption, distinction entre étape consultée et progression acquise, versionnement du parcours, contrôle des permissions côté serveur pour les futurs mécanismes démocratiques. Les essais manuels ne démontrent pas l'absence de toutes les courses concurrentes ou vulnérabilités.

## 6. Architecture cible des mécanismes démocratiques

Les modules ci-dessous sont des propositions de séparation des responsabilités, pas des classes, tables ou API existantes. Leur découpage doit être validé avant implémentation.

| Module logique | Responsabilité |
|---|---|
| Parcours | Accueil, apprentissage, reprise, progression versionnée |
| Communautés | Appartenance, rôles, juridictions, régimes de participation |
| Bases communes | Réalité commune, valeurs communes, code de conduite et leurs révisions |
| Senti | Expression volontaire du ressenti et des besoins cognitifs |
| Méta-senti | Rétroaction sur la qualité du processus collectif |
| Initiatives | Exploration, structuration, décision, action et synthèse |
| Décisions | Propositions, électorat admissible, règles, scrutin, résultat, recours |
| Missions | Transmission des mandats adoptés et suivi de l'action |
| Mémoire collective | Historique, synthèses, apprentissages et versions |
| Résilience | Contrôles, contestations, transparence et protection contre les abus |

### 6.1 Modèle de données à concevoir

Les entités candidates sont la communauté, l'appartenance, la version des règles, le parcours, l'initiative, la proposition, la décision, le scrutin, le mandat et la synthèse. Les relations, cardinalités et durées de conservation restent ouvertes. Les champs personnalisés sont adaptés au prototype simple; des tables dédiées avec migrations et contraintes pourront être nécessaires pour les objets collectifs complexes.

Chaque décision devrait être associée à la communauté compétente, à une version de ses règles et à un périmètre d'électorat déterminé selon ces règles. Les changements de règles ne devraient pas modifier silencieusement un scrutin en cours. Les exigences de secret du vote, de vérifiabilité et de contestation doivent être définies ensemble avant de choisir un modèle de stockage.

### 6.2 Participation et vie privée

Le choix zéro relève de l'engagement intérieur : aucun champ ne doit prétendre mesurer la sincérité d'une personne. Les régimes de participation doivent être explicites et compréhensibles. La collecte des données doit être proportionnée à leur finalité. Les réactions de senti (😊 😐 🙁 et ❓ 🔍 💡 🧩) ne doivent pas être assimilées automatiquement à des votes ni à des scores de loyauté. Leur signification, visibilité, agrégation et conservation sont à valider.

### 6.3 Moteur décisionnel

Le moteur devra séparer la délibération, l'admissibilité, le calcul du quorum, le seuil d'adoption, le scrutin et la proclamation du résultat. Les orientations de quorum simple et de seuil renforcé de 90 % pour certaines décisions fondamentales ne suffisent pas à définir un algorithme complet : dénominateurs, abstentions, arrondis, délais, modifications et recours doivent être clarifiés. Aucun seuil nouveau n'est adopté par ce document.

### 6.4 OpenProject

L'intégration cible doit permettre de traduire un mandat collectif adopté en mission opérationnelle, puis de rendre compte des résultats à la communauté. Il faut définir l'autorité de chaque système, les permissions, les correspondances d'identité, la gestion des doublons, les erreurs et les reprises. Une modification de tâche dans OpenProject ne devrait pas modifier rétroactivement une décision collective. L'API, l'authentification partagée et la synchronisation ne sont pas encore validées.

## 7. Sécurité et gouvernance technique

- Réutiliser l'authentification et les protections natives de Discourse; vérifier les autorisations côté serveur à chaque action sensible.
- Séparer rôle technique et légitimité démocratique : un administrateur système ne reçoit pas automatiquement un mandat politique.
- Appliquer le moindre privilège, protéger les secrets, limiter les données collectées et documenter les accès privilégiés.
- Prévoir la traçabilité des modifications de règles et des opérations sensibles sans compromettre le secret du vote ou la vie privée.
- Prévoir des mécanismes de recours, de correction et de récupération; éviter les modifications silencieuses de résultats.
- Ne pas transformer une exemption de développement en privilège démocratique permanent.

Ces exigences sont des orientations de conception. Aucun audit de sécurité indépendant ni test de restauration intégrale n'est attesté à ce stade.

## 8. Développement et déploiement

La copie de travail du plugin se trouve dans `/root/democratia-core`. Les modifications sont enregistrées dans Git et publiées sur `main`. La configuration `app.yml` clone le dépôt lors du bootstrap Discourse. Un commit publié n'est donc pas nécessairement déployé immédiatement dans le conteneur en service.

### 8.1 Vérifications de base

```bash
cd /root/democratia-core && git status --short && git log -1 --oneline
```

```bash
docker exec app git -C /var/www/discourse/plugins/democratia-core rev-parse --short HEAD
```

La seconde commande suppose que le répertoire cloné conserve ses métadonnées Git. Si elle échoue, vérifier le chemin et la méthode de construction avant de conclure à une divergence.

Les commandes Rails doivent être exécutées avec l'utilisateur `discourse` et `RAILS_ENV=production` dans le conteneur. Les opérations d'écriture en production exigent une justification, une sauvegarde adaptée et une validation explicite.

### 8.2 Reconstruction

Avant toute reconstruction : vérifier les changements, la compatibilité Discourse/plugin, l'espace disque, la sauvegarde récente et le plan de récupération. Les reconstructions précédentes ont nécessité une mise à jour de discourse_docker et un nettoyage d'images inutilisées. Ne pas lancer plusieurs bootstraps concurrents ni reconstruire pendant une opération de migration concurrente.

Séquence opérationnelle déjà utilisée : sauvegarder, arrêter le conteneur, lancer `./launcher bootstrap app` depuis `/var/discourse`, vérifier le succès, détruire l'ancien conteneur puis démarrer le nouveau. Cette séquence implique une interruption du forum et doit être exécutée étape par étape, jamais aveuglément. Les migrations peuvent rendre un simple retour à l'ancienne image insuffisant.

Les sorties du launcher peuvent contenir le secret SMTP. Ne jamais transmettre une sortie brute de démarrage; masquer les lignes contenant `SMTP_PASSWORD` et examiner les autres sorties avant partage. Les fichiers de documentation seuls ne nécessitent aucune reconstruction.

### 8.3 Sauvegardes et contrôle après déploiement

```bash
docker exec app discourse backup
```

Vérifier l'existence et l'intégrité gzip de l'archive produite. Une archive lisible ne garantit pas une restauration réussie. Prévoir une restauration isolée, une politique de rétention et une copie hors serveur; leur mise en place n'est pas confirmée. Les sauvegardes Discourse ne couvrent pas automatiquement WordPress, OpenProject, Caddy ni l'ensemble de la configuration du serveur.

Après déploiement, vérifier HTTPS, connexion, parcours concerné, erreurs serveur et état des services. Consigner le commit, les tests, les résultats et les limites dans `DEVELOPMENT_LOG.md`.

## 9. Références et état de vérification

Commits fonctionnels identifiés :

- `85990be` : template parent des routes Democratia.
- `72a9a32` : chargement du layout Ember.
- `55fff5e` : redirection et exemption administrateur.
- `28d2885` : persistance et chargement du statut.
- `bdd4f28` : interface interactive et transitions sécurisées.
- `b9cc9d3` : complétion et redirection finale, déployées et testées.
- `5afd293` : publication de VISION.md.
- `c979fe0` : publication de ROADMAP.md.

La référence de cette version est l'historique de développement jusqu'au 3 décembre 2026. Les chemins, contrats et résultats décrits proviennent des opérations rapportées; aucun inventaire exhaustif en direct du serveur ou du dépôt n'a été effectué pour cette rédaction. Les versions exactes des dépendances, la topologie WordPress/OpenProject, les tests automatisés et la politique de sauvegarde globale restent à inventorier.

## 10. Règle de maintenance

Mettre à jour ce document lorsqu'une responsabilité, une interface, une dépendance, un modèle de données ou une procédure opérationnelle change. Utiliser [VISION.md](VISION.md) pour le pourquoi, [ROADMAP.md](ROADMAP.md) pour les priorités et `DEVELOPMENT_LOG.md` pour la chronologie des travaux. Ne pas laisser une proposition technique devenir une règle démocratique par simple effet d'implémentation.
