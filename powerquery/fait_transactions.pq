let
  Source = Csv.Document(File.Contents("C:\Users\HP.DESKTOP-9G7TK8H\Downloads\Test_pratique_Data_Analyst_2026\Test_pratique_Data_Analyst_2026\datasets\transactions_usagers.csv"), [Delimiter = ";", Columns = 12, Encoding = 65001, QuoteStyle = QuoteStyle.None]),
  #"En-têtes promus" = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
  #"Type de colonne changé" = Table.TransformColumnTypes(#"En-têtes promus", {{"date_soumission", type date}, {"transaction_id", type text}, {"usager_id", type text}, {"service_id", type text}, {"commune_id", type text}, {"structure_id", type text}, {"canal", type text}, {"statut_transaction", type text}, {"delai_traitement_jours", type text}, {"montant_paye_fcfa", Int64.Type}, {"tentatives_soumission", Int64.Type}, {"assistance_requise", type text}}),
  #"Typer les colonnes" = Table.TransformColumnTypes(#"Type de colonne changé", {{"delai_traitement_jours", type number}}, "en-US"),
  #"Supprimer les doublons exacts" = Table.Distinct(#"Typer les colonnes", {"transaction_id", "date_soumission", "usager_id", "service_id", "commune_id", "structure_id", "canal", "statut_transaction", "delai_traitement_jours", "montant_paye_fcfa", "tentatives_soumission", "assistance_requise"}),
  #"Trier pour garder la version complète" = Table.Buffer(Table.Sort(#"Supprimer les doublons exacts", {{"transaction_id", Order.Ascending}, {"commune_id", Order.Descending}})),
  #"Supprimer le doublon métier TX00847" = Table.Distinct(#"Trier pour garder la version complète", {"transaction_id"}),
  #"Harmoniser canal web" = Table.ReplaceValue(#"Supprimer le doublon métier TX00847", "web", "Web", Replacer.ReplaceText, {"canal"}),
  #"Harmoniser statut Terminee" = Table.ReplaceValue(#"Harmoniser canal web", "Terminee", "Terminée", Replacer.ReplaceText, {"statut_transaction"}),
  #"Vider délais négatifs et tentatives à 0" = Table.TransformColumns(#"Harmoniser statut Terminee", {{"delai_traitement_jours", each if _ <> null and _ < 0 then null else _, type nullable number}, {"tentatives_soumission", each if _ = 0 then null else _, Int64.Type}}),
  #"Commune vide en NR" = Table.TransformColumns(#"Vider délais négatifs et tentatives à 0", {{"commune_id", each if _ = null or _ = "" then "NR" else _, type text}}),
  #"Fusionner avec dim_service" = Table.NestedJoin(#"Commune vide en NR", {"service_id"}, dim_service, {"service_id"}, "dim_service", JoinKind.LeftOuter),
  #"Développer délai promis et lancement" = Table.ExpandTableColumn(#"Fusionner avec dim_service", "dim_service", {"delai_cible_jours", "date_lancement", "service_payant"}),
  #"Ajouter delai_respecte" = Table.AddColumn(#"Développer délai promis et lancement", "delai_respecte", each if [statut_transaction] = "Terminée" and [delai_traitement_jours] <> null then (if [delai_traitement_jours] <= [delai_cible_jours] then 1 else 0) else null, Int64.Type),
  #"Ajouter flag_avant_lancement" = Table.AddColumn(#"Ajouter delai_respecte", "flag_avant_lancement", each if [date_soumission] < [date_lancement] then 1 else 0, Int64.Type),
  #"Ajouter flag_mois_incomplet" = Table.AddColumn(#"Ajouter flag_avant_lancement", "flag_mois_incomplet", each if [date_soumission] >= #date(2026, 12, 1) then 1 else 0, Int64.Type),
  #"Ajouter flag_paiement_absent" = Table.AddColumn(#"Ajouter flag_mois_incomplet", "flag_paiement_absent", each if [service_payant] = 1 and [statut_transaction] = "Terminée" and [montant_paye_fcfa] = 0 then 1 else 0, Int64.Type),
  #"Retirer les colonnes de calcul" = Table.RemoveColumns(#"Ajouter flag_paiement_absent", {"delai_cible_jours", "date_lancement", "service_payant"})
in
  #"Retirer les colonnes de calcul"
