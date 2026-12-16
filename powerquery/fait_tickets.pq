let
  Source = Csv.Document(File.Contents("C:\Users\HP.DESKTOP-9G7TK8H\Downloads\Test_pratique_Data_Analyst_2026\Test_pratique_Data_Analyst_2026\datasets\tickets_assistance.csv"), [Delimiter = ";", Columns = 11, Encoding = 65001, QuoteStyle = QuoteStyle.None]),
  #"En-têtes promus" = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
  #"Type de colonne changé" = Table.TransformColumnTypes(#"En-têtes promus", {{"date_ouverture", type date}, {"ticket_id", type text}, {"date_cloture", type date}, {"commune_id", type text}, {"service_id", type text}, {"categorie_ticket", type text}, {"priorite", type text}, {"statut_ticket", type text}, {"delai_resolution_heures", type text}, {"canal_reception", type text}, {"note_resolution", type text}}),
  #"Typer les colonnes" = Table.TransformColumnTypes(#"Type de colonne changé", {{"note_resolution", type number}, {"delai_resolution_heures", type number}}, "en-US"),
  #"Harmoniser catégorie Connexion" = Table.ReplaceValue(#"Typer les colonnes", "Connexion", "Problème de connexion", Replacer.ReplaceValue, {"categorie_ticket"}),
  #"Harmoniser priorité Urgente" = Table.ReplaceValue(#"Harmoniser catégorie Connexion", "Urgente", "Critique", Replacer.ReplaceValue, {"priorite"}),
  #"Commune inconnue en NR" = Table.ReplaceValue(#"Harmoniser priorité Urgente", "COMMUNE_INCONNUE", "NR", Replacer.ReplaceValue, {"commune_id"}),
  #"Renommer le délai en jours" = Table.RenameColumns(#"Commune inconnue en NR", {{"delai_resolution_heures", "delai_resolution_jours"}}),
  #"Recalculer les délais à -5" = Table.ReplaceValue(#"Renommer le délai en jours", each [delai_resolution_jours], each if [delai_resolution_jours] <> null and [delai_resolution_jours] < 0 then Duration.Days([date_cloture] - [date_ouverture]) else [delai_resolution_jours], Replacer.ReplaceValue, {"delai_resolution_jours"}),
  #"Ajouter flag_cloture_apres_extraction" = Table.AddColumn(#"Recalculer les délais à -5", "flag_cloture_apres_extraction", each if [date_cloture] <> null and [date_cloture] > #date(2026, 12, 1) then 1 else 0, Int64.Type),
  #"Retyper le délai" = Table.TransformColumnTypes(#"Ajouter flag_cloture_apres_extraction", {{"delai_resolution_jours", type number}})
in
  #"Retyper le délai"
