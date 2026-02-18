# ============================================================
#  server.R
# ============================================================

server <- function(input, output, session) {

  # ──────────────────────────────────────────────
  #  REACTIVE DATA
  # ──────────────────────────────────────────────

  # Raw tweet data (either uploaded CSV or demo)
  tweets_raw <- reactiveVal(NULL)

  # Load demo data immediately on startup
  observe({
    tweets_raw(demo_tweets)
  })

  # Load demo on button click
  observeEvent(input$use_demo, {
    tweets_raw(demo_tweets)
    showNotification("Loaded demo tweets (20 tweets).", type = "message", duration = 3)
  })

  # Run analysis on button click
  observeEvent(input$analyze, {
    withProgress(message = "Analysing tweets…", value = 0.3, {
      df <- if (!is.null(input$csv_upload)) {
        tryCatch({
          read.csv(input$csv_upload$datapath, stringsAsFactors = FALSE)
        }, error = function(e) {
          showNotification("Failed to read CSV.", type = "error")
          return(demo_tweets)
        })
      } else {
        demo_tweets
      }

      if (!"text" %in% names(df)) {
        showNotification("CSV must have a 'text' column. Using demo data.", type = "warning")
        df <- demo_tweets
      }

      # Keep only text + created_at if present
      keep_cols <- intersect(c("text", "created_at"), names(df))
      df <- df[, keep_cols, drop = FALSE]
      if (!"created_at" %in% names(df)) {
        df$created_at <- seq(as.POSIXct("2024-01-01"), by = "30 mins",
                             length.out = nrow(df))
      }
      df$created_at <- as.POSIXct(df$created_at, optional = TRUE)

      # Keyword filter
      kw <- str_trim(input$keyword)
      if (nchar(kw) > 0) {
        filtered <- df %>% filter(str_detect(tolower(text), fixed(tolower(kw))))
        if (nrow(filtered) == 0) {
          showNotification(
            paste0("No tweets contain '", kw, "'. Showing all."),
            type = "warning"
          )
        } else {
          df <- filtered
        }
      }

      incProgress(0.7)
      tweets_raw(df)
      showNotification(
        paste0("Analysis complete — ", nrow(df), " tweets processed."),
        type = "message", duration = 3
      )
    })
  })

  # Enriched tweets with sentiment scores
  enriched <- reactive({
    req(tweets_raw())
    compute_sentiment(tweets_raw())
  })

  # Update score range slider dynamically
  observe({
    df <- enriched()
    updateSliderInput(session, "score_range",
                      min   = min(df$score, -1),
                      max   = max(df$score,  1),
                      value = c(min(df$score, -1), max(df$score, 1)))
  })

  # ──────────────────────────────────────────────
  #  KPI CARDS
  # ──────────────────────────────────────────────

  make_card <- function(value, label, cls = "", sub = NULL) {
    tagList(
      div(
        class = paste("metric-card", cls),
        span(class = "label", label),
        div(class = "value", value),
        if (!is.null(sub)) div(class = "sub", sub)
      )
    )
  }

  output$kpi_total <- renderUI({
    df <- enriched()
    make_card(nrow(df), "Total Tweets")
  })

  output$kpi_positive <- renderUI({
    df <- enriched()
    n   <- sum(df$label == "Positive")
    pct <- round(100 * n / nrow(df), 1)
    make_card(n, "Positive", "positive", paste0(pct, "% of total"))
  })

  output$kpi_negative <- renderUI({
    df <- enriched()
    n   <- sum(df$label == "Negative")
    pct <- round(100 * n / nrow(df), 1)
    make_card(n, "Negative", "negative", paste0(pct, "% of total"))
  })

  output$kpi_neutral <- renderUI({
    df <- enriched()
    n   <- sum(df$label == "Neutral")
    make_card(n, "Neutral")
  })

  # ──────────────────────────────────────────────
  #  OVERVIEW PLOTS
  # ──────────────────────────────────────────────

  plotly_dark <- function(p) {
    p %>% layout(
      paper_bgcolor = COLORS$surface,
      plot_bgcolor  = COLORS$surface,
      font          = list(color = COLORS$muted, family = "DM Sans"),
      margin        = list(l = 40, r = 20, t = 20, b = 40)
    )
  }

  output$plot_bar <- renderPlotly({
    df <- enriched() %>% count(label)
    p  <- ggplot(df, aes(x = label, y = n, fill = label,
                         text = paste0(label, ": ", n))) +
      geom_col(width = 0.55, show.legend = FALSE) +
      scale_fill_manual(values = SENTIMENT_COLORS) +
      labs(x = NULL, y = "Tweets") +
      theme_dark_minimal()
    ggplotly(p, tooltip = "text") %>% plotly_dark()
  })

  output$plot_hist <- renderPlotly({
    df <- enriched()
    p  <- ggplot(df, aes(x = score, fill = label)) +
      geom_histogram(binwidth = 1, color = COLORS$bg, linewidth = 0.3) +
      scale_fill_manual(values = SENTIMENT_COLORS) +
      labs(x = "Sentiment Score", y = "Frequency", fill = NULL) +
      theme_dark_minimal()
    ggplotly(p) %>% plotly_dark()
  })

  output$plot_timeline <- renderPlotly({
    df <- enriched() %>% arrange(created_at)
    p  <- ggplot(df, aes(x = created_at, y = score, color = label,
                         text = paste0(format(created_at, "%Y-%m-%d %H:%M"),
                                       "<br>Score: ", score, "<br>", label))) +
      geom_point(size = 2, alpha = 0.75) +
      geom_smooth(aes(group = 1), color = "#ffffff33",
                  se = FALSE, method = "loess", formula = y ~ x, linewidth = 0.8) +
      geom_hline(yintercept = 0, color = "#2a2a2a", linetype = "dashed") +
      scale_color_manual(values = SENTIMENT_COLORS) +
      labs(x = NULL, y = "Score", color = NULL) +
      theme_dark_minimal()
    ggplotly(p, tooltip = "text") %>% plotly_dark()
  })

  # ──────────────────────────────────────────────
  #  SENTIMENT TAB PLOTS
  # ──────────────────────────────────────────────

  output$plot_pos_neg_scatter <- renderPlotly({
    df <- enriched()
    p  <- ggplot(df, aes(x = positive, y = negative, color = label,
                         text = paste0("Tweet #", tweet_id,
                                       "<br>+", positive, " / -", negative,
                                       "<br>", label))) +
      geom_jitter(size = 2.5, alpha = 0.8, width = 0.2, height = 0.2) +
      geom_abline(slope = 1, intercept = 0,
                  color = "#ffffff22", linetype = "dashed") +
      scale_color_manual(values = SENTIMENT_COLORS) +
      labs(x = "Positive word count", y = "Negative word count", color = NULL) +
      theme_dark_minimal()
    ggplotly(p, tooltip = "text") %>% plotly_dark()
  })

  output$plot_violin <- renderPlotly({
    df <- enriched()
    p  <- ggplot(df, aes(x = label, y = score, fill = label)) +
      geom_violin(alpha = 0.4, color = NA) +
      geom_jitter(aes(color = label), width = 0.15, size = 1.5, alpha = 0.7) +
      scale_fill_manual(values  = SENTIMENT_COLORS) +
      scale_color_manual(values = SENTIMENT_COLORS) +
      labs(x = NULL, y = "Score") +
      theme_dark_minimal() +
      theme(legend.position = "none")
    ggplotly(p) %>% plotly_dark()
  })

  output$plot_donut <- renderPlotly({
    df    <- enriched() %>% count(label)
    colors <- unname(SENTIMENT_COLORS[df$label])
    plot_ly(df, labels = ~label, values = ~n, type = "pie",
            hole = 0.55,
            marker = list(colors = colors,
                          line   = list(color = COLORS$bg, width = 2)),
            textinfo = "percent",
            textfont = list(color = "#000", family = "Space Mono", size = 11)) %>%
      layout(
        showlegend  = TRUE,
        paper_bgcolor = COLORS$surface,
        font = list(color = COLORS$muted, family = "DM Sans"),
        legend = list(font = list(color = COLORS$muted)),
        margin = list(l = 10, r = 10, t = 10, b = 10)
      )
  })

  output$plot_cumulative <- renderPlotly({
    df <- enriched() %>%
      arrange(tweet_id) %>%
      mutate(cumulative = cumsum(score))
    p  <- ggplot(df, aes(x = tweet_id, y = cumulative)) +
      geom_area(fill = "#00e5ff11", color = COLORS$accent, linewidth = 0.8) +
      geom_hline(yintercept = 0, color = "#2a2a2a", linetype = "dashed") +
      labs(x = "Tweet #", y = "Cumulative Score") +
      theme_dark_minimal()
    ggplotly(p) %>% plotly_dark()
  })

  # ──────────────────────────────────────────────
  #  WORD TAB
  # ──────────────────────────────────────────────

  output$wordcloud <- renderWordcloud2({
    wf <- word_frequencies(tweets_raw(), input$wc_sentiment)
    if (nrow(wf) == 0) return(NULL)
    wf2 <- wf %>% select(word, freq = n) %>% head(120)
    col_palette <- rep(
      c("#00e5ff", "#ff4757", "#ffdd57", "#aaaaaa", "#00cc88"),
      length.out = nrow(wf2)
    )
    wordcloud2(wf2,
               color           = col_palette,
               backgroundColor = COLORS$surface,
               fontFamily      = "DM Sans",
               minSize         = 6)
  })

  output$plot_top_words <- renderPlotly({
    wf <- word_frequencies(tweets_raw()) %>% head(input$top_n)
    if (nrow(wf) == 0) return(NULL)
    p  <- ggplot(wf, aes(x = reorder(word, n), y = n, fill = sentiment,
                         text = paste0(word, ": ", n))) +
      geom_col(show.legend = TRUE) +
      coord_flip() +
      scale_fill_manual(values = c("positive" = COLORS$positive,
                                    "negative" = COLORS$negative)) +
      labs(x = NULL, y = "Count", fill = NULL) +
      theme_dark_minimal()
    ggplotly(p, tooltip = "text") %>% plotly_dark()
  })

  output$plot_comparison <- renderPlotly({
    top_pos <- word_frequencies(tweets_raw(), "positive") %>%
      head(10) %>% mutate(n = n)
    top_neg <- word_frequencies(tweets_raw(), "negative") %>%
      head(10) %>% mutate(n = -n)
    df <- bind_rows(top_pos, top_neg)
    if (nrow(df) == 0) return(NULL)
    p  <- ggplot(df, aes(x = reorder(word, n), y = n, fill = sentiment,
                         text = paste0(word, ": ", abs(n)))) +
      geom_col(show.legend = FALSE) +
      coord_flip() +
      scale_fill_manual(values = c("positive" = COLORS$positive,
                                    "negative" = COLORS$negative)) +
      geom_hline(yintercept = 0, color = "#2a2a2a") +
      labs(x = NULL, y = "← Negative   /   Positive →") +
      theme_dark_minimal()
    ggplotly(p, tooltip = "text") %>% plotly_dark()
  })

  # ──────────────────────────────────────────────
  #  EMOTIONS TAB
  # ──────────────────────────────────────────────

  emotions_data <- reactive({
    req(tweets_raw())
    emotion_breakdown(tweets_raw())
  })

  output$plot_emotion_radar <- renderPlotly({
    em <- emotions_data()
    if (nrow(em) == 0) return(NULL)
    # close the polygon
    em_closed <- bind_rows(em, em[1, ])
    plot_ly(
      type = "scatterpolar",
      r    = c(em$count, em$count[1]),
      theta = c(em$emotion, em$emotion[1]),
      fill  = "toself",
      fillcolor = "#00e5ff22",
      line  = list(color = COLORS$accent, width = 2),
      mode  = "lines+markers",
      marker = list(color = COLORS$accent, size = 6)
    ) %>%
      layout(
        polar = list(
          bgcolor = COLORS$surface,
          radialaxis = list(
            visible   = TRUE,
            color     = "#333",
            gridcolor = "#222",
            tickfont  = list(color = "#555", size = 9)
          ),
          angularaxis = list(
            color    = "#555",
            tickfont = list(color = "#888", size = 11, family = "DM Sans")
          )
        ),
        paper_bgcolor = COLORS$surface,
        font          = list(color = COLORS$muted),
        showlegend    = FALSE,
        margin        = list(l = 40, r = 40, t = 40, b = 40)
      )
  })

  output$plot_emotion_bar <- renderPlotly({
    em <- emotions_data()
    if (nrow(em) == 0) return(NULL)
    emotion_palette <- c(
      joy        = "#ffdd57",
      trust      = "#00cc88",
      anticipation = "#ff9f43",
      surprise   = "#a29bfe",
      fear       = "#6c5ce7",
      anger      = "#ff4757",
      disgust    = "#fd79a8",
      sadness    = "#74b9ff"
    )
    em <- em %>%
      mutate(color = emotion_palette[emotion],
             color = if_else(is.na(color), "#888", color))
    p <- ggplot(em, aes(x = reorder(emotion, count), y = count,
                        fill = emotion,
                        text = paste0(emotion, ": ", count))) +
      geom_col(show.legend = FALSE) +
      scale_fill_manual(values = setNames(em$color, em$emotion)) +
      coord_flip() +
      labs(x = NULL, y = "Word count") +
      theme_dark_minimal()
    ggplotly(p, tooltip = "text") %>% plotly_dark()
  })

  output$emotion_table <- renderDT({
    req(tweets_raw())
    df <- tweets_raw() %>%
      mutate(tweet_id = row_number()) %>%
      unnest_tokens(word, text, drop = FALSE) %>%
      anti_join(stop_words, by = "word") %>%
      inner_join(get_sentiments("nrc"), by = "word") %>%
      filter(!sentiment %in% c("positive", "negative")) %>%
      group_by(tweet_id, text) %>%
      summarise(
        emotions = paste(sort(unique(sentiment)), collapse = ", "),
        .groups  = "drop"
      ) %>%
      rename(`#` = tweet_id, Tweet = text, Emotions = emotions)

    datatable(
      df,
      options  = list(pageLength = 10, dom = "ftip", scrollX = TRUE),
      rownames = FALSE,
      class    = "compact stripe"
    )
  })

  # ──────────────────────────────────────────────
  #  TWEET EXPLORER TABLE
  # ──────────────────────────────────────────────

  output$tweet_table <- renderDT({
    df <- enriched()

    # Apply filters
    if (input$filter_label != "all") {
      df <- df %>% filter(label == input$filter_label)
    }
    df <- df %>% filter(score >= input$score_range[1],
                        score <= input$score_range[2])

    display <- df %>%
      select(tweet_id, created_at, text, positive, negative, score, label) %>%
      mutate(
        created_at = format(created_at, "%Y-%m-%d %H:%M"),
        label      = paste0('<span class="status-badge ',
                            tolower(label), '">', label, '</span>')
      ) %>%
      rename(
        `#`        = tweet_id,
        Time       = created_at,
        Tweet      = text,
        `+`        = positive,
        `-`        = negative,
        Score      = score,
        Sentiment  = label
      )

    datatable(
      display,
      escape   = FALSE,
      rownames = FALSE,
      class    = "compact stripe",
      options  = list(
        pageLength   = 15,
        dom          = "ftip",
        scrollX      = TRUE,
        columnDefs   = list(
          list(width = "50%",  targets = 2),
          list(width = "80px", targets = c(0, 3, 4, 5))
        )
      )
    ) %>%
      formatStyle("Score",
                  backgroundColor = styleInterval(c(-0.5, 0.5),
                                                  c("#ff475211", "#88888811", "#00e5ff11")),
                  color           = styleInterval(c(-0.5, 0.5),
                                                  c("#ff4757", "#888", "#00e5ff")))
  })

  # ──────────────────────────────────────────────
  #  API GUIDE TAB
  # ──────────────────────────────────────────────

  output$api_guide <- renderUI({
    HTML('
<style>
.guide-section { margin-bottom: 28px; }
.guide-section h3 {
  font-family: "Space Mono", monospace;
  font-size: 11px;
  letter-spacing: 2px;
  text-transform: uppercase;
  color: #00e5ff;
  margin-bottom: 10px;
  padding-bottom: 6px;
  border-bottom: 1px solid #1e1e1e;
}
.guide-section p { color: #888; font-size: 13px; line-height: 1.7; }
.guide-section code, pre {
  background: #1a1a1a;
  color: #00e5ff;
  border: 1px solid #2a2a2a;
  border-radius: 4px;
  font-family: "Space Mono", monospace;
  font-size: 11px;
}
.guide-section code { padding: 1px 6px; }
pre { padding: 14px; overflow-x: auto; line-height: 1.6; }
.tier-table { width: 100%; border-collapse: collapse; font-size: 12px; margin-top: 10px; }
.tier-table th {
  background: #1e1e1e;
  color: #555;
  font-family: "Space Mono", monospace;
  font-size: 10px;
  letter-spacing: 1px;
  text-transform: uppercase;
  padding: 8px 12px;
  text-align: left;
  border-bottom: 1px solid #2a2a2a;
}
.tier-table td { padding: 8px 12px; border-bottom: 1px solid #1e1e1e; color: #aaa; }
.tier-table tr:hover td { background: #1a1a1a; }
.badge-rec {
  background: #00e5ff22; color: #00e5ff;
  font-size: 9px; font-family: "Space Mono", monospace;
  padding: 2px 6px; border-radius: 3px; margin-left: 6px;
}
</style>

<div class="guide-section">
  <h3>Step 1 — Create a Developer Account</h3>
  <p>Go to <strong style="color:#ccc;">developer.twitter.com</strong> and sign in with your X/Twitter account.
  Click <em>Sign up for Free Account</em>. In the use-case description write something like:<br><br>
  <em style="color:#aaa;">"I am conducting academic sentiment analysis research on social media content related to [topic]."</em>
  </p>
</div>

<div class="guide-section">
  <h3>Step 2 — Create a Project &amp; App</h3>
  <p>Once approved, go to <strong style="color:#ccc;">Developer Portal → Projects &amp; Apps → New Project</strong>.
  Select use case <em>Academic / Research</em>, then create an App inside the project.</p>
</div>

<div class="guide-section">
  <h3>Step 3 — Copy Your Keys</h3>
  <p>Inside your App, open <strong style="color:#ccc;">Keys and Tokens</strong>. You need:</p>
  <ul style="color:#888; font-size:13px; line-height:2;">
    <li><code>Bearer Token</code> — read-only search (sufficient for this app)</li>
    <li><code>API Key + Secret</code> — for user-auth flows</li>
    <li><code>Access Token + Secret</code> — for posting as a user</li>
  </ul>
  <p>⚠️ Save these somewhere safe — secrets are shown once.</p>
</div>

<div class="guide-section">
  <h3>Step 4 — Fetch Tweets in R</h3>
  <pre>install.packages("rtweet")
library(rtweet)

# Authenticate with bearer token
auth &lt;- rtweet_app(bearer_token = "YOUR_BEARER_TOKEN_HERE")

# Search recent tweets
tweets &lt;- search_tweets(
  q           = "your_keyword",
  n           = 1000,
  lang        = "en",
  include_rts = FALSE,
  token       = auth
)

# Save for this app (must have a column named "text")
write.csv(
  tweets[, c("text", "created_at")],
  "tweets.csv",
  row.names = FALSE
)</pre>
  <p>Upload the saved <code>tweets.csv</code> via the sidebar. The app will detect the <code>created_at</code>
  column automatically and plot tweets over time.</p>
</div>

<div class="guide-section">
  <h3>API Access Tiers</h3>
  <table class="tier-table">
    <tr>
      <th>Tier</th><th>Price / mo</th><th>Read cap / mo</th><th>Notes</th>
    </tr>
    <tr>
      <td>Free</td><td>$0</td><td>~1,500 (write-heavy)</td><td>Very limited reads</td>
    </tr>
    <tr>
      <td>Basic <span class="badge-rec">recommended</span></td>
      <td>$100</td><td>10,000</td><td>Fine for small projects</td>
    </tr>
    <tr>
      <td>Pro</td><td>$5,000</td><td>1,000,000</td><td>Serious research</td>
    </tr>
    <tr>
      <td>Enterprise</td><td>Custom</td><td>Unlimited</td><td>Full firehose</td>
    </tr>
  </table>
</div>

<div class="guide-section">
  <h3>Free Alternative — Pre-Collected Datasets</h3>
  <p>If you do not want to pay for API access, use a pre-collected tweet dataset:</p>
  <ul style="color:#888; font-size:13px; line-height:2;">
    <li><strong style="color:#ccc;">Kaggle.com</strong> — search "tweets dataset" for thousands of free CSVs</li>
    <li><strong style="color:#ccc;">Hugging Face datasets</strong> — <code>datasets</code> library in Python</li>
    <li><strong style="color:#ccc;">Harvard Dataverse</strong> — academic tweet archives</li>
    <li><strong style="color:#ccc;">pushshift.io</strong> — historical Reddit/Twitter data</li>
  </ul>
  <p>Download any CSV with a <code>text</code> column and upload it directly to this app — no API key required.</p>
</div>
    ')
  })
}
