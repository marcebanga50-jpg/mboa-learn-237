# Sécurité et protection des mineurs

## Exigences minimales
- Ne jamais commiter de secrets, clés privées ou clés service-role.
- Ne jamais intégrer de clé fournisseur IA dans une application cliente.
- Activer et tester Row Level Security sur les données exposées.
- Vérifier côté serveur les droits pour chaque opération sensible.
- Séparer les rôles élève, parent, enseignant, modérateur et administrateur.
- Journaliser les actions sensibles.
- Minimiser les données collectées et définir leur durée de conservation.
- Prévoir des procédures de signalement, correction, export et suppression.

## Élèves et familles
- Collecter uniquement les informations nécessaires.
- Vérifier et autoriser la liaison parent-enfant.
- Un parent ne voit que les enfants qui lui sont correctement liés.
- Les conversations avec le tuteur ne sont pas automatiquement accessibles au parent.
- Éviter d'exposer inutilement les identités dans les classements.
- Modérer les interactions et les contenus.

## Paiements
- Vérifier les transactions côté serveur auprès du prestataire.
- Ne jamais considérer une capture d'écran ou une réponse cliente comme preuve de paiement.
- Traiter les notifications de paiement de manière idempotente.
- Expliquer clairement les conditions d'abonnement et de récompense.

## Publication
Cycle obligatoire : brouillon → soumission → contrôle pédagogique et des droits → approbation ou retour → publication.

Cette documentation est une base de conception, pas une certification de sécurité ou un avis juridique. Une revue adaptée aux marchés servis sera nécessaire avant lancement.
