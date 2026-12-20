# OnexOptimizer

OnexOptimizer est un utilitaire Windows en mode console classique, avec un menu et une banniere en caracteres ASCII. Le projet reste dans un seul fichier `.bat`; PowerShell est integre au fichier pour executer les actions. Aucun installateur ni dependance externe n'est necessaire.

Version : **2.0.1**

## Utilisation

1. Telechargez ou clonez le depot.
2. Double-cliquez sur `OnexOptimizer.bat`.
3. Choisissez une option dans le menu texte et confirmez les operations systeme.

Le menu propose :

- **Optimisation recommandee** : reduit certaines animations Windows, active le mode de performance maximale et desactive la capture de jeux pour le compte courant.
- **Nettoyage** : supprime les fichiers temporaires accessibles; les fichiers utilises ou inaccessibles sont ignores.
- **Verification du disque** : lance CHKDSK sur `C:` avec reparation. Windows peut demander une autorisation administrateur ou proposer de planifier l'operation au prochain redemarrage.
- **Parametres Windows** : ouvre les parametres systeme.

Les actions ne demarrent pas automatiquement. L'outil ne ferme pas de processus, ne desactive pas Windows Update et ne desactive pas les services Windows.
