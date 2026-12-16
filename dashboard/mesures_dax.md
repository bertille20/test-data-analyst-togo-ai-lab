# Mesures DAX du tableau de bord

Les **55 mesures** de la table « Mesures » du fichier `Tableau_de_Bord_Service.pbix`, copiées telles quelles.

Principes :
- les comptages de base sont écrits d'abord, puis les taux les réutilisent avec `DIVIDE` (pas d'erreur si le dénominateur vaut 0) ;
- un taux = somme ÷ somme, jamais une moyenne de taux ;
- les mesures « (affichage) » transforment un nombre en texte formaté (espace des milliers, unité) pour les cartes, dont les unités d'affichage automatiques (« 4,2K ») ne se règlent pas. Elles ne servent qu'à l'affichage, jamais dans un calcul.

## Démarches – volume et adoption

```
Nb démarches = COUNTROWS(fait_transactions)
```

```
% démarches en autonomie = DIVIDE(
    CALCULATE([Nb démarches], fait_transactions[canal] <> "Guichet assisté"),
    [Nb démarches]
)
```

```
Moyenne démarches par mois = AVERAGEX(CALCULATETABLE(VALUES(dim_date[mois]), dim_date[mois_complet] = 1), [Nb démarches])
```

```
Usagers distincts = FORMAT(DISTINCTCOUNT(fait_transactions[usager_id]), "#,##0")
```

```
% avec assistance = DIVIDE(CALCULATE([Nb démarches], fait_transactions[assistance_requise] = "Oui"), [Nb démarches])
```

## Démarches – délai promis

```
Nb terminées dans le délai = CALCULATE([Nb démarches], fait_transactions[delai_respecte] = 1)
```

```
Nb terminées avec délai connu = CALCULATE([Nb démarches], NOT ISBLANK(fait_transactions[delai_respecte]))
```

```
% délai promis tenu = DIVIDE([Nb terminées dans le délai], [Nb terminées avec délai connu])
```

```
% délai tenu (promesse 1 jour) = CALCULATE([% délai promis tenu], dim_service[delai_cible_jours] = 1)
```

```
Délai promis (j) = IF(HASONEVALUE(dim_service[service_id]), MAX(dim_service[delai_cible_jours]))
```

```
Délai réel médian (j) = CALCULATE(MEDIAN(fait_transactions[delai_traitement_jours]), fait_transactions[statut_transaction] = "Terminée")
```

## Démarches – issue des dossiers

```
Nb dossiers clos = CALCULATE([Nb démarches], fait_transactions[statut_transaction] <> "En cours")
```

```
Nb terminées = CALCULATE([Nb démarches], fait_transactions[statut_transaction] = "Terminée")
```

```
Nb rejetées = CALCULATE([Nb démarches], fait_transactions[statut_transaction] = "Rejetée")
```

```
Nb abandonnées = CALCULATE([Nb démarches], fait_transactions[statut_transaction] = "Abandonnée")
```

```
% aboutissement = DIVIDE([Nb terminées], [Nb dossiers clos])
```

```
% rejet = DIVIDE([Nb rejetées], [Nb dossiers clos])
```

```
% abandon = DIVIDE([Nb abandonnées], [Nb dossiers clos])
```

## Tickets d'assistance

```
Nb tickets = COUNTROWS(fait_tickets)
```

```
Nb tickets résolus = CALCULATE([Nb tickets], fait_tickets[statut_ticket] = "Résolu")
```

```
Nb tickets en attente = CALCULATE([Nb tickets], fait_tickets[statut_ticket] = "En attente")
```

```
% tickets résolus = DIVIDE([Nb tickets résolus], [Nb tickets] - [Nb tickets en attente])
```

```
% tickets en attente = DIVIDE([Nb tickets en attente], [Nb tickets])
```

```
Délai médian ticket (j) = CALCULATE(MEDIAN(fait_tickets[delai_resolution_jours]), fait_tickets[statut_ticket] = "Résolu")
```

## Enquête de satisfaction

```
Nb notes valides = COUNT(fait_enquete[satisfaction_globale])
```

```
Nb satisfaits = CALCULATE(COUNTROWS(fait_enquete), fait_enquete[satisfaction_globale] >= 4)
```

```
% usagers satisfaits = DIVIDE([Nb satisfaits], [Nb notes valides])
```

```
Note moyenne satisfaction = AVERAGE(fait_enquete[satisfaction_globale])
```

```
Note moyenne facilité = AVERAGE(fait_enquete[facilite_utilisation])
```

```
% recommandation = DIVIDE(CALCULATE(COUNTROWS(fait_enquete), fait_enquete[recommanderait_service] = "Oui"), COUNTROWS(fait_enquete))
```

## Territoires et connectivité

```
Démarches pour 100 000 hab = DIVIDE(CALCULATE([Nb démarches], dim_commune[commune_id] <> "NR"), SUM(dim_commune[population_estimee])) * 100000
```

```
Couverture 4G pondérée = VAR t = FILTER(dim_commune, NOT ISBLANK(dim_commune[couverture_4g_pct]))
RETURN DIVIDE(SUMX(t, dim_commune[couverture_4g_pct] * dim_commune[population_estimee]), SUMX(t, dim_commune[population_estimee])) / 100
```

```
Indice accessibilité pondéré = DIVIDE(SUMX(dim_commune, dim_commune[indice_accessibilite_numerique] * dim_commune[population_estimee]), SUM(dim_commune[population_estimee]))
```

## Campagnes de sensibilisation

```
Nb campagnes = COUNTROWS(fait_campagnes)
```

```
Nb campagnes portée connue = CALCULATE([Nb campagnes], NOT ISBLANK(fait_campagnes[personnes_touchees]))
```

```
Budget engagé = SUM(fait_campagnes[budget_fcfa])
```

```
Personnes touchées = SUM(fait_campagnes[personnes_touchees])
```

```
Interactions = SUM(fait_campagnes[interactions])
```

```
Interactions (portée connue) = CALCULATE([Interactions], NOT ISBLANK(fait_campagnes[personnes_touchees]))
```

```
Inscriptions = SUM(fait_campagnes[clics_ou_inscriptions])
```

```
Inscriptions (portée connue) = CALCULATE([Inscriptions], NOT ISBLANK(fait_campagnes[personnes_touchees]))
```

```
Taux d'interaction = DIVIDE([Interactions (portée connue)], [Personnes touchées])
```

```
Taux de conversion = DIVIDE([Inscriptions], [Interactions])
```

```
Coût par inscription = DIVIDE([Budget engagé], CALCULATE([Inscriptions], NOT ISBLANK(fait_campagnes[budget_fcfa])))
```

## Mesures d'affichage (texte formaté pour les cartes)

```
Nb démarches (affichage) = FORMAT([Nb démarches], "#,##0")
```

```
Nb dossiers clos (affichage) = FORMAT([Nb dossiers clos], "#,##0")
```

```
Nb terminées avec délai connu (affichage) = FORMAT([Nb terminées avec délai connu], "#,##0")
```

```
Nb terminées dans le délai (affichage) = FORMAT([Nb terminées dans le délai], "#,##0")
```

```
Nb rejetées (affichage) = FORMAT([Nb rejetées], "#,##0")
```

```
Nb notes valides (affichage) = FORMAT([Nb notes valides], "#,##0")
```

```
Nb satisfaits (affichage) = FORMAT([Nb satisfaits], "#,##0")
```

```
Délai médian ticket (affichage) = FORMAT([Délai médian ticket (j)], "0.0") & " j"
```

```
Budget engagé (affichage) = FORMAT([Budget engagé] / 1000000, "0.0") & " M FCFA"
```

```
Personnes touchées (affichage) = FORMAT([Personnes touchées], "#,##0")
```

```
Coût par inscription (affichage) = FORMAT([Coût par inscription], "#,##0") & " FCFA"
```
