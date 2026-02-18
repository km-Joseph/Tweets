# ============================================================
#  fetch_tweets.R
#  Helper script to pull tweets from the Twitter/X API v2
#  using the rtweet package and save them as a CSV for use
#  in the sentiment analysis Shiny app.
# ============================================================

library(rtweet)
library(dplyr)

# ─── CONFIGURATION ────────────────────────────────────────
BEARER_TOKEN <- "YOUR_BEARER_TOKEN_HERE"   # Paste your token here
SEARCH_QUERY <- "porn"                     # Keyword to search
N_TWEETS     <- 1000                       # Max tweets to retrieve
LANGUAGE     <- "en"                       # Tweet language filter
OUTPUT_FILE  <- "data/tweets_live.csv"     # Where to save results
# ──────────────────────────────────────────────────────────

# ---- Authenticate ----
auth <- rtweet_app(bearer_token = BEARER_TOKEN)

# ---- Search tweets ----
message("Searching Twitter for: ", SEARCH_QUERY)

tweets <- search_tweets(
  q           = SEARCH_QUERY,
  n           = N_TWEETS,
  lang        = LANGUAGE,
  include_rts = FALSE,
  token       = auth
)

if (nrow(tweets) == 0) {
  stop("No tweets returned. Check your Bearer Token and query.")
}

message("Fetched ", nrow(tweets), " tweets.")

# ---- Prepare for app ----
# The app requires a 'text' column; 'created_at' is optional but enables timeline plot
output_df <- tweets %>%
  select(text, created_at) %>%
  # Clean text: remove URLs, mentions, extra whitespace
  mutate(
    text = gsub("https?://\\S+", "", text),          # remove URLs
    text = gsub("@\\w+", "", text),                   # remove @mentions
    text = gsub("#\\w+", "", text),                   # remove hashtags
    text = gsub("\\s+", " ", text),                   # collapse whitespace
    text = trimws(text)
  ) %>%
  filter(nchar(text) > 10)  # drop near-empty tweets

message("Saving ", nrow(output_df), " cleaned tweets to: ", OUTPUT_FILE)
write.csv(output_df, OUTPUT_FILE, row.names = FALSE)
message("Done! Upload '", OUTPUT_FILE, "' in the app sidebar.")
