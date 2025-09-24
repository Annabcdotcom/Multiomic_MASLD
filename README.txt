# Microbial Taxonomy Sunburst Plot

This project generates a sunburst plot for pediatric MASLD related microbes and metabolites, showing the metabolites from certain microbes.

## Features
- Convert wide-format table into long format.
- Visualize the taxonomy–metabolite hierarchy using Plotly's **sunburst plot**.
- Export results as interactive **HTML** and high-resolution **PDF**.

## File Structure
NAFLD-sunburst/
├── README.md # Project documentation
├── requirements.txt # Python dependencies
├── sunburst_plot.py # Main script to generate the plot
├── for_sunburst_raw.csv # Example input (wide format)
└── cleaned_for_sunburst.csv # Processed input (long format)

## Usage
1. Install dependencies:
   ```bash
   pip install -r requirements.txt

2. Run the script to generate the plot:
   python sunburst_plot.py

3. Outputs:
   microbial_taxonomy_sunburst.html → interactive plot
   microbial_taxonomy_sunburst.pdf → high-resolution PDF
