# ============================================================
#  ui.R
# ============================================================

# ---- Custom CSS ----
custom_css <- "
@import url('https://fonts.googleapis.com/css2?family=Space+Mono:ital,wght@0,400;0,700;1,400&family=DM+Sans:wght@300;400;500;600&display=swap');

/* ─── Base ─────────────────────────────────────── */
* { box-sizing: border-box; }

body, .content-wrapper, .wrapper {
  background-color: #0d0d0d !important;
  font-family: 'DM Sans', sans-serif;
  color: #ddd;
}

/* ─── Header ────────────────────────────────────── */
.skin-black .main-header .logo,
.skin-black .main-header .navbar {
  background-color: #111 !important;
  border-bottom: 1px solid #00e5ff22 !important;
  box-shadow: none !important;
}
.skin-black .main-header .logo {
  font-family: 'Space Mono', monospace !important;
  font-size: 13px !important;
  letter-spacing: 3px;
  color: #00e5ff !important;
  text-transform: uppercase;
}
.skin-black .main-header .navbar .sidebar-toggle {
  color: #555 !important;
}
.skin-black .main-header .navbar .sidebar-toggle:hover {
  background: transparent !important;
  color: #00e5ff !important;
}

/* ─── Sidebar ───────────────────────────────────── */
.skin-black .main-sidebar,
.skin-black .left-side {
  background-color: #111 !important;
  border-right: 1px solid #1e1e1e !important;
}
.sidebar-menu > li > a {
  color: #666 !important;
  font-size: 12px;
  letter-spacing: 0.5px;
  padding: 10px 15px 10px 20px !important;
  transition: all 0.2s;
}
.sidebar-menu > li > a:hover,
.sidebar-menu > li.active > a {
  color: #00e5ff !important;
  background: #00e5ff0d !important;
  border-left: 2px solid #00e5ff !important;
}
.sidebar-menu > li > a .fa {
  margin-right: 8px;
  width: 16px;
  text-align: center;
}

/* ─── Sidebar section labels ────────────────────── */
.sidebar-label {
  font-family: 'Space Mono', monospace;
  font-size: 9px;
  letter-spacing: 2px;
  text-transform: uppercase;
  color: #333;
  padding: 14px 15px 6px;
  display: block;
}

/* ─── Boxes ─────────────────────────────────────── */
.box {
  background: #161616 !important;
  border: 1px solid #222 !important;
  border-top: none !important;
  border-radius: 6px !important;
  box-shadow: none !important;
}
.box-header {
  background: #1a1a1a !important;
  border-bottom: 1px solid #222 !important;
  border-radius: 6px 6px 0 0 !important;
  padding: 10px 15px !important;
}
.box-header .box-title {
  font-family: 'Space Mono', monospace;
  font-size: 11px;
  letter-spacing: 1.5px;
  text-transform: uppercase;
  color: #666 !important;
}
.box-body { padding: 15px !important; }

/* ─── Info boxes ────────────────────────────────── */
.info-box {
  background: #161616 !important;
  border: 1px solid #222 !important;
  border-radius: 6px !important;
  box-shadow: none !important;
  min-height: 80px;
}
.info-box-icon {
  border-radius: 6px 0 0 6px !important;
  font-size: 22px !important;
  line-height: 80px !important;
  height: 80px !important;
  width: 70px !important;
}
.info-box-content {
  padding: 10px 10px 10px 80px !important;
}
.info-box-number {
  font-family: 'Space Mono', monospace !important;
  font-size: 22px !important;
  color: #eee !important;
}
.info-box-text {
  font-size: 10px !important;
  text-transform: uppercase !important;
  letter-spacing: 1px !important;
  color: #555 !important;
}
.bg-aqua   { background-color: #00b8cc !important; }
.bg-green  { background-color: #00b86e !important; }
.bg-red    { background-color: #c73652 !important; }
.bg-yellow { background-color: #c79e00 !important; }

/* ─── Inputs ─────────────────────────────────────── */
.shiny-input-container { margin-bottom: 10px; }
label {
  color: #555 !important;
  font-size: 10px !important;
  letter-spacing: 1px;
  text-transform: uppercase;
  margin-bottom: 4px;
}
.form-control,
.selectize-input,
select {
  background: #1e1e1e !important;
  color: #ccc !important;
  border: 1px solid #2a2a2a !important;
  border-radius: 4px !important;
  font-size: 12px !important;
  box-shadow: none !important;
}
.form-control:focus,
.selectize-input.focus {
  border-color: #00e5ff44 !important;
  outline: none !important;
  box-shadow: 0 0 0 2px #00e5ff11 !important;
}
.selectize-dropdown {
  background: #1e1e1e !important;
  border: 1px solid #2a2a2a !important;
  color: #ccc !important;
}
.selectize-dropdown-content .option:hover,
.selectize-dropdown-content .option.active {
  background: #00e5ff11 !important;
  color: #00e5ff !important;
}
input[type='range'] { accent-color: #00e5ff; }

/* ─── Buttons ────────────────────────────────────── */
.btn-analyze {
  width: 100%;
  background: linear-gradient(135deg, #00b8cc, #0088aa) !important;
  color: #000 !important;
  border: none !important;
  border-radius: 4px !important;
  font-family: 'Space Mono', monospace !important;
  font-size: 11px !important;
  letter-spacing: 2px !important;
  text-transform: uppercase !important;
  padding: 10px !important;
  cursor: pointer;
  transition: all 0.2s;
}
.btn-analyze:hover {
  background: linear-gradient(135deg, #00e5ff, #00aabb) !important;
  transform: translateY(-1px);
}
.btn-demo {
  width: 100%;
  background: transparent !important;
  color: #444 !important;
  border: 1px solid #2a2a2a !important;
  border-radius: 4px !important;
  font-family: 'Space Mono', monospace !important;
  font-size: 10px !important;
  letter-spacing: 1px !important;
  padding: 7px !important;
  margin-top: 6px;
  cursor: pointer;
  transition: all 0.2s;
}
.btn-demo:hover {
  border-color: #00e5ff44 !important;
  color: #888 !important;
}

/* ─── File input ─────────────────────────────────── */
.form-group input[type='file'] { color: #555; font-size: 11px; }
.btn-file {
  background: #1e1e1e !important;
  border: 1px solid #2a2a2a !important;
  color: #888 !important;
  font-size: 11px !important;
}

/* ─── Tabs ───────────────────────────────────────── */
.nav-tabs-custom {
  background: #161616 !important;
  border-radius: 6px !important;
  box-shadow: none !important;
  border: 1px solid #222 !important;
}
.nav-tabs-custom > .nav-tabs {
  background: #1a1a1a !important;
  border-radius: 6px 6px 0 0 !important;
  border-bottom: 1px solid #222 !important;
}
.nav-tabs-custom > .nav-tabs > li > a {
  font-family: 'Space Mono', monospace;
  font-size: 11px;
  letter-spacing: 1px;
  text-transform: uppercase;
  color: #555 !important;
  border: none !important;
  padding: 10px 18px;
}
.nav-tabs-custom > .nav-tabs > li.active > a {
  color: #00e5ff !important;
  background: transparent !important;
  border-bottom: 2px solid #00e5ff !important;
}
.nav-tabs-custom > .tab-content { padding: 15px !important; }

/* ─── DataTable ──────────────────────────────────── */
table.dataTable {
  background: #161616 !important;
  color: #ccc !important;
  border: none !important;
}
table.dataTable thead th {
  background: #1e1e1e !important;
  color: #666 !important;
  border-bottom: 1px solid #2a2a2a !important;
  font-family: 'Space Mono', monospace;
  font-size: 10px;
  letter-spacing: 1px;
  text-transform: uppercase;
}
table.dataTable tbody tr { background: #161616 !important; }
table.dataTable tbody tr:hover { background: #1e1e1e !important; }
table.dataTable tbody td { border-bottom: 1px solid #1e1e1e !important; font-size: 12px; }
.dataTables_wrapper { color: #555 !important; font-size: 11px; }
.dataTables_filter input,
.dataTables_length select {
  background: #1e1e1e !important;
  color: #aaa !important;
  border: 1px solid #2a2a2a !important;
  border-radius: 3px;
}
.dataTables_paginate .paginate_button {
  color: #555 !important;
  background: transparent !important;
  border: none !important;
}
.dataTables_paginate .paginate_button.current,
.dataTables_paginate .paginate_button:hover {
  color: #00e5ff !important;
  background: #00e5ff11 !important;
  border: none !important;
}

/* ─── Misc ───────────────────────────────────────── */
hr { border-color: #1e1e1e; }
.well {
  background: #161616 !important;
  border: 1px solid #222 !important;
  border-radius: 6px;
  box-shadow: none !important;
}
::-webkit-scrollbar { width: 5px; height: 5px; }
::-webkit-scrollbar-track { background: #111; }
::-webkit-scrollbar-thumb { background: #2a2a2a; border-radius: 3px; }
::-webkit-scrollbar-thumb:hover { background: #00e5ff44; }

/* ─── Metric cards (custom) ─────────────────────── */
.metric-card {
  background: #161616;
  border: 1px solid #222;
  border-radius: 6px;
  padding: 18px 20px;
  margin-bottom: 6px;
}
.metric-card .label {
  font-family: 'Space Mono', monospace;
  font-size: 9px;
  letter-spacing: 2px;
  text-transform: uppercase;
  color: #444;
  display: block;
  margin-bottom: 8px;
}
.metric-card .value {
  font-family: 'Space Mono', monospace;
  font-size: 26px;
  color: #eee;
  line-height: 1;
}
.metric-card .sub {
  font-size: 11px;
  color: #555;
  margin-top: 4px;
}
.metric-card.positive .value { color: #00e5ff; }
.metric-card.negative .value { color: #ff4757; }

/* ─── Status badge ───────────────────────────────── */
.status-badge {
  display: inline-block;
  padding: 2px 8px;
  border-radius: 3px;
  font-size: 10px;
  font-family: 'Space Mono', monospace;
  letter-spacing: 0.5px;
}
.status-badge.positive { background: #00e5ff22; color: #00e5ff; }
.status-badge.negative { background: #ff475722; color: #ff4757; }
.status-badge.neutral  { background: #88888822; color: #888;    }

/* ─── Loading spinner override ───────────────────── */
.shiny-spinner-output-container { background: transparent !important; }

/* ─── Page tabs ──────────────────────────────────── */
.content { background: transparent !important; }
.tab-content { background: transparent; }
"

# ---- Sidebar ----
sidebar <- dashboardSidebar(
  width = 240,

  tags$div(class = "sidebar-label", "Data"),
  div(
    style = "padding: 0 14px;",
    fileInput("csv_upload", NULL,
              accept   = ".csv",
              placeholder = "Upload CSV file",
              buttonLabel = icon("folder-open")),
    tags$p(
      style = "color:#333; font-size:10px; margin-top:-8px; margin-bottom:10px;",
      "CSV must contain a column named 'text'. Optional: 'created_at'."
    )
  ),

  tags$div(class = "sidebar-label", "Filter"),
  div(
    style = "padding: 0 14px;",
    textInput("keyword", NULL,
              value       = "porn",
              placeholder = "filter tweets by keyword"),
    tags$p(style = "color:#333; font-size:10px; margin-top:-8px;",
           "Leave blank for all tweets.")
  ),

  tags$div(class = "sidebar-label", "Action"),
  div(
    style = "padding: 0 14px 14px;",
    actionButton("analyze", "▶  Run Analysis", class = "btn-analyze"),
    actionButton("use_demo", "Use demo data",   class = "btn-demo")
  ),

  hr(),

  sidebarMenu(
    id = "tabs",
    menuItem("Overview",       tabName = "overview",  icon = icon("gauge")),
    menuItem("Sentiment",      tabName = "sentiment", icon = icon("face-smile")),
    menuItem("Words",          tabName = "words",     icon = icon("font")),
    menuItem("Emotions",       tabName = "emotions",  icon = icon("heart")),
    menuItem("Tweet Explorer", tabName = "explorer",  icon = icon("table")),
    menuItem("API Guide",      tabName = "api",       icon = icon("key"))
  ),

  hr(),
  div(
    style = "padding: 0 14px; color:#2a2a2a; font-size:10px; font-family:'Space Mono',monospace;",
    "TWEET SENTIMENT v1.0", br(),
    "Bing + NRC lexicons"
  )
)

# ---- Body ----
body <- dashboardBody(
  tags$head(
    tags$style(HTML(custom_css))
  ),

  tabItems(

    # ══════════════════════════════════════════════
    #  OVERVIEW TAB
    # ══════════════════════════════════════════════
    tabItem(
      tabName = "overview",

      # KPI row
      fluidRow(
        column(3, uiOutput("kpi_total")),
        column(3, uiOutput("kpi_positive")),
        column(3, uiOutput("kpi_negative")),
        column(3, uiOutput("kpi_neutral"))
      ),

      fluidRow(
        box(
          title = "Sentiment Distribution", width = 5,
          plotlyOutput("plot_bar", height = 280)
        ),
        box(
          title = "Sentiment Score Histogram", width = 7,
          plotlyOutput("plot_hist", height = 280)
        )
      ),

      fluidRow(
        box(
          title = "Sentiment Over Time", width = 12,
          div(
            style = "color:#444; font-size:10px; margin-bottom:8px;",
            "Smoothed trend line in white. Points coloured by sentiment label."
          ),
          plotlyOutput("plot_timeline", height = 220)
        )
      )
    ),

    # ══════════════════════════════════════════════
    #  SENTIMENT TAB
    # ══════════════════════════════════════════════
    tabItem(
      tabName = "sentiment",

      fluidRow(
        box(
          title = "Positive vs Negative Word Counts (per tweet)", width = 8,
          plotlyOutput("plot_pos_neg_scatter", height = 350)
        ),
        box(
          title = "Score Distribution by Label", width = 4,
          plotlyOutput("plot_violin", height = 350)
        )
      ),

      fluidRow(
        box(
          title = "Sentiment Proportion", width = 4,
          plotlyOutput("plot_donut", height = 260)
        ),
        box(
          title = "Cumulative Sentiment Score", width = 8,
          div(
            style = "color:#444; font-size:10px; margin-bottom:8px;",
            "Running sum of sentiment scores across tweets."
          ),
          plotlyOutput("plot_cumulative", height = 260)
        )
      )
    ),

    # ══════════════════════════════════════════════
    #  WORDS TAB
    # ══════════════════════════════════════════════
    tabItem(
      tabName = "words",

      fluidRow(
        box(
          title = "Word Cloud", width = 6,
          div(
            style = "display:flex; gap:10px; align-items:center; margin-bottom:12px;",
            div(style="flex:1;",
                selectInput("wc_sentiment", NULL,
                            choices  = c("All words" = "all",
                                         "Positive only" = "positive",
                                         "Negative only" = "negative"),
                            selected = "all",
                            width    = "100%"))
          ),
          wordcloud2Output("wordcloud", height = 360)
        ),
        box(
          title = "Top Words", width = 6,
          div(
            style = "display:flex; gap:10px; align-items:center; margin-bottom:12px;",
            div(style="flex:1;",
                sliderInput("top_n", NULL,
                            min = 5, max = 40, value = 20, step = 5,
                            width = "100%"))
          ),
          plotlyOutput("plot_top_words", height = 380)
        )
      ),

      fluidRow(
        box(
          title = "Positive vs Negative Top Words", width = 12,
          plotlyOutput("plot_comparison", height = 320)
        )
      )
    ),

    # ══════════════════════════════════════════════
    #  EMOTIONS TAB
    # ══════════════════════════════════════════════
    tabItem(
      tabName = "emotions",

      fluidRow(
        box(
          title = "NRC Emotion Wheel", width = 6,
          div(
            style = "color:#444; font-size:10px; margin-bottom:8px;",
            "Uses the NRC lexicon (Mohammad & Turney, 2010). 8 basic emotions."
          ),
          plotlyOutput("plot_emotion_radar", height = 360)
        ),
        box(
          title = "Emotion Counts", width = 6,
          plotlyOutput("plot_emotion_bar", height = 360)
        )
      ),

      fluidRow(
        box(
          title = "Dominant Emotions per Tweet", width = 12,
          DTOutput("emotion_table")
        )
      )
    ),

    # ══════════════════════════════════════════════
    #  TWEET EXPLORER TAB
    # ══════════════════════════════════════════════
    tabItem(
      tabName = "explorer",

      fluidRow(
        box(
          title = "Tweet-level Sentiment Detail", width = 12,
          div(
            style = "display:flex; gap:10px; margin-bottom:12px; flex-wrap:wrap;",
            div(style="flex:1; min-width:160px;",
                selectInput("filter_label", "Filter by sentiment:",
                            choices  = c("All" = "all",
                                         "Positive" = "Positive",
                                         "Negative" = "Negative",
                                         "Neutral"  = "Neutral"),
                            selected = "all",
                            width    = "100%")),
            div(style="flex:1; min-width:160px;",
                sliderInput("score_range", "Score range:",
                            min = -10, max = 10, value = c(-10, 10),
                            width = "100%"))
          ),
          DTOutput("tweet_table")
        )
      )
    ),

    # ══════════════════════════════════════════════
    #  API GUIDE TAB
    # ══════════════════════════════════════════════
    tabItem(
      tabName = "api",
      fluidRow(
        box(
          title = "Twitter / X API Setup Guide", width = 12,
          uiOutput("api_guide")
        )
      )
    )
  )
)

# ---- Assemble UI ----
ui <- dashboardPage(
  skin = "black",
  dashboardHeader(
    title = tags$span("TWEET SENTIMENT"),
    titleWidth = 240
  ),
  sidebar,
  body
)
