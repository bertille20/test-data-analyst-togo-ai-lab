# Étapes Power Query

Le nettoyage présenté dans le tableau de bord a été fait dans **Power Query** : chaque correction est une étape nommée, visible dans « Étapes appliquées » (Power BI Desktop > Transformer les données).

Ce dossier contient le code M de chaque requête, exporté depuis l'**Éditeur avancé** :

| Fichier | Requête | Source brute |
|---|---|---|
| dim_service.pq | dim_service | catalogue_services_numeriques.csv |
| connectivite.pq | connectivite (non chargée, sert à la fusion) | couverture_connectivite.csv |
| dim_commune.pq | dim_commune | referentiel_territorial.csv + connectivite |
| dim_structure.pq | dim_structure | structures_publiques.csv |
| fait_transactions.pq | fait_transactions | transactions_usagers.csv |
| fait_tickets.pq | fait_tickets | tickets_assistance.csv |
| fait_enquete.pq | fait_enquete | enquete_satisfaction.csv |
| fait_campagnes.pq | fait_campagnes | campagnes_sensibilisation.csv |

La table `dim_date` est créée en DAX (voir `dashboard/mesures_dax.md`).

Pour rejouer : ouvrir le `.pbix`, puis dans Power Query, **Paramètres de la source** de chaque requête → pointer vers le fichier correspondant dans `data/raw/`. Les fichiers `.pq` contiennent le chemin utilisé sur le poste de développement.
