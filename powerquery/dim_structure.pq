let
  Source = Csv.Document(File.Contents("C:\Users\HP.DESKTOP-9G7TK8H\Downloads\Test_pratique_Data_Analyst_2026\Test_pratique_Data_Analyst_2026\datasets\structures_publiques.csv"), [Delimiter = ";", Columns = 8, Encoding = 65001, QuoteStyle = QuoteStyle.None]),
  #"En-têtes promus" = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
  #"Type de colonne changé" = Table.TransformColumnTypes(#"En-têtes promus", {{"structure_id", type text}, {"nom_structure", type text}, {"type_structure", type text}, {"commune_id", type text}, {"effectif_total", Int64.Type}, {"postes_numeriques", Int64.Type}, {"statut", type text}, {"date_mise_service", type date}}, "fr"),
  #"Colonne personnalisée ajoutée" = Table.AddColumn(#"Type de colonne changé", "flag_postes_sup_effectif", each if [postes_numeriques] > [effectif_total] then 1 else 0),
  #"Type de colonne changé 1" = Table.TransformColumnTypes(#"Colonne personnalisée ajoutée", {{"flag_postes_sup_effectif", Int64.Type}})
in
  #"Type de colonne changé 1"
