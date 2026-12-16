# Dictionnaire des données préparées

Tables produites dans **Power Query** (code dans `powerquery/*.pq`) et exportées dans `data/clean/`.
Format des CSV : séparateur `;`, virgule décimale, UTF-8, dates au format `AAAA-MM-JJ`.
Période couverte : du 01/01/2025 au 01/12/2026 (date d'extraction).

Types : **Texte**, **Entier**, **Décimal**, **Date** (types Power BI).
« Vides » = nombre de cellules sans valeur après nettoyage.

---

## fait_transactions
Source : `transactions_usagers.csv` · 1 ligne = 1 démarche soumise · clé : `transaction_id` · **4 200 lignes** (4 218 avant suppression des doublons)

| Colonne | Type | Vides | Description et traitement |
|---|---|---|---|
| transaction_id | Texte | 0 | Identifiant unique de la démarche. 16 doublons exacts supprimés, puis 2 identifiants en double (TX00847, TX02829) dont on garde la ligne avec la commune renseignée. |
| date_soumission | Date | 0 | Date de dépôt. Relie à `dim_date`. |
| usager_id | Texte | 0 | Identifiant de l'usager (2 006 usagers distincts). |
| service_id | Texte | 0 | Service demandé. Relie à `dim_service`. |
| commune_id | Texte | 0 | Commune de l'usager. Les valeurs vides sont remplacées par `NR` (28 démarches). Relie à `dim_commune`. |
| structure_id | Texte | 0 | Structure qui traite le dossier. Relie à `dim_structure`. |
| canal | Texte | 0 | Web, Mobile, USSD, Guichet assisté. « web » harmonisé en « Web ». |
| statut_transaction | Texte | 0 | Terminée, En cours, Rejetée, Abandonnée. « Terminee » harmonisé en « Terminée ». |
| delai_traitement_jours | Décimal | 355 | Délai réel en jours. Les délais négatifs (impossibles) sont vidés. |
| montant_paye_fcfa | Entier | 0 | Montant payé (0 pour les services gratuits). |
| tentatives_soumission | Entier | 3 | Nombre d'essais. La valeur 0 (impossible) est vidée. |
| assistance_requise | Texte | 0 | Oui / Non. |
| delai_respecte | Entier | 1 451 | **Calculée.** 1 si démarche terminée dans le délai promis du service, 0 sinon ; vide si la démarche n'est pas terminée ou si le délai est inconnu. |
| flag_avant_lancement | Entier | 0 | **Calculée.** 1 si la démarche est datée avant le lancement du service (14 cas, service SVC07). |
| flag_mois_incomplet | Entier | 0 | **Calculée.** 1 si datée de décembre 2026, mois qui ne compte qu'un jour (7 cas). |
| flag_paiement_absent | Entier | 0 | **Calculée.** 1 si service payant, démarche terminée et montant à 0 (208 cas). |

## fait_tickets
Source : `tickets_assistance.csv` · 1 ligne = 1 ticket d'assistance · clé : `ticket_id` · **1 450 lignes**

| Colonne | Type | Vides | Description et traitement |
|---|---|---|---|
| ticket_id | Texte | 0 | Identifiant unique du ticket. |
| date_ouverture | Date | 0 | Date d'ouverture. Relie à `dim_date`. |
| date_cloture | Date | 227 | Date de clôture (vide pour les tickets en attente). |
| commune_id | Texte | 0 | « COMMUNE_INCONNUE » remplacé par `NR`. Relie à `dim_commune`. |
| service_id | Texte | 0 | Relie à `dim_service`. |
| categorie_ticket | Texte | 0 | 7 catégories. « Connexion » harmonisé en « Problème de connexion ». |
| priorite | Texte | 0 | Critique, Haute, Moyenne, Faible. « Urgente » harmonisé en « Critique ». |
| statut_ticket | Texte | 0 | Résolu, En attente, Escaladé, Fermé sans résolution. |
| delai_resolution_jours | Décimal | 227 | Renommée (s'appelait `delai_resolution_heures`, mais les valeurs sont en jours). Les valeurs −5 sont recalculées : date de clôture − date d'ouverture. |
| canal_reception | Texte | 0 | Email, Formulaire web, Guichet, Téléphone. |
| note_resolution | Décimal | 421 | Note de 1 à 5 donnée par l'usager. |
| flag_cloture_apres_extraction | Entier | 0 | **Calculée.** 1 si la clôture est datée après le 01/12/2026 (38 cas). |

## fait_enquete
Source : `enquete_satisfaction.csv` · 1 ligne = 1 réponse à l'enquête · clé : `reponse_id` · **1 250 lignes**

| Colonne | Type | Vides | Description et traitement |
|---|---|---|---|
| reponse_id | Texte | 0 | Identifiant unique de la réponse. |
| date_reponse | Date | 0 | Relie à `dim_date`. |
| usager_id | Texte | 0 | Identifiant de l'usager. |
| commune_id | Texte | 0 | Vides remplacés par `NR`. Relie à `dim_commune`. |
| service_id | Texte | 0 | Relie à `dim_service`. |
| facilite_utilisation | Entier | 5 | Note de 1 à 5. Les notes hors échelle (0, 7…) sont vidées. |
| satisfaction_globale | Entier | 7 | Note de 1 à 5. Les notes hors échelle sont vidées. |
| recommanderait_service | Texte | 0 | Oui, Non, Ne sait pas. « Incertain » harmonisé en « Ne sait pas ». |
| commentaire_court | Texte | 0 | Commentaire. Vides remplacés par « Sans commentaire ». |
| tranche_age | Texte | 0 | 18-25, 26-35, 36-45, 46-60, Plus de 60. |

## fait_campagnes
Source : `campagnes_sensibilisation.csv` · 1 ligne = 1 campagne dans 1 commune · clé : `campagne_id` · **90 lignes**

| Colonne | Type | Vides | Description et traitement |
|---|---|---|---|
| campagne_id | Texte | 0 | Identifiant unique. |
| date_debut | Date | 0 | Date de début (pas de date de fin). Relie à `dim_date`. |
| commune_id | Texte | 0 | Relie à `dim_commune`. |
| theme | Texte | 0 | 5 thèmes. |
| canal_diffusion | Texte | 0 | Radio, Réseaux sociaux, SMS, Sensibilisation terrain, Télévision. |
| budget_fcfa | Décimal | 3 | Budget en FCFA (3 budgets non renseignés dans la source). |
| personnes_touchees | Entier | 3 | Portée. Les valeurs −100 (code d'absence) sont vidées. |
| interactions | Entier | 0 | Nombre d'interactions. |
| clics_ou_inscriptions | Entier | 0 | Clics **ou** inscriptions : mélangés dans la source. |
| organisateur | Texte | 0 | 4 organisateurs. |

---

## dim_service
Source : `catalogue_services_numeriques.csv` · 1 ligne = 1 service · clé : `service_id` · **12 lignes**

| Colonne | Type | Vides | Description et traitement |
|---|---|---|---|
| service_id | Texte | 0 | Identifiant unique (SVC01 à SVC12). |
| nom_service | Texte | 0 | Nom du service. |
| domaine | Texte | 0 | État civil, Finances, Justice… |
| type_service | Texte | 0 | Document administratif, Paiement, Rendez-vous… |
| delai_cible_jours | Entier | 0 | **Délai promis** à l'usager : 1, 2, 3, 4, 5 ou 7 jours. |
| disponible_mobile | Texte | 0 | Oui / Non. |
| date_lancement | Date | 0 | Date de mise en ligne du service. |
| niveau_priorite | Texte | 0 | Critique, Élevé, Standard. |
| service_payant | Entier | 0 | **Calculée.** 1 pour SVC03, SVC11, SVC12 (services avec un montant payé), 0 sinon. |

## dim_commune
Sources : `referentiel_territorial.csv` + `couverture_connectivite.csv` (fusion sur `commune_id`) · 1 ligne = 1 commune · clé : `commune_id` · **101 lignes** (100 communes + ligne `NR`)

| Colonne | Type | Vides | Description et traitement |
|---|---|---|---|
| commune_id | Texte | 0 | Identifiant unique (COM001 à COM100, plus `NR` = « Non renseignée »). |
| commune, prefecture, region | Texte | 0 | Niveaux géographiques (5 régions). |
| population_estimee | Entier | 1 | Population estimée (vide pour `NR`). |
| taux_urbanisation_pct | Décimal | 1 | Part de population urbaine, en %. |
| couverture_4g_pct | Décimal | 3 | Couverture 4G, en % (2 communes sans mesure + `NR`). |
| couverture_internet_fixe_pct | Décimal | 1 | Couverture internet fixe, en %. |
| debit_median_mbps | Décimal | 3 | Débit médian, en Mb/s. |
| indice_accessibilite_numerique | Décimal | 1 | Indice de 0 à 100. |
| annee_mesure | Entier | 1 | Année de la mesure de connectivité (2024, 2025 ou 2026 selon la commune). |
| flag_indice_zero | Entier | 1 | **Calculée.** 1 si l'indice vaut 0 (COM011, valeur douteuse). |

Colonne retirée : `distance_lome_km`, incohérente (Golfe-1, commune de Lomé, à 487 km).

## dim_structure
Source : `structures_publiques.csv` · 1 ligne = 1 structure publique · clé : `structure_id` · **50 lignes**

| Colonne | Type | Vides | Description et traitement |
|---|---|---|---|
| structure_id | Texte | 0 | Identifiant unique. |
| nom_structure | Texte | 0 | Nom de la structure. |
| type_structure | Texte | 0 | Mairie, Préfecture, Direction régionale, Centre de services. |
| commune_id | Texte | 0 | Commune où se trouve la structure (**non reliée** à `dim_commune`, voir `modelisation.md`). |
| effectif_total | Entier | 0 | Nombre d'agents. |
| postes_numeriques | Entier | 0 | Nombre de postes informatiques. |
| statut | Texte | 0 | Opérationnelle, Partiellement opérationnelle, En travaux. |
| date_mise_service | Date | 0 | Date d'ouverture. |
| flag_postes_sup_effectif | Entier | 0 | **Calculée.** 1 si plus de postes que d'agents (10 structures). |

## dim_date
Table calculée en **DAX** (pas de fichier source) · 1 ligne = 1 jour, du 01/01/2025 au 31/01/2027 · clé : `Date` · **761 lignes** · marquée comme table de dates

| Colonne | Type | Description |
|---|---|---|
| Date | Date | Le jour. |
| annee, mois_num | Entier | Année, numéro du mois. |
| mois | Date | Premier jour du mois (pour les courbes mensuelles). |
| mois_libelle | Texte | Exemple : « janv 25 ». |
| trimestre | Texte | Exemple : « T1 2025 ». |
| trimestre_tri | Entier | Exemple : 20251 ; sert à trier les trimestres dans l'ordre. |
| mois_complet | Entier | 1 pour les mois entiers, 0 à partir de décembre 2026 (1 seul jour de données). |
