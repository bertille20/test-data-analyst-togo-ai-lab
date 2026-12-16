# Fiches des indicateurs (KPI)

16 indicateurs, répartis sur les **6 dimensions** : adoption, performance, assistance, satisfaction, accessibilité territoriale, sensibilisation.
Chaque indicateur est une **mesure DAX** du fichier `dashboard/Tableau_de_Bord_Service.pbix` (table « Mesures »).

Règles communes :
- **Période** : du 01/01/2025 au 01/12/2026, date d'extraction. Décembre 2026 ne compte qu'un jour et n'apparaît pas dans les courbes mensuelles.
- **Taux** : chaque taux est calculé en divisant une somme par une somme (`DIVIDE(numérateur ; dénominateur)`), jamais en faisant la moyenne de taux. `DIVIDE` renvoie un vide au lieu d'une erreur quand le dénominateur vaut 0.
- **Filtres** : tous les indicateurs réagissent aux segments Période, Région, Service et Canal. Exceptions : le canal ne s'applique qu'aux démarches, et le service et le canal ne s'appliquent pas aux campagnes.
- **Valeurs** : celles du tableau de bord, sans aucun filtre.

## Tableau récapitulatif

| N° | Dimension | Indicateur | Mesure DAX | Valeur | Page |
|---|---|---|---|---|---|
| K01 | Adoption | Démarches soumises | `Nb démarches` | 4 200 | 1, 2 |
| K02 | Adoption | Démarches faites en autonomie | `% démarches en autonomie` | 78,0 % | 1, 2 |
| K03 | Adoption | Moyenne de démarches par mois | `Moyenne démarches par mois` | 182 | 2 |
| K04 | Performance | Démarches terminées dans le délai promis | `% délai promis tenu` | 38,2 % | 1, 3 |
| K05 | Performance | Délai réel médian de traitement | `Délai réel médian (j)` | 4 jours | 3 |
| K06 | Performance | Démarches rejetées | `% rejet` | 13,9 % | 1, 3 |
| K07 | Performance | Démarches abandonnées | `% abandon` | 8,2 % | 3 |
| K08 | Assistance | Démarches avec assistance demandée | `% avec assistance` | 49,5 % | 2 |
| K09 | Assistance | Tickets résolus | `% tickets résolus` | 74,7 % | 3 |
| K10 | Assistance | Délai médian pour régler un ticket | `Délai médian ticket (j)` | 22,2 jours | 1, 3 |
| K11 | Satisfaction | Usagers satisfaits (note 4 ou 5) | `% usagers satisfaits` | 43,0 % | 1, 4 |
| K12 | Satisfaction | Usagers qui recommanderaient le service | `% recommandation` | 33,8 % | 4 |
| K13 | Accessibilité territoriale | Démarches pour 100 000 habitants | `Démarches pour 100 000 hab` | 41,7 | 4 |
| K14 | Accessibilité territoriale | Couverture 4G pondérée par la population | `Couverture 4G pondérée` | 57,7 % | 4 |
| K15 | Sensibilisation | Taux de conversion des campagnes | `Taux de conversion` | 35,6 % | 5 |
| K16 | Sensibilisation | Coût par inscription ou clic | `Coût par inscription` | 2 548 FCFA | 5 |

---

## Adoption

### K01 · Démarches soumises
- **Objectif** : mesurer le volume d'usage des services en ligne.
- **Définition** : nombre de démarches soumises, une fois les doublons retirés.
- **Mesure DAX** : `Nb démarches = COUNTROWS(fait_transactions)`
- **Valeur** : 4 200 démarches.
- **Périmètre** : toutes les démarches, tous statuts.
- **Découpages possibles** : mois, trimestre, service, canal, statut, région, commune.
- **Source** : fait_transactions (`transaction_id`).
- **Limites** : il y a peut-être plus de démarches dans la réalité ; le fichier ressemble à un échantillon (30 à 61 démarches par commune).

### K02 · Démarches faites en autonomie
- **Objectif** : suivre la part des démarches faites sans passer par un guichet.
- **Définition** : démarches faites par Web, Mobile ou USSD ÷ toutes les démarches.
- **Numérateur** : démarches dont le canal n'est pas « Guichet assisté » (3 276). **Dénominateur** : toutes les démarches (4 200).
- **Mesure DAX** :
  ```
  % démarches en autonomie =
  DIVIDE(CALCULATE([Nb démarches], fait_transactions[canal] <> "Guichet assisté"), [Nb démarches])
  ```
- **Valeur** : 78,0 %.
- **Découpages possibles** : mois, service, région.
- **Source** : fait_transactions (`canal`).
- **Limites** : faire sa démarche « en autonomie » n'empêche pas de demander de l'aide (voir K08).

### K03 · Moyenne de démarches par mois
- **Objectif** : donner un rythme d'usage comparable d'une période à l'autre.
- **Définition** : nombre moyen de démarches par mois complet.
- **Mesure DAX** :
  ```
  Moyenne démarches par mois =
  AVERAGEX(CALCULATETABLE(VALUES(dim_date[mois]), dim_date[mois_complet] = 1), [Nb démarches])
  ```
- **Valeur** : 182 démarches par mois.
- **Périmètre** : les 23 mois complets (janvier 2025 à novembre 2026).
- **Source** : fait_transactions + dim_date (`mois`, `mois_complet`).
- **Limites** : le mois de décembre 2026 est exclu, car il ne compte qu'un jour.

## Performance

### K04 · Démarches terminées dans le délai promis
- **Objectif** : savoir si l'administration tient la promesse de délai faite à l'usager.
- **Définition** : démarches terminées dans le délai promis ÷ démarches terminées dont le délai est connu.
- **Numérateur** : `delai_respecte` = 1 (1 050). **Dénominateur** : `delai_respecte` non vide (2 749).
- **Règle de calcul de `delai_respecte`** (Power Query) : 1 si statut = Terminée et délai réel ≤ délai promis du service ; 0 si le délai est dépassé ; vide si la démarche n'est pas terminée ou si son délai est inconnu.
- **Mesure DAX** :
  ```
  Nb terminées dans le délai = CALCULATE([Nb démarches], fait_transactions[delai_respecte] = 1)
  Nb terminées avec délai connu = CALCULATE([Nb démarches], NOT ISBLANK(fait_transactions[delai_respecte]))
  % délai promis tenu = DIVIDE([Nb terminées dans le délai], [Nb terminées avec délai connu])
  ```
- **Valeur** : 38,2 %. Elle tombe à 15,4 % pour les services promis « en 1 jour ».
- **Découpages possibles** : délai promis, service, canal, mois, région.
- **Sources** : fait_transactions (`statut_transaction`, `delai_traitement_jours`) + dim_service (`delai_cible_jours`).
- **Limites** : 5 démarches terminées ont un délai inconnu (valeur négative vidée) et sont exclues.

### K05 · Délai réel médian de traitement
- **Objectif** : connaître le délai réellement vécu par l'usager.
- **Définition** : médiane du délai de traitement des démarches terminées. La moitié des démarches sont traitées plus vite, l'autre moitié plus lentement.
- **Mesure DAX** :
  ```
  Délai réel médian (j) =
  CALCULATE(MEDIAN(fait_transactions[delai_traitement_jours]), fait_transactions[statut_transaction] = "Terminée")
  ```
- **Valeur** : 4 jours.
- **Découpages possibles** : service, canal, région.
- **Limites** : le délai médian est le même (3 ou 4 jours) quel que soit le délai promis. C'est pourquoi les promesses courtes sont rarement tenues.

### K06 · Démarches rejetées
- **Objectif** : repérer les dossiers refusés par l'administration.
- **Définition** : démarches rejetées ÷ dossiers clos.
- **Numérateur** : statut = Rejetée (490). **Dénominateur** : dossiers clos, c'est-à-dire tous les statuts sauf « En cours » (3 532).
- **Mesure DAX** :
  ```
  Nb dossiers clos = CALCULATE([Nb démarches], fait_transactions[statut_transaction] <> "En cours")
  Nb rejetées = CALCULATE([Nb démarches], fait_transactions[statut_transaction] = "Rejetée")
  % rejet = DIVIDE([Nb rejetées], [Nb dossiers clos])
  ```
- **Valeur** : 13,9 %.
- **Limites** : le motif du rejet n'est pas dans les données. Les démarches « En cours » sont exclues, car on ne connaît pas encore leur issue.

### K07 · Démarches abandonnées
- **Objectif** : mesurer les démarches que l'usager n'a pas menées au bout.
- **Définition** : démarches abandonnées ÷ dossiers clos.
- **Numérateur** : statut = Abandonnée (288). **Dénominateur** : dossiers clos (3 532).
- **Mesure DAX** : `% abandon = DIVIDE([Nb abandonnées], [Nb dossiers clos])`
- **Valeur** : 8,2 %.
- **Contrôle** : aboutissement (78,0 %) + rejet (13,9 %) + abandon (8,2 %) = 100 %.
- **Limites** : on ne sait pas à quelle étape l'usager abandonne.

## Assistance

### K08 · Démarches avec assistance demandée
- **Objectif** : mesurer le besoin d'aide des usagers.
- **Définition** : démarches pour lesquelles l'usager a demandé de l'aide ÷ toutes les démarches.
- **Numérateur** : `assistance_requise` = Oui (2 077). **Dénominateur** : 4 200.
- **Mesure DAX** :
  ```
  % avec assistance =
  DIVIDE(CALCULATE([Nb démarches], fait_transactions[assistance_requise] = "Oui"), [Nb démarches])
  ```
- **Valeur** : 49,5 %.
- **Limites** : on ne sait pas quel type d'aide a été apporté.

### K09 · Tickets résolus
- **Objectif** : mesurer l'efficacité du support.
- **Définition** : tickets résolus ÷ tickets traités, c'est-à-dire tous les tickets sauf ceux en attente.
- **Numérateur** : statut = Résolu (913). **Dénominateur** : 1 450 − 227 en attente = 1 223.
- **Mesure DAX** :
  ```
  % tickets résolus = DIVIDE([Nb tickets résolus], [Nb tickets] - [Nb tickets en attente])
  ```
- **Valeur** : 74,7 %.
- **Limites** : les tickets ne sont pas reliés à une démarche précise.

### K10 · Délai médian pour régler un ticket
- **Objectif** : mesurer la rapidité du support.
- **Définition** : médiane du délai de résolution des tickets résolus, en jours.
- **Mesure DAX** :
  ```
  Délai médian ticket (j) =
  CALCULATE(MEDIAN(fait_tickets[delai_resolution_jours]), fait_tickets[statut_ticket] = "Résolu")
  ```
- **Valeur** : 22,2 jours.
- **Découpages possibles** : priorité, catégorie, service, région.
- **Limites** : la colonne s'appelait « heures » dans la source, mais ses valeurs sont en jours. Les valeurs −5 ont été recalculées à partir des dates.

## Satisfaction

### K11 · Usagers satisfaits
- **Objectif** : mesurer la satisfaction des usagers.
- **Définition** : réponses avec une note de satisfaction de 4 ou 5 ÷ réponses avec une note valide.
- **Numérateur** : note ≥ 4 (534). **Dénominateur** : notes valides de 1 à 5 (1 243).
- **Mesure DAX** :
  ```
  Nb satisfaits = CALCULATE(COUNTROWS(fait_enquete), fait_enquete[satisfaction_globale] >= 4)
  Nb notes valides = COUNT(fait_enquete[satisfaction_globale])
  % usagers satisfaits = DIVIDE([Nb satisfaits], [Nb notes valides])
  ```
- **Valeur** : 43,0 %. Note moyenne : 3,24 sur 5.
- **Découpages possibles** : région, service, tranche d'âge, note de facilité.
- **Limites** : on ne peut pas relier une réponse à une démarche précise. Les 7 notes hors échelle ont été vidées.

### K12 · Usagers qui recommanderaient le service
- **Objectif** : mesurer l'adhésion des usagers.
- **Définition** : réponses « Oui » ÷ toutes les réponses.
- **Numérateur** : « Oui » (422). **Dénominateur** : 1 250 réponses.
- **Mesure DAX** :
  ```
  % recommandation =
  DIVIDE(CALCULATE(COUNTROWS(fait_enquete), fait_enquete[recommanderait_service] = "Oui"), COUNTROWS(fait_enquete))
  ```
- **Valeur** : 33,8 %.
- **Limites** : les réponses « Ne sait pas » sont comptées au dénominateur.

## Accessibilité territoriale

### K13 · Démarches pour 100 000 habitants
- **Objectif** : comparer l'usage entre territoires de tailles différentes.
- **Définition** : démarches des communes connues ÷ population × 100 000.
- **Numérateur** : démarches avec une commune connue (4 172). **Dénominateur** : population estimée (10 000 957).
- **Mesure DAX** :
  ```
  Démarches pour 100 000 hab =
  DIVIDE(CALCULATE([Nb démarches], dim_commune[commune_id] <> "NR"), SUM(dim_commune[population_estimee])) * 100000
  ```
- **Valeur** : 41,7.
- **Limites** : la population est estimée, et son année n'est pas connue. Le fichier ressemble à un échantillon : à lire comme une **comparaison entre régions**, pas comme un taux d'usage réel.

### K14 · Couverture 4G pondérée par la population
- **Objectif** : décrire la qualité de la connexion là où vivent les usagers.
- **Définition** : moyenne de la couverture 4G des communes, où chaque commune compte selon sa population.
- **Mesure DAX** :
  ```
  Couverture 4G pondérée =
  VAR t = FILTER(dim_commune, NOT ISBLANK(dim_commune[couverture_4g_pct]))
  RETURN DIVIDE(SUMX(t, dim_commune[couverture_4g_pct] * dim_commune[population_estimee]),
                SUMX(t, dim_commune[population_estimee])) / 100
  ```
- **Valeur** : 57,7 %.
- **Limites** : une seule mesure par commune, faite en 2024, 2025 ou 2026 selon la commune. 2 communes n'ont pas de mesure 4G.

## Sensibilisation

### K15 · Taux de conversion des campagnes
- **Objectif** : mesurer combien d'interactions se transforment en clic ou en inscription.
- **Définition** : clics ou inscriptions ÷ interactions.
- **Numérateur** : 74 257. **Dénominateur** : 208 565.
- **Mesure DAX** : `Taux de conversion = DIVIDE([Inscriptions], [Interactions])`
- **Valeur** : 35,6 %. Taux d'interaction : 23,1 %, calculé sur les 87 campagnes dont la portée est connue.
- **Découpages possibles** : canal de diffusion, thème, organisateur, région.
- **Limites** : les « clics » et les « inscriptions » sont mélangés dans la source. Rien ne relie une campagne aux démarches, donc on mesure la **réaction** aux campagnes, pas leur effet sur l'usage.

### K16 · Coût par inscription ou clic
- **Objectif** : comparer l'efficacité des dépenses de sensibilisation.
- **Définition** : budget engagé ÷ clics ou inscriptions des campagnes dont le budget est connu.
- **Numérateur** : 186 992 431 FCFA. **Dénominateur** : 73 382.
- **Mesure DAX** :
  ```
  Coût par inscription =
  DIVIDE([Budget engagé], CALCULATE([Inscriptions], NOT ISBLANK(fait_campagnes[budget_fcfa])))
  ```
- **Valeur** : 2 548 FCFA. Il va de 2 280 FCFA (sensibilisation terrain) à 3 136 FCFA (radio).
- **Limites** : 3 campagnes n'ont pas de budget et sont exclues. Les mêmes limites que K15 s'appliquent.
