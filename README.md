# VMware Templates Lab

Dépôt centralisé pour l'automatisation de la création de VM via **Packer**. 
Structure conçue pour supporter plusieurs distributions OS de manière modulaire.

## Organisation
- `linux/` : Templates pour les distributions Linux.
- `windows/` : Templates pour les systèmes Windows.
- `scripts/` : Scripts d'automatisation réutilisables.

## Pourquoi ce projet ?
Ce dépôt permet de générer des "Golden Images" reproductibles pour mon infrastructure de test.

## Guide de contribution (pour moi-même)
1. Créer un sous-dossier dans `linux/` ou `windows/`.
2. Y ajouter son propre fichier `build.pkr.hcl`.
3. Utiliser les scripts communs dans le dossier `scripts/` pour éviter la duplication.