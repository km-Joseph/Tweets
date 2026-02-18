# Tweet Sentiment Analysis — Shiny App

A full-featured, dark-themed interactive Shiny dashboard for analysing the sentiment of tweets.

---

## Project Structure

```
tweet_sentiment/
├── global.R              # Packages, helpers, demo data (loaded once at startup)
├── ui.R                  # Dashboard layout, CSS, all tab UIs
├── server.R              # All reactive logic and plot rendering
├── install_packages.R    # Run once to install dependencies
├── fetch_tweets.R        # Optional: pull live tweets from Twitter/X API
└── data/
    └── sample_tweets.csv # 20-row demo dataset
```

---

## Quick Start

### 1. Install dependencies (once)

```r
source("install_packages.R")
```

### 2. Launch the app

```r
shiny::runApp("tweet_sentiment/")
```

The app loads with 20 demo tweets automatically.

---

## Tabs

| Tab | Description |
|-----|-------------|
| **Overview** | KPI cards, sentiment bar chart, score histogram, timeline scatter |
| **Sentiment** | Pos/neg scatter, violin plots, donut chart, cumulative score |
| **Words** | Interactive word cloud, top-N bar chart, pos vs neg comparison |
| **Emotions** | NRC emotion radar chart, emotion bar chart, per-tweet emotion table |
| **Tweet Explorer** | Filterable, sortable table of all tweets with scores |
| **API Guide** | Step-by-step guide to getting Twitter API keys |

---

## Using Your Own Data

### Option A — Upload CSV

Your CSV needs a `text` column (required) and optionally a `created_at` column:

```
text,created_at
"Amazing content!",2024-01-01 08:00:00
"Terrible quality.",2024-01-01 09:00:00
```

Upload via the sidebar file picker, set your keyword filter, then click **Run Analysis**.

### Option B — Fetch live tweets

1. Edit `fetch_tweets.R` — paste your Bearer Token and set your keyword
2. Run: `source("fetch_tweets.R")`
3. Upload `data/tweets_live.csv` in the app

---

## Sentiment Methods

| Lexicon | Used for |
|---------|----------|
| **Bing** (Liu et al.) | Binary positive/negative word scoring |
| **NRC** (Mohammad & Turney) | 8 emotion categories (joy, anger, fear, etc.) |

Score formula:
```
score = (positive word count) − (negative word count)
label = "Positive" if score > 0, "Negative" if score < 0, else "Neutral"
```

---

## Twitter/X API Tiers

| Tier | Price | Read cap/mo | Notes |
|------|-------|-------------|-------|
| Free | $0 | ~1,500 | Very limited reads |
| Basic | $100 | 10,000 | Good for small projects |
| Pro | $5,000 | 1,000,000 | Research scale |

**Free alternative:** Download pre-collected tweet datasets from Kaggle or Hugging Face and upload them directly.

---

## Dependencies

```r
shiny, shinydashboard, shinyWidgets,
tidytext, SnowballC,
dplyr, tidyr, stringr, purrr, lubridate,
ggplot2, plotly, wordcloud2, scales,
DT, rtweet (optional)
```
