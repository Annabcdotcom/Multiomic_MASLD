import pandas as pd
import plotly.express as px

# Read the orignal file
df = pd.read_csv("for_sunburst_microbial_metabolite_match.csv")

# Set column names
id_cols = ['Phylum', 'Class', 'Order', 'Family', 'Genus']

# Set metabolite columns
metabolite_cols = [c for c in df.columns if c.startswith("Metabolite")]

# Convert wide format (Metabolite1..N) into long format (one metabolite per row)
df_long = df.melt(
    id_vars=id_cols, value_vars=metabolite_cols,
    var_name="Metabolite_Col", value_name="Metabolite"
)

# Clean empty strings and NaN values
df_long['Metabolite'] = df_long['Metabolite'].astype(str).str.strip()
df_long = df_long[df_long['Metabolite'].notna() & (df_long['Metabolite'] != 'nan') & (df_long['Metabolite'] != '')]

# Identify strains that already have no metabolite
all_strains = df[id_cols].drop_duplicates()
strains_with_metabolite = df_long[id_cols].drop_duplicates()

df_no_metabolite = all_strains.merge(
    strains_with_metabolite,
    on=id_cols, how="left", indicator=True
).query("_merge == 'left_only'")[id_cols]

df_no_metabolite['Metabolite'] = "No_metabolite"

# concatenate
final_df = pd.concat([df_long[id_cols + ['Metabolite']], df_no_metabolite], ignore_index=True)

# export
final_df.to_csv("cleaned_for_sunburst_with_no_metabolite.csv", index=False)

# read the new long dataframe
df_long = pd.read_csv("cleaned_for_sunburst_with_no_metabolite.csv")
id_cols = ['Phylum', 'Class', 'Order', 'Family', 'Genus']
df_long[id_cols] = df_long[id_cols].fillna("Unclassified")

# draw sunburst plot
fig = px.sunburst(
    df_long,
    path=['Phylum', 'Class', 'Order', 'Family', 'Genus', 'Metabolite'],
    color='Phylum',
    color_discrete_sequence=px.colors.qualitative.Pastel,
    width=1200, height=900
)
fig.update_layout(margin=dict(t=40, l=0, r=0, b=0), font_size=14)
fig.show()

# export
fig.write_html("microbial_taxonomy_sunburst.html")
fig.write_image("microbial_taxonomy_sunburst.pdf", width=1200, height=900, scale=2)
print("旭日图PDF已生成：microbial_taxonomy_sunburst.pdf")
