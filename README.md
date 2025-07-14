# Multi-Omic MASLD Shiny App

This Shiny application provides an interactive platform for exploring genomic functions, microbial taxa, and associated metabolites relevant to Metabolic dysfunction-associated steatotic liver disease (MASLD). The interface allows searching, visualization, and interaction across multiple omics data layers.

## Features
- **Genomic Sankey Diagram**  
  Visualize genes, their functional categories, and related diseases in a flow-like structure.

- **Microbial Metabolite Search**  
  Search for microbial genera or metabolites to discover their interrelations.

- **Sunburst Visualization**  
  Hierarchical visualization of microbial taxonomy and their associated metabolites.



## File Structure

```
Multiomic_MASLD/
├── app.R                                      # Main Shiny application file
├── for_sunburst_microbial_metabolite_match.csv  # Input for sunburst hierarchy
├── for_searching_merged_microbial_taxonomy_with_metabolites.csv  # Searchable microbe-metabolite data
├── gene_summaries.csv                         # Gene-function-disease Sankey data
├── gene_search_table.csv                      # Gene annotation for search
├── README.md                                  # This documentation file
```

## Deployment

The application is deployed on [shinyapps.io](https://rv6lu0-aonan-xing.shinyapps.io/multiomic_masld/)

To deploy locally:

```R
# Optional: set working directory
setwd("path/to/Multiomic_MASLD")

# Deploy to shinyapps.io
library(rsconnect)
rsconnect::deployApp()
```

## Citation

If you use this app or its components in your research, please cite the corresponding manuscript (under preparation).

## Contact

For questions or feedback, please contact: Aonan Xing
Affiliation: Southern University of Science and Technology
Email: 12211055@mail.sustech.edu.cn