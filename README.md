# Services publics numériques : une adoption acquise, une qualité de service à renforcer

Test pratique Data Analyst, Togo AI Lab. Bertille ADJAKLY, décembre 2026.

## Synthèse
78 % des 4 200 démarches sont déposées par l'usager lui-même (web, application mobile, USSD), avec des résultats identiques quel que soit le canal. En revanche, tous les services traitent les dossiers en 4 jours environ, quel que soit le délai annoncé : seules 38 % des démarches sont prêtes à la date promise. Une démarche sur deux nécessite une aide, et la résolution d'une demande d'aide prend 22 jours en médiane. Priorité recommandée : fiabiliser les délais et l'assistance avant d'élargir l'audience.

## Contenu du dossier

| Livrable demandé | Emplacement |
|---|---|
| Tableau de bord fonctionnel (5 pages) | `dashboard/Tableau_de_Bord_Service.pbix` |
| Aperçu du tableau de bord | `dashboard/Tableau_de_Bord_Service.pdf` |
| Modèle Power BI sans données | `dashboard/Tableau_de_Bord_Service.pbit` |
| Présentation de restitution | `livrables/Presentation_Bertille_ADJAKLY.pptx` (et `.pdf`) |
| Note de synthèse (4 pages) | `livrables/Note_de_synthese_Bertille_ADJAKLY.pdf` (et `.docx`) |
| Nettoyage et transformation (code M) | `powerquery/*.pq` (9 requêtes) |
| Calcul des indicateurs (55 mesures DAX) | `dashboard/mesures_dax.md` |
| Tableau des KPI et règles de calcul | `docs/fiches_kpi.md` |
| Dictionnaire des données | `docs/dictionnaire_donnees.md` |
| Schéma et note de modélisation | `docs/modelisation.md`, `docs/schema_modele.png` |
| Documentation technique réunie (PDF) | `docs/Documentation_technique_Bertille_ADJAKLY.pdf` |
| Données brutes (non modifiées) | `data/raw/` |
| Données préparées (sortie Power Query) | `data/clean/` |

```
├── data/
│   ├── raw/          8 fichiers CSV d'origine
│   └── clean/        8 tables préparées, exportées depuis Power BI
├── powerquery/       code M de chaque requête Power Query
├── dashboard/        fichier .pbix, aperçu PDF, modèle .pbit, mesures DAX, thème
├── docs/             fiches KPI, dictionnaire, modélisation, schéma
└── livrables/        présentation et note de synthèse
```

## Prérequis
- **Power BI Desktop** (Windows), version de décembre 2026 ou plus récente. Téléchargement gratuit sur le Microsoft Store.
- Aucun autre logiciel n'est nécessaire. Le PDF permet de consulter le tableau de bord sans Power BI.

## Consulter le tableau de bord
1. Ouvrir `dashboard/Tableau_de_Bord_Service.pbix` dans Power BI Desktop. Les données sont déjà chargées.
2. Naviguer avec les boutons en haut de page : Vue d'ensemble, Usage et démarches, Qualité de service, Satisfaction et territoires, Campagnes.
3. Filtrer avec les segments Période, Région, Service et Canal.
4. Survoler les boutons **i** pour lire la définition de chaque indicateur et ses limites.

Remarque : le PDF est une image figée. Certaines listes (par exemple « Démarches par service ») défilent dans le fichier .pbix et n'y sont pas affichées en entier.

## Reproduire le traitement
1. Ouvrir le fichier `.pbix`, puis **Accueil > Transformer les données**.
2. Pour chaque requête, cliquer sur l'engrenage de l'étape **Source** et sélectionner le fichier correspondant dans `data/raw/` (le tableau de `powerquery/LISEZ-MOI.md` indique quelle requête lit quel fichier).
3. Cliquer sur **Fermer et appliquer**. Power Query rejoue toutes les étapes de nettoyage, visibles dans le volet **Étapes appliquées**.
4. Vérifier les valeurs de contrôle sans filtre : 4 200 démarches, 78,0 % en autonomie, 38,2 % de délais tenus, 22,2 jours de délai médian pour une demande d'aide, 43,0 % d'usagers satisfaits.

Les fichiers de `data/clean/` sont les tables obtenues à l'issue de Power Query (séparateur `;`, virgule décimale, dates au format AAAA-MM-JJ).

## Démarche
1. **Contrôle de la qualité** des 8 sources dans Power Query avant toute jointure : niveau de détail, clés, périodes, unités, anomalies.
2. **Nettoyage traçable** : chaque correction est une étape nommée ; aucune valeur n'est inventée, et les fichiers d'origine restent intacts.
3. **Modèle en étoile** : 4 tables de faits, 4 tables de référence, 12 relations « un à plusieurs ». Les liens écartés et leurs raisons sont détaillés dans `docs/modelisation.md`.
4. **16 indicateurs** sur 6 dimensions, calculés en DAX ; chaque taux est un total divisé par un total, jamais une moyenne de taux.

## Principales anomalies corrigées
- 18 démarches en double (4 218 → 4 200 lignes).
- Délai des demandes d'aide libellé « en heures » mais exprimé en jours (vérifié par les dates) : colonne renommée.
- Valeurs impossibles (délais négatifs, 0 tentative, −100 personnes) et notes hors de l'échelle 1 à 5 : recalculées ou neutralisées.
- Même valeur saisie de deux façons (web/Web, Terminee, Connexion, Urgente, Incertain) : harmonisée.
- Distance à Lomé incohérente (Golfe-1, commune de Lomé, à 487 km) : colonne non utilisée.

## Limites
Les demandes d'aide, l'enquête et les campagnes ne comportent pas de numéro de démarche : elles sont comparées par service, commune ou mois, et non usager par usager. La connectivité n'a été mesurée qu'une fois par commune. Les motifs de rejet et d'abandon ne figurent pas dans les données. Un lien observé ne démontre pas une cause. Détail : note de synthèse, partie 5.
