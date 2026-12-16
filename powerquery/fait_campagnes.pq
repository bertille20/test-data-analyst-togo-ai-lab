let
  Source = Csv.Document(File.Contents("C:\Users\HP.DESKTOP-9G7TK8H\Downloads\Test_pratique_Data_Analyst_2026\Test_pratique_Data_Analyst_2026\datasets\campagnes_sensibilisation.csv"), [Delimiter = ";", Columns = 10, Encoding = 65001, QuoteStyle = QuoteStyle.None]),
  #"En-têtes promus" = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
  #"Type de colonne changé" = Table.TransformColumnTypes(#"En-têtes promus", {{"campagne_id", type text}, {"date_debut", type date}, {"commune_id", type text}, {"theme", type text}, {"canal_diffusion", type text}, {"budget_fcfa", type text}, {"personnes_touchees", Int64.Type}, {"interactions", Int64.Type}, {"clics_ou_inscriptions", Int64.Type}, {"organisateur", type text}}, "fr"),
  #"Typer les colonnes" = Table.TransformColumnTypes(#"Type de colonne changé", {{"budget_fcfa", type number}}, "en-US"),
  #"Vider les portées à -100" = Table.TransformColumns(#"Typer les colonnes", {{"personnes_touchees", each if _ <> null and _ < 0 then null else _, Int64.Type}})
in
  #"Vider les portées à -100"
