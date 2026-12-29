# Catalogue pédagogique administrateur — MBOA LEARN 237

Statut : spécification validée pour le premier incrément. Aucune base distante n'est créée ou modifiée par ce document.

## Objectif
Fournir à l'administrateur une source de vérité consultable en permanence pour inventorier, contrôler, versionner et approuver les programmes scolaires camerounais avant leur utilisation dans les cours.

## Navigation
- Tableau de bord du catalogue
- Sous-systèmes et niveaux
- Classes, séries et spécialités
- Matières et programmes
- Documents sources
- Versions et historique
- File de vérification
- Journal d'audit

## Hiérarchie pédagogique
Pays → système éducatif → sous-système (francophone/anglophone) → ordre (maternelle/primaire/secondaire) → niveau → classe → série/filière/spécialité → matière → programme/version → module → chapitre/leçon → compétence/objectif → évaluation.

Ne pas supposer que toutes les classes ont des séries ou spécialités. Les relations optionnelles restent nulles lorsque non applicables. Conserver les noms officiels tels qu'ils apparaissent dans chaque source.

## Fiche programme
Champs obligatoires :
- intitulé et matière ;
- sous-système, ordre, niveau et classe ;
- série, filière ou spécialité si applicable ;
- autorité émettrice et référence réglementaire ;
- année/version déclarée et période d'application ;
- source originale (URL ou fichier) et type de source ;
- statut de vérification et notes de contrôle ;
- date de dernière vérification et administrateur responsable.

Champs pédagogiques :
- volume horaire annuel et hebdomadaire avec unité et régime (ex. plein temps / mi-temps) ;
- coefficient, uniquement lorsqu'il est attesté ;
- modules, durée, chapitres, contenus, compétences et objectifs ;
- type d'évaluation et référence d'examen, lorsqu'ils existent.

## Statuts et transitions
- draft : fiche en préparation ;
- needs_review : document ou métadonnées à contrôler ;
- verified : source et données contrôlées, mais pas encore publiées ;
- approved : autorisée par l'administrateur pour les parcours pédagogiques ;
- rejected : non retenue, avec motif obligatoire ;
- superseded : remplacée par une version ultérieure.

Transitions recommandées :
draft → needs_review → verified → approved.
Une fiche rejetée retourne en draft après correction. Une version approuvée n'est jamais écrasée : toute correction crée une nouvelle version et conserve l'ancienne. Une version remplacée reste consultable dans l'historique.

## Types de sources
- official_ministry : document publié par le ministère ;
- official_exam_board : document publié par un organisme officiel d'examen ;
- official_regulation : arrêté, décision ou texte réglementaire ;
- third_party_copy : copie d'un document officiel hébergée ailleurs ;
- school_progression : progression pédagogique d'établissement/enseignant ;
- independent_reference : ressource non officielle de comparaison.

La provenance du fichier et le statut d'autorité du contenu doivent être distincts. Un PDF portant l'en-tête d'un ministère mais hébergé sur un site tiers est une copie tierce d'un document ministériel, pas un lien d'hébergement ministériel.

## Écran principal
Filtres : sous-système, ordre, niveau, classe, série/filière, matière, année scolaire, statut, type de source.
Colonnes : programme, classe/série, matière, version, source, année d'application, statut, dernière vérification, responsable.
Actions : ouvrir, comparer les versions, marquer à vérifier, vérifier, approuver, rejeter avec motif, archiver comme remplacé, exporter.
Indicateurs : total de fiches, à vérifier, vérifiées, approuvées, rejetées, versions obsolètes.

## Sécurité et permissions
- L'administration du catalogue est réservée à un rôle serveur platform_admin.
- Le rôle et les permissions sont placés dans app_metadata contrôlé côté serveur, jamais dans user_metadata modifiable par l'utilisateur.
- Aucun bouton d'interface ne constitue une autorisation : toutes les mutations doivent être contrôlées côté serveur et par RLS.
- Les enseignants et élèves ne voient que les versions approved destinées à leur parcours.
- Chaque changement de statut, contenu, fichier ou version génère un événement d'audit.
- Les documents sources sont stockés dans un bucket privé ; les téléchargements passent par des URL signées et temporaires.
- Ne jamais enregistrer de données personnelles d'élèves dans le catalogue.

## Historique et audit
Journaliser au minimum : acteur, action, objet, identifiant de version, date UTC, anciennes/nouvelles valeurs utiles, motif et identifiant de requête. Ne jamais supprimer physiquement une version publiée ; utiliser un statut de remplacement.

## Importation documentaire
À l'import :
1. stocker le fichier original sans le modifier ;
2. calculer son empreinte SHA-256 côté serveur ;
3. saisir l'autorité, la date, la référence et l'URL d'origine ;
4. classer le type de source ;
5. extraire le texte dans un brouillon séparé ;
6. faire vérifier les modules, heures et coefficients par un humain ;
7. n'autoriser l'approbation qu'après validation des champs obligatoires.

## Règles de qualité
- Ne jamais inventer une heure, un coefficient, une série ou un chapitre.
- Distinguer curriculum, syllabus d'examen, progression annuelle, liste de manuels et référentiel professionnel.
- Conserver les contradictions relevées dans la source dans un champ d'anomalies, sans les corriger silencieusement.
- Chaque donnée extraite doit pouvoir pointer vers une page ou une section du document source.
- Les documents tiers restent étiquetés comme tels.

## Périmètre du premier incrément
1. Catalogue consultable avec filtres.
2. Fiches programmes et pièces jointes.
3. Workflow de vérification et approbation.
4. Versionnage non destructif.
5. Journal d'audit.
6. Import et export CSV/PDF en phase suivante.

## État technique
Le dépôt ne contient actuellement qu'un prototype Flutter sans authentification ni backend. Cette spécification ne signifie donc pas que l'interface administrateur ou le stockage sont déjà déployés. La migration SQL est un brouillon à auditer avant exécution sur le futur projet Supabase indépendant de MBOA LEARN 237.
