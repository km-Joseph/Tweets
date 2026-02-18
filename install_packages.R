# ============================================================
#  install_packages.R
#  Run this ONCE before launching the app.
# ============================================================

pkgs <- c(
  # Shiny framework
  "shiny",
  "shinydashboard",
  "shinyWidgets",

  # Text mining & sentiment
  "tidytext",
  "SnowballC",      # word stemming

  # Data wrangling
  "dplyr",
  "tidyr",
  "stringr",
  "purrr",
  "lubridate",

  # Visualisation
  "ggplot2",
  "plotly",
  "wordcloud2",
  "scales",

  # Tables
  "DT",

  # Twitter API (optional — only needed for live data)
  "rtweet"
)

# Install any that are missing
missing <- pkgs[!pkgs %in% installed.packages()[, "Package"]]
if (length(missing) > 0) {
  message("Installing: ", paste(missing, collapse = ", "))
  install.packages(missing, repos = "https://cran.rstudio.com/")
} else {
  message("All packages already installed.")
}

# Check tidytext lexicons are downloadable
if (!requireNamespace("textdata", quietly = TRUE)) {
  install.packages("textdata")
}
library(tidytext)
# Download lexicons (run interactively the first time if prompted)
tryCatch(get_sentiments("bing"), error = function(e) message("Bing lexicon not found — run: tidytext::get_sentiments('bing')"))
tryCatch(get_sentiments("nrc"),  error = function(e) message("NRC lexicon not found — run: tidytext::get_sentiments('nrc')"))

message("Done! Launch the app with: shiny::runApp('tweet_sentiment/')")
