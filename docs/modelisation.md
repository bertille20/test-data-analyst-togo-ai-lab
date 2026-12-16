# Modélisation : schéma et note explicative

![Schéma en étoile (vue Modèle de Power BI)](schema_modele.png)

## Choix d'architecture
Un **schéma en étoile** dans Power BI : il correspond à l'outil (filtres qui se propagent des dimensions vers les faits), il évite les doubles comptages et chaque table garde sa granularité propre.

| Table | Rôle | Granularité | Clé | Lignes |
|---|---|---|---|---|
| fait_transactions | Fait | 1 démarche | transaction_id | 4 200 |
| fait_tickets | Fait | 1 ticket d'assistance | ticket_id | 1 450 |
| fait_enquete | Fait | 1 réponse à l'enquête | reponse_id | 1 250 |
| fait_campagnes | Fait | 1 campagne dans 1 commune | campagne_id | 90 |
| dim_service | Dimension | 1 service | service_id | 12 |
| dim_commune | Dimension | 1 commune (+ ligne « NR ») ; connectivité fusionnée | commune_id | 101 |
| dim_structure | Dimension | 1 structure publique | structure_id | 50 |
| dim_date | Dimension | 1 jour (01/01/2025 – 31/01/2027), table de dates marquée | Date | 761 |

## Relations (toutes « un à plusieurs », filtrage à sens unique, actives)
| Dimension (1) | Fait (*) | Colonne du fait |
|---|---|---|
| dim_service | fait_transactions, fait_tickets, fait_enquete | service_id |
| dim_commune | fait_transactions, fait_tickets, fait_enquete, fait_campagnes | commune_id |
| dim_structure | fait_transactions | structure_id |
| dim_date | fait_transactions, fait_tickets, fait_enquete, fait_campagnes | date_soumission, date_ouverture, date_reponse, date_debut |

Soit **12 relations**. Power BI ajoute aussi des tables de dates automatiques pour les dates non reliées (date de lancement, de mise en service, de clôture) : elles ne servent à aucun visuel. Les tickets sont datés par leur ouverture ; la table de dates va jusqu'en janvier 2027 car des clôtures y sont datées.

## Contrôles contre les doubles comptages
- **Unicité des clés** vérifiée sur chaque dimension (12 services, 50 structures, 101 communes avec la ligne « NR ») et sur chaque fait après dédoublonnage (4 218 → 4 200 démarches).
- **Fusion référentiel + connectivité** : même granularité (1 ligne par commune), clé unique des deux côtés, 100 lignes avant et après la fusion.
- **Fusion démarches + catalogue** (pour calculer `delai_respecte`) : jointure « plusieurs à un », 4 200 lignes avant et après.
- **Intégrité référentielle** : aucun identifiant orphelin ; les communes vides ou inconnues pointent vers la ligne « NR » de `dim_commune`.
- **Taux** calculés en mesures DAX à partir de leurs composantes (`DIVIDE(numérateur, dénominateur)`), jamais par moyenne de taux.

## Liens volontairement refusés
| Lien possible | Pourquoi il est refusé |
|---|---|
| dim_structure → dim_commune | La commune de la structure (bureau qui traite le dossier) n'est pas celle de l'usager. Ce lien créerait un second chemin vers dim_commune et ferait dire aux filtres « Région » autre chose que le lieu de l'usager. |
| tickets → démarches | Aucun `transaction_id` ni `usager_id` dans les tickets. |
| enquête → démarches | Pas de `transaction_id` : on ne peut pas relier une réponse à une démarche précise (un usager peut avoir fait plusieurs démarches pour le même service). |
| campagnes → démarches | Aucun identifiant commun, pas de date de fin : aucun effet attribuable. |

## Analyses possibles seulement avec réserves
- **Croisements entre sources** (tickets pour 100 démarches, satisfaction par service, campagnes par commune) : agrégés par service, commune ou mois ; ce sont des ordres de grandeur, avec un risque d'erreur écologique.
- **Connectivité** : une seule mesure par commune, à des années différentes ; utilisée comme caractéristique fixe.
- **Filtres** : le segment « Canal » ne s'applique qu'aux démarches ; les segments « Service » et « Canal » n'ont pas d'effet sur les campagnes (masqués sur cette page).
