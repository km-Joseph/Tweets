# ============================================================
#  global.R — loaded once at startup (shared across sessions)
# ============================================================

# ---- Package loading ----
suppressPackageStartupMessages({
  library(shiny)
  library(shinydashboard)
  library(shinyWidgets)
  library(tidytext)
  library(dplyr)
  library(ggplot2)
  library(wordcloud2)
  library(stringr)
  library(tidyr)
  library(DT)
  library(plotly)
  library(scales)
  library(lubridate)
  library(purrr)
  library(SnowballC)   # word stemming (optional)
})

# ---- Colour palette ----
COLORS <- list(
  bg        = "#0d0d0d",
  surface   = "#161616",
  surface2  = "#1e1e1e",
  border    = "#2a2a2a",
  accent    = "#00e5ff",
  positive  = "#00e5ff",
  negative  = "#ff4757",
  neutral   = "#888888",
  text      = "#dddddd",
  muted     = "#888888"
)

SENTIMENT_COLORS <- c(
  "Positive" = "#00e5ff",
  "Negative" = "#ff4757",
  "Neutral"  = "#888888"
)

# ---- Demo dataset (20 tweets) ----
demo_tweets <- tibble(
  created_at = seq(as.POSIXct("2024-01-01 08:00:00"),
                   by = "30 mins", length.out = 20),
  text = c(
    "This is absolutely amazing content, I love it so much!",
    "Terrible and disgusting, I hate this completely",
    "Pretty good overall, enjoyed watching this a lot",
    "Not bad, could be better but acceptable I guess",
    "Absolutely fantastic performance, incredibly well done wow",
    "This is the worst thing I have ever seen in my life",
    "Neutral and informative, nothing special here",
    "Really disappointing, expected so much more from this",
    "Superb quality, totally worth it, will definitely come back",
    "Awful experience, never doing this again ever",
    "Good job on this one, really liked the style and effort",
    "Boring and repetitive, completely wasted my time today",
    "Outstanding production value, absolutely top notch quality",
    "Very bad very low quality content not worth watching",
    "Decent enough, enjoyed parts of it at least",
    "Horrible experience, the worst I have ever seen",
    "Loved every single moment, highly recommend to everyone",
    "Not great not terrible just very mediocre overall",
    "Best thing I have watched all week without a doubt",
    "Complete garbage, zero stars from me, do not recommend"
  )
)

# ---- Sentiment analysis helpers ----

#' Tokenize tweets and join Bing sentiment lexicon
#' @param df data frame with 'text' column and optional 'created_at'
compute_sentiment <- function(df) {
  df_scored <- df %>%
    mutate(tweet_id = row_number()) %>%
    unnest_tokens(word, text, drop = FALSE) %>%
    anti_join(stop_words, by = "word") %>%
    inner_join(get_sentiments("bing"), by = "word") %>%
    count(tweet_id, sentiment) %>%
    pivot_wider(names_from = sentiment, values_from = n, values_fill = 0) %>%
    mutate(
      positive = if ("positive" %in% names(.)) positive else 0L,
      negative = if ("negative" %in% names(.)) negative else 0L,
      score    = positive - negative,
      label    = case_when(
        score > 0  ~ "Positive",
        score < 0  ~ "Negative",
        TRUE       ~ "Neutral"
      )
    )

  df %>%
    mutate(tweet_id = row_number()) %>%
    left_join(df_scored, by = "tweet_id") %>%
    mutate(
      positive = replace_na(positive, 0L),
      negative = replace_na(negative, 0L),
      score    = replace_na(score, 0L),
      label    = replace_na(label, "Neutral")
    )
}

#' Word frequency table with sentiment labels
#' @param df data frame with 'text' column
#' @param sentiment_filter "all", "positive", or "negative"
word_frequencies <- function(df, sentiment_filter = "all") {
  wf <- df %>%
    unnest_tokens(word, text) %>%
    anti_join(stop_words, by = "word") %>%
    filter(!str_detect(word, "^\\d+$")) %>%
    inner_join(get_sentiments("bing"), by = "word")

  if (sentiment_filter != "all") {
    wf <- wf %>% filter(sentiment == sentiment_filter)
  }

  wf %>% count(word, sentiment, sort = TRUE)
}

#' NRC emotion breakdown
#' @param df data frame with 'text' column
emotion_breakdown <- function(df) {
  df %>%
    unnest_tokens(word, text) %>%
    anti_join(stop_words, by = "word") %>%
    inner_join(get_sentiments("nrc"), by = "word") %>%
    filter(!sentiment %in% c("positive", "negative")) %>%
    count(sentiment, sort = TRUE) %>%
    rename(emotion = sentiment, count = n)
}

#' Minimal ggplot2 dark theme
theme_dark_minimal <- function(base_size = 12) {
  theme_minimal(base_size = base_size) +
    theme(
      plot.background    = element_rect(fill = COLORS$surface, color = NA),
      panel.background   = element_rect(fill = COLORS$surface, color = NA),
      panel.grid.major   = element_line(color = "#222222", linewidth = 0.4),
      panel.grid.minor   = element_blank(),
      axis.text          = element_text(color = COLORS$muted, size = 10),
      axis.title         = element_text(color = COLORS$muted, size = 11),
      plot.title         = element_text(color = COLORS$text,  size = 13,
                                        face = "bold", margin = margin(b = 8)),
      plot.subtitle      = element_text(color = COLORS$muted, size = 10),
      legend.background  = element_rect(fill = COLORS$surface, color = NA),
      legend.text        = element_text(color = COLORS$muted),
      legend.title       = element_text(color = COLORS$muted),
      strip.text         = element_text(color = COLORS$text),
      strip.background   = element_rect(fill = COLORS$surface2, color = NA)
    )
}
