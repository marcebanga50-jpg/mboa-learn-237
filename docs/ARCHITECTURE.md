# Architecture cible

## Objectif
Fournir une application Android et une plateforme Web reposant sur un socle commun, avec des services propres à MBOA LEARN 237.

## Stack proposée à valider par prototype
- Flutter pour Android et Web, sous réserve de valider les performances et l'expérience navigateur.
- Projet Supabase indépendant pour Auth, PostgreSQL, Storage et Row Level Security.
- Service serveur intermédiaire pour les fonctions IA ; aucune clé secrète dans les applications clientes.
- CI pour tests automatisés et génération des builds Android/Web.

## Domaines fonctionnels
Identités et profils ; parcours et programmes ; matières, chapitres et leçons ; ressources multimédias ; exercices et tentatives ; évaluations et résultats ; progression ; liens parent-enfant ; enseignants et modération ; abonnements et paiements ; défis et classements ; journal d'audit.

## Cloisonnement obligatoire
- Dépôt GitHub dédié : `marcebanga50-jpg/mboa-learn-237`.
- Projet Supabase distinct, à créer séparément.
- Identifiants d'application Android/Web dédiés.
- Secrets, clés, buckets, migrations, comptes, environnements et pipelines propres.
- Aucun partage de tables, utilisateurs, stockage ou secrets avec Cecilia Genius ou Cecilia School Manager.

## Principes techniques
- Moindre privilège et autorisations vérifiées côté serveur.
- Row Level Security activée sur les tables exposées.
- Paiements, rôles, récompenses et publication contrôlés côté serveur.
- Médias optimisés et téléchargement hors ligne progressif.
- Journalisation des actions sensibles et sauvegardes testées.

## Décisions à valider
Version Flutter, navigation Web, hébergement IA, politique de cache hors ligne, prestataires Mobile Money, conservation et suppression des données.
