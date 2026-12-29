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
