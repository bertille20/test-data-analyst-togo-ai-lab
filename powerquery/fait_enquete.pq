let
  Source = Csv.Document(File.Contents("C:\Users\HP.DESKTOP-9G7TK8H\Downloads\Test_pratique_Data_Analyst_2026\Test_pratique_Data_Analyst_2026\datasets\enquete_satisfaction.csv"), [Delimiter = ";", Columns = 10, Encoding = 65001, QuoteStyle = QuoteStyle.None]),
  #"En-têtes promus" = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
  #"Typer les colonnes" = Table.TransformColumnTypes(#"En-têtes promus", {{"reponse_id", type text}, {"date_reponse", type date}, {"usager_id", type text}, {"commune_id", type text}, {"service_id", type text}, {"facilite_utilisation", Int64.Type}, {"satisfaction_globale", Int64.Type}, {"recommanderait_service", type text}, {"commentaire_court", type text}, {"tranche_age", type text}}, "fr"),
  #"Vider les notes hors échelle" = Table.TransformColumns(#"Typer les colonnes", {{"facilite_utilisation", each if _ <> null and (_ < 1 or _ > 5) then null else _, Int64.Type}, {"satisfaction_globale", each if _ <> null and (_ < 1 or _ > 5) then null else _, Int64.Type}}),
  #"Harmoniser Incertain" = Table.ReplaceValue(#"Vider les notes hors échelle", "Incertain", "Ne sait pas", Replacer.ReplaceValue, {"recommanderait_service"}),
  #"Commune et commentaire vides" = Table.TransformColumns(#"Harmoniser Incertain", {{"commune_id", each if _ = null or _ = "" then "NR" else _, type text}, {"commentaire_court", each if _ = null or _ = "" then "Sans commentaire" else _, type text}})
in
  #"Commune et commentaire vides"
