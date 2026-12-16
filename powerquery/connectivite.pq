let
  Source = Csv.Document(File.Contents("C:\Users\HP.DESKTOP-9G7TK8H\Downloads\Test_pratique_Data_Analyst_2026\Test_pratique_Data_Analyst_2026\datasets\couverture_connectivite.csv"), [Delimiter = ";", Columns = 6, Encoding = 65001, QuoteStyle = QuoteStyle.None]),
  #"En-têtes promus" = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
  #"Type de colonne changé avec les paramètres régionaux" = Table.TransformColumnTypes(#"En-têtes promus", {{"couverture_4g_pct", type number}, {"commune_id", type text}, {"couverture_internet_fixe_pct", type text}, {"debit_median_mbps", type text}, {"indice_accessibilite_numerique", type text}, {"annee_mesure", Int64.Type}}, "en-US"),
  #"Type de colonne changé avec les paramètres régionaux 1" = Table.TransformColumnTypes(#"Type de colonne changé avec les paramètres régionaux", {{"couverture_internet_fixe_pct", type number}, {"debit_median_mbps", type number}, {"indice_accessibilite_numerique", type number}}, "en-US")
in
  #"Type de colonne changé avec les paramètres régionaux 1"
