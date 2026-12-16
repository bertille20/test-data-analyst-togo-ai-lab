let
  Source = Csv.Document(File.Contents("C:\Users\HP.DESKTOP-9G7TK8H\Downloads\Test_pratique_Data_Analyst_2026\Test_pratique_Data_Analyst_2026\datasets\catalogue_services_numeriques.csv"), [Delimiter = ";", Columns = 8, Encoding = 65001, QuoteStyle = QuoteStyle.None]),
  #"En-têtes promus" = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
  #"Type de colonne changé" = Table.TransformColumnTypes(#"En-têtes promus", {{"service_id", type text}, {"nom_service", type text}, {"domaine", type text}, {"type_service", type text}, {"delai_cible_jours", Int64.Type}, {"disponible_mobile", type text}, {"date_lancement", type date}, {"niveau_priorite", type text}}, "fr"),
  #"Ajouter service_payant" = Table.TransformColumnTypes(Table.AddColumn(#"Type de colonne changé", "service_payant", each if List.Contains({"SVC03", "SVC11", "SVC12"}, [service_id]) then 1 else 0), {{"service_payant", Int64.Type}})
in
  #"Ajouter service_payant"
