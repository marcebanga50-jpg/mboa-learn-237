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

Cette version ne comporte pas encore de comptes élèves, sauvegarde de progression ni contenus pédagogiques réels.

## Backend Supabase

Le projet Supabase **MBOA LEARN 237** est provisionné dans l'organisation **Cecilia Connect** (région `us-east-1`).

- Project ref : `rkvqehpztpdkbggydpjn`
- API URL : `https://rkvqehpztpdkbggydpjn.supabase.co`
- Client Flutter : `supabase_flutter`
- Clé client : publishable key uniquement (`sb_publishable_...`).
- La clé secrète / `service_role` ne doit jamais être intégrée dans Flutter, dans GitHub ou dans un artefact mobile.

### Lancer avec la configuration du projet

Fournir la clé publishable localement au moment du lancement (ne pas la committer) :

```bash
flutter pub get
flutter run \
  --dart-define=MBOA_SUPABASE_URL=https://rkvqehpztpdkbggydpjn.supabase.co \
  --dart-define=MBOA_SUPABASE_PUBLISHABLE_KEY=sb_publishable_<your_key>
```

Pour générer un APK, reprendre les deux mêmes `--dart-define` avec `flutter build apk --release`.

L'authentification administrateur est limitée aux comptes dont le JWT contient le claim serveur `app_metadata.role = platform_admin`. Ce rôle doit être attribué par un processus de confiance côté serveur / console d'administration, jamais par un champ de profil modifiable par le client. Aucun écran d'inscription administrateur public n'est fourni.

### Catalogue pédagogique

La migration `supabase/migrations/20261229130000_curriculum_catalog.sql` prépare :
- les programmes et leurs métadonnées de source ;
- les versions de programme ;
- les modules et éléments d'apprentissage ;
- le journal d'audit ;
- la protection RLS initiale réservée aux administrateurs de plateforme.

**État au 29 décembre 2026 :** migration SQL appliquée à la base distante. Les cinq tables du catalogue sont créées avec RLS activé et les contrôles de sécurité Supabase ne signalent aucun problème. L'écran administrateur lit désormais les fiches directement depuis `curriculum_programs` ; la base est actuellement vide. Les exemples fictifs ont été retirés. L’application élève lit uniquement les fiches approuvées. Une migration complémentaire accorde le SELECT public sur les seules fiches dont le statut est `approved`; les brouillons et les journaux d’audit restent réservés aux administrateurs. Les opérations de création, modification, vérification et approbation restent à développer.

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

Ce projet garde son propre codebase, son propre projet Supabase, ses propres identifiants et ses propres données. Aucun backend de Cecilia Genius ou Cecilia School Manager n'est utilisé.


## Android build

The Android release APK is built automatically by GitHub Actions on pushes to `main`. Download the `mboa-learn-237-release-apk` artifact from the Actions run.
