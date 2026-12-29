# MBOA LEARN 237

**Apprends aujourd'hui. Dirige demain.**  
*Learn Today. Lead Tomorrow.*

## Prototype 0.1
Premier parcours navigable :
- Accueil de marque.
- Choix Français / English.
- Choix Francophone / Anglophone.
- Sélection du niveau.
- Tableau de bord élève avec matières et indicateurs de démonstration.

Cette version ne comporte pas encore de comptes, backend, sauvegarde de progression ni contenus pédagogiques réels.

## Lancer localement
```bash
flutter pub get
flutter test
flutter run
```

## Construire un APK
```bash
flutter build apk --debug
```

GitHub Actions exécute les tests et produit un APK debug téléchargeable comme artefact du workflow lors d'un lancement manuel ou de changements pertinents sur main.

Documentation : [Charte](docs/PROJECT_CHARTER.md) · [Architecture](docs/ARCHITECTURE.md) · [Feuille de route](docs/ROADMAP.md) · [Sécurité](docs/SECURITY.md) · [Normes pédagogiques](docs/CONTENT_STANDARDS.md)

## Indépendance
Ce projet doit utiliser son propre backend, ses propres secrets, identifiants d'application, stockage et pipelines. Aucun élément de Cecilia Genius ou Cecilia School Manager ne doit être réutilisé.

## Connexion administrateur Supabase (préparation)

Le client Flutter Supabase est intégré, mais aucun projet Supabase MBOA n'est encore associé au dépôt. Les projets Supabase existants repérés appartiennent aux projets Cecilia et ne doivent pas être réutilisés.

Après création du projet Supabase indépendant, lancer l'application avec les deux paramètres publics :
```bash
flutter run \
  --dart-define=MBOA_SUPABASE_URL=https://<project-ref>.supabase.co \
  --dart-define=MBOA_SUPABASE_PUBLISHABLE_KEY=sb_publishable_<key>
```

Seuls les comptes dont le JWT contient le claim serveur `app_metadata.role = platform_admin` sont admis dans l'espace administrateur. Ne jamais placer une clé `service_role` ou une clé secrète dans l'application Flutter. Aucun écran d'inscription administrateur public n'est fourni : les comptes seront créés et autorisés de manière contrôlée.

La connexion et le catalogue distant restent désactivés tant que le projet MBOA n'a pas été créé, configuré et que la migration validée n'a pas été déployée.
