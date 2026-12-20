# OnexOptimizer

OnexOptimizer est un utilitaire Windows avec une interface graphique, distribué dans un seul fichier `.bat`. L'interface est écrite en PowerShell et lancée depuis le fichier batch : aucune installation ni dépendance externe n'est requise.

Version : **2.0.0**

## Utilisation

1. Téléchargez ou clonez le dépôt.
2. Double-cliquez sur `OnexOptimizer.bat`.
3. Choisissez une action et confirmez les opérations qui modifient le système.

L'outil propose :

- **Optimisation recommandée** : réduit certaines animations Windows, active le mode de performance maximale (qui peut augmenter la consommation électrique) et désactive la capture de jeux pour le compte courant.
- **Nettoyage** : supprime les fichiers temporaires accessibles; les fichiers utilisés ou inaccessibles sont ignorés.
- **Vérification du disque** : lance CHKDSK sur `C:` avec réparation. Windows peut demander une autorisation administrateur ou proposer de planifier l'opération au prochain redémarrage.
- **Paramètres Windows** : ouvre les paramètres système.

Les actions ne démarrent pas automatiquement. L'outil ne ferme pas de processus, ne désactive pas Windows Update et ne désactive pas les services Windows.
