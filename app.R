library(shiny)
library(tidyverse)
library(sunburstR)
library(DT)
library(networkD3)

# =====================
# 数据读取 & 预处理
# =====================

# 微生物代谢物数据（旭日图 + 微生物搜索）
df <- read_csv("for_sunburst_microbial_metabolite_match.csv")
df <- df %>%
  mutate(has_any_metabolite = if_else(
    rowSums(!is.na(select(., starts_with("Metabolite")))) > 0, TRUE, FALSE))

df_long <- df %>%
  pivot_longer(cols = starts_with("Metabolite"),
               names_to = "Metabolite_Col",
               values_to = "Metabolite") %>%
  filter(!(is.na(Metabolite) & has_any_metabolite)) %>%
  mutate(
    Metabolite = ifelse(is.na(Metabolite), "No_Metabolite", Metabolite),
    Metabolite = gsub("-", "_", Metabolite)
  )

df_path <- df_long %>%
  unite("Path", Phylum, Class, Order, Family, Genus, Metabolite,
        sep = "-", na.rm = FALSE) %>%
  mutate(Path = gsub("-NA", "", Path))

path_counts <- df_path %>%
  group_by(Path) %>%
  summarise(Count = n())

s2b <- sund2b(path_counts)

# 微生物搜索数据
micro_df <- read.csv("for_searching_merged_microbial_taxonomy_with_metabolites.csv")
micro_df <- micro_df %>%
  mutate(across(Phylum:Family, ~ ifelse(. == "", "Unclassified", .))) %>%
  mutate(across(starts_with("Metabolite"), ~ifelse(. == "", "NA", .))) %>%
  mutate(
    Metabolites = ifelse(
      rowSums(pick(starts_with("Metabolite")) == "NA") == ncol(pick(starts_with("Metabolite"))),
      "No metabolites",
      pick(starts_with("Metabolite")) %>%
        unite(temp_col, everything(), sep = ",") %>%
        pull(temp_col) %>%
        str_replace_all("NA", "") %>%
        str_replace_all(",+", ",") %>%
        str_replace_all("^,+|,+$", "")
    )
  )

metabolite_map <- micro_df %>%
  unnest(Metabolites) %>%
  filter(Metabolites != "No metabolites") %>%
  group_by(Metabolites) %>%
  summarise(Microbes = list(unique(Genus)), .groups = "drop")

microbe_map <- micro_df %>%
  group_by(Genus) %>%
  summarise(Metabolites = list(unique(unlist(Metabolites))), .groups = "drop")

# 基因功能与疾病表
gene_df <- read.csv("gene_search_table.csv", encoding = "UTF-8")[1:3]
colnames(gene_df) <- c("Gene", "Function", "Disease")

# =====================
# UI
# =====================

ui <- fluidPage(
  titlePanel("Multi-omic Explorer"),
  sidebarLayout(
    sidebarPanel(
      textInput("metabolite_search", "Search metabolite:", placeholder = "e.g. Phosphatidylserine"),
      textInput("microbe_search", "Search microbe genus:", placeholder = "e.g. Prevotella"),
      textInput("gene_search", "Search gene:", placeholder = "e.g. PNPLA3")
    ),
    mainPanel(
      tabsetPanel(
        tabPanel("Search results", DTOutput("search_results")),
        tabPanel("Genomic Sankey", sankeyNetworkOutput("sankey")),
        tabPanel("Microbiomic Hierarchy", sund2bOutput("s2b"))
      )
    )
  )
)

# =====================
# Server
# =====================

server <- function(input, output, session) {
  
  # Microbiome + Metabolite Sunburst
  output$s2b <- renderSund2b({
    add_shiny(s2b)
  })
  
  # Gene Sankey 图（静态）
  output$sankey <- renderSankeyNetwork({
    links <- read.csv("gene_summaries.csv")
    nodes <- data.frame(name = unique(c(as.character(links$source), as.character(links$target))))
    links$IDsource <- match(links$source, nodes$name) - 1
    links$IDtarget <- match(links$target, nodes$name) - 1
    
    nodes$group <- "a"
    links$group <- "links"
    
    my_color <- 'd3.scaleOrdinal()
      .domain(["a","links"]).range(["#69b3a2", "#D6EFF4"])'
    
    sankeyNetwork(
      Links = links, Nodes = nodes,
      Source = "IDsource", Target = "IDtarget",
      Value = "value", NodeID = "name",
      LinkGroup = "group", NodeGroup = "group",
      colourScale = my_color, sinksRight = FALSE
    )
  })
  
  # 统一搜索（代谢物、微生物、基因）
  search_results <- reactive({
    req(input$metabolite_search != "" | input$microbe_search != "" | input$gene_search != "")
    
    if (input$metabolite_search != "") {
      return(metabolite_map %>%
               filter(str_detect(Metabolites, regex(input$metabolite_search, ignore_case = TRUE))) %>%
               mutate(Type = 'Metabolite') %>%
               rename(Query = Metabolites, Matches = Microbes))
    }
    
    if (input$microbe_search != "") {
      return(microbe_map %>%
               filter(str_detect(Genus, regex(input$microbe_search, ignore_case = TRUE))) %>%
               mutate(Type = "Microbe") %>%
               rename(Query = Genus, Matches = Metabolites))
    }
    
    if (input$gene_search != "") {
      return(gene_df %>%
               filter(str_detect(Gene, regex(input$gene_search, ignore_case = TRUE))) %>%
               mutate(Type = "Gene") %>%
               rename(Query = Gene, Function = Function, Matches = Disease))
    }
    
    return(NULL)
  })
  
  output$search_results <- renderDT({
    df <- search_results()
    if (is.null(df)) return(NULL)
    
    df %>%
      mutate(Matches = map_chr(Matches, ~ paste(.x, collapse = ", "))) %>%
      datatable(options = list(pageLength = 10), rownames = FALSE)
  })
}

shinyApp(ui, server)
