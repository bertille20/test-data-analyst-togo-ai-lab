let
  Source = Csv.Document(File.Contents("C:\Users\HP.DESKTOP-9G7TK8H\Downloads\Test_pratique_Data_Analyst_2026\Test_pratique_Data_Analyst_2026\datasets\referentiel_territorial.csv"), [Delimiter = ";", Columns = 7, Encoding = 65001, QuoteStyle = QuoteStyle.None]),
  #"En-têtes promus" = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
  #"Typer les colonnes" = Table.TransformColumnTypes(#"En-têtes promus", {{"taux_urbanisation_pct", type number}, {"commune_id", type text}, {"commune", type text}, {"prefecture", type text}, {"region", type text}, {"population_estimee", Int64.Type}, {"distance_lome_km", type number}}, "en-US"),
  #"Requêtes fusionnées" = Table.NestedJoin(#"Typer les colonnes", {"commune_id"}, connectivite, {"commune_id"}, "connectivite", JoinKind.LeftOuter),
  #"Fusionner avec connectivite" = Table.ExpandTableColumn(#"Requêtes fusionnées", "connectivite", {"couverture_4g_pct", "couverture_internet_fixe_pct", "debit_median_mbps", "indice_accessibilite_numerique", "annee_mesure"}, {"couverture_4g_pct", "couverture_internet_fixe_pct", "debit_median_mbps", "indice_accessibilite_numerique", "annee_mesure"}),
  #"Retirer distance lome km" = Table.RemoveColumns(#"Fusionner avec connectivite", {"distance_lome_km"}),
  #"Ajouter flag_indice_zero" = Table.TransformColumnTypes(Table.AddColumn(#"Retirer distance lome km", "flag_indice_zero", each if [indice_accessibilite_numerique] = 0 then 1 else 0), {{"flag_indice_zero", Int64.Type}}),
  #"Ajouter la ligne NR" = Table.Combine({#"Ajouter flag_indice_zero", #table({"commune_id", "commune", "prefecture", "region"}, {{"NR", "Non renseignée", "Non renseignée", "Non renseignée"}})}) 
in
  #"Ajouter la ligne NR"
