# =============================================================================
# build.R -- assemble the Quarterly Government Finances Explorer into one HTML file
# -----------------------------------------------------------------------------
# Run this top to bottom whenever ../qtr_revexp_data.csv changes. It:
#   1. optionally reruns ../R/update_data.R to refresh the CSV from Statistics
#      Canada (RUN_DATA_SCRIPT below; off by default);
#   2. reads ../qtr_revexp_data.csv and checks it;
#   3. recovers GDP, population and the CPI price factor from the CSV's own
#      normalised columns, so the explorer reproduces them exactly;
#   4. packs the data, with the labels in data/*.csv, into data.js;
#   5. inlines data.js, model.js and the logo into quarterly_finances_explorer.html;
#   6. runs validate.R (if the V8 package is installed), which ends PASS or FAIL.
#
# Inputs
#   ../qtr_revexp_data.csv     the dataset (written by ../R/update_data.R)
#   data/governments.csv       levels of government: codes, names, order
#   data/items.csv             revenue and spending items: labels, groups, notes
#   data/breakdowns.csv        the stacked breakdowns in the Composition view
#   data/presets.csv           the quick sets of items in the sidebar
#   data/events.csv            periods shaded on the time charts (recessions)
#   model.js                   units, annual totals, changes and growth rates
#   template.html              layout, styling, interface and the Notes text
#   fon-logo.png               logo
#
# Outputs
#   data.js                          the data as JavaScript (lets template.html run directly)
#   quarterly_finances_explorer.html the single file to upload / embed
#
# Usage: source("build.R") from this folder, or Rscript build.R, or
#        source(".../Quarterly Fin Stats/explorer/build.R", chdir = TRUE).
# Requires: jsonlite (build), V8 (validate; optional but recommended).
# =============================================================================
suppressPackageStartupMessages(library(jsonlite))

# ---- 0. Find this folder ----------------------------------------------------------
if (!file.exists("template.html")) {
  args <- commandArgs(trailingOnly = FALSE)
  f <- sub("^--file=", "", args[grepl("^--file=", args)])
  if (!length(f)) f <- tryCatch(sys.frame(1)$ofile, error = function(e) NULL)
  if (length(f) && nzchar(f[1])) setwd(dirname(normalizePath(f[1])))
}
if (!file.exists("template.html"))
  stop("Run this script from the explorer folder (the one containing template.html).")
EXPLORER_DIR <- getwd()

# ---- 1. Settings (edit these) ------------------------------------------------------
SETTINGS <- list(
  author       = "Trevor Tombe",                                    # first in the citation (blank = Finances of the Nation only)
  tool_name    = "Quarterly Government Finances Explorer",
  tool_url     = "https://financesofthenation.ca/qtrdata/",        # page the tool lives on
  licence_year = format(Sys.Date(), "%Y"),
  contact      = "ttombe@ucalgary.ca",
  default_mode  = "gov",           # gov (one item, several governments) or item (several items, one government)
  default_govs  = "FED.PT.LOC",    # codes from data/governments.csv
  default_items = "exp",           # codes from data/items.csv
  default_unit  = "gdp",           # nom, real, pc, rpc or gdp
  default_freq  = "q",             # q (quarterly), cy (calendar year) or fy (fiscal year)
  default_from  = "",              # first year shown on the time charts (blank = all years)
  compare_gap   = 5                # snapshot compares the latest period with this many years earlier
)
RUN_DATA_SCRIPT <- FALSE           # TRUE: rerun ../R/update_data.R first (fetches the latest
                                   # Statistics Canada tables and rewrites the CSV)
OUTPUT      <- "quarterly_finances_explorer.html"
DATA_FILE   <- "../qtr_revexp_data.csv"
DATA_SCRIPT <- "../R/update_data.R"

# ---- 2. Optionally refresh the CSV ------------------------------------------------------
if (RUN_DATA_SCRIPT) {
  if (!file.exists(DATA_SCRIPT)) stop("Can't find ", DATA_SCRIPT, ".")
  message("Running ", DATA_SCRIPT, " ...")
  tryCatch(source(DATA_SCRIPT, local = new.env(), chdir = TRUE),
           finally = setwd(EXPLORER_DIR))   # update_data.R changes the working directory
}

# ---- 3. Read and check the inputs ------------------------------------------------------
read_utf8 <- function(f) {   # UTF-8 in any locale; drops a byte-order mark if Excel added one
  x <- read.csv(f, stringsAsFactors = FALSE, check.names = FALSE, encoding = "UTF-8",
                na.strings = c("", "NA"), colClasses = "character")
  names(x) <- sub("^[^A-Za-z0-9_]+", "", names(x), useBytes = TRUE)
  x[is.na(x)] <- ""
  x
}
if (!file.exists(DATA_FILE)) stop("Can't find ", DATA_FILE, ".")
db       <- read.csv(DATA_FILE, stringsAsFactors = FALSE, check.names = FALSE, encoding = "UTF-8")
names(db) <- sub("^[^A-Za-z0-9_]+", "", names(db), useBytes = TRUE)
govs     <- read_utf8("data/governments.csv")
items    <- read_utf8("data/items.csv")
bds      <- read_utf8("data/breakdowns.csv")
presets  <- read_utf8("data/presets.csv")
events   <- read_utf8("data/events.csv")

need <- c("Date", "Levels.of.government", "Estimates", "Normalization", "Value")
if (!all(need %in% names(db)))
  stop(DATA_FILE, " needs the columns ", paste(need, collapse = ", "), ". It has: ", paste(names(db), collapse = ", "))
db$Value <- suppressWarnings(as.numeric(db$Value))
db$Date  <- as.Date(db$Date)
if (anyNA(db$Date)) stop("Some rows of ", DATA_FILE, " have a Date that isn't YYYY-MM-DD.")
mon <- as.integer(format(db$Date, "%m"))
if (any(!mon %in% c(1, 4, 7, 10) | format(db$Date, "%d") != "01"))
  stop("Dates should be the first day of a quarter (January, April, July or October 1).")
db$qi <- as.integer(format(db$Date, "%Y")) * 4L + (mon - 1L) %/% 3L    # absolute quarter number

# Governments
db$g <- govs$id[match(db$Levels.of.government, govs$csv_name)]
unk <- setdiff(unique(db$Levels.of.government), govs$csv_name)
if (length(unk)) stop("These levels of government are in the CSV but not in data/governments.csv: ", paste(unk, collapse = ", "))

# Items: anything new is shown under "Other items" (add it to data/items.csv to label and place it)
unk <- setdiff(unique(db$Estimates), items$csv_name)
if (length(unk)) {
  warning("Not in data/items.csv, so shown under 'Other items' with Statistics Canada's name: ",
          paste(unk, collapse = "; "), call. = FALSE)
  ids <- make.unique(paste0("x", gsub("[^a-z0-9]", "", tolower(substr(unk, 1, 12)))))
  items <- rbind(items, data.frame(id = ids, csv_name = unk, label = unk, group = "Other items",
                                   parent = "", note = "", stringsAsFactors = FALSE))
}
if (anyDuplicated(items$id)) stop("data/items.csv has duplicated ids: ", paste(items$id[duplicated(items$id)], collapse = ", "))
db$k <- items$id[match(db$Estimates, items$csv_name)]

# Normalisations. The real ones carry the CPI base month, e.g. "Millions (Real $ Apr 2026)".
norms <- unique(db$Normalization)
real_n <- norms[grepl("^Millions \\(Real", norms)]
rpc_n  <- norms[grepl("^Dollars per Capita \\(Real", norms)]
if (length(real_n) != 1 || length(rpc_n) != 1)
  stop("Expected one 'Millions (Real $ Mon YYYY)' and one 'Dollars per Capita (Real $ Mon YYYY)' normalisation; found: ", paste(norms, collapse = ", "))
base_txt <- trimws(sub("^.*Real \\$\\s*([A-Za-z]+ [0-9]{4}).*$", "\\1", real_n))
base_dt  <- as.Date(paste("1", base_txt), format = "%d %b %Y")
if (is.na(base_dt)) {   # month names in a non-English locale: fall back to the English abbreviations
  mi <- match(tolower(substr(base_txt, 1, 3)), tolower(month.abb))
  base_dt <- as.Date(sprintf("%s-%02d-01", sub(".* ", "", base_txt), mi))
}
REAL_BASE <- if (is.na(base_dt)) base_txt else paste(month.name[as.integer(format(base_dt, "%m"))], format(base_dt, "%Y"))
norm_map <- setNames(c("nom", "gdp", "pc", "real", "rpc"),
                     c("Millions (Nominal $)", "Share of GDP", "Dollars per Capita (Nominal)", real_n, rpc_n))
unk <- setdiff(norms, names(norm_map))
if (length(unk)) stop("Unrecognised Normalization value(s): ", paste(unk, collapse = ", "))
db$u <- unname(norm_map[db$Normalization])

# Duplicates: identical copies are dropped; copies that disagree stop the build
key <- paste(db$qi, db$g, db$k, db$u)
dup <- duplicated(key)
if (any(dup)) {
  first <- match(key, key)
  same  <- (is.na(db$Value) & is.na(db$Value[first])) | (!is.na(db$Value) & !is.na(db$Value[first]) &
           abs(db$Value - db$Value[first]) <= 1e-9 * pmax(1, abs(db$Value)))
  if (any(dup & !same)) {
    i <- which(dup & !same)[1]
    stop(DATA_FILE, " has rows that appear more than once with different values, e.g. ",
         paste(db[i, c("Date", "Levels.of.government", "Estimates", "Normalization")], collapse = " / "), ".")
  }
  message("Dropped ", sum(dup), " exact duplicate rows (",
          paste(unique(db$Estimates[dup]), collapse = ", "), ").")
  db <- db[!dup, ]
}

# Quarters run without gaps from the first to the last
Q0 <- min(db$qi); Q1 <- max(db$qi); NQ <- Q1 - Q0 + 1L
miss <- setdiff(Q0:Q1, unique(db$qi))
if (length(miss)) stop("No rows at all for these quarters: ", paste(sprintf("%d Q%d", miss %/% 4, miss %% 4 + 1), collapse = ", "))

# ---- 4. GDP, population and the CPI factor, recovered from the CSV -------------------------
wide <- reshape(db[, c("qi", "g", "k", "u", "Value")], idvar = c("qi", "g", "k"), timevar = "u", direction = "wide")
names(wide) <- sub("^Value\\.", "", names(wide))
ok <- !is.na(wide$nom) & wide$nom != 0
recover <- function(x, what) {
  x <- x[ok]; q <- wide$qi[ok]
  med <- tapply(x, q, median, na.rm = TRUE)
  spread <- tapply(seq_along(x), q, function(i) { v <- x[i]; v <- v[is.finite(v)]; if (!length(v)) 0 else (max(v) - min(v)) / abs(median(v)) })
  if (any(spread > 1e-6, na.rm = TRUE))
    stop("The ", what, " implied by the CSV differs across rows in ", sum(spread > 1e-6, na.rm = TRUE),
         " quarter(s), e.g. ", names(spread)[which(spread > 1e-6)[1]], ". Check the normalisations in ", DATA_SCRIPT, ".")
  out <- rep(NA_real_, NQ); out[as.integer(names(med)) - Q0 + 1L] <- med
  if (anyNA(out)) stop("Couldn't recover ", what, " for every quarter.")
  out
}
GDP  <- recover(wide$nom / wide$gdp, "GDP")
POP  <- recover(wide$nom * 1e6 / wide$pc, "population")
DEFL <- recover(wide$real / wide$nom, "CPI price factor")

# ---- 5. Pack the data -------------------------------------------------------------------------
nomdb <- db[db$u == "nom" & !is.na(db$Value), ]
pack <- function(qi, values) {
  v <- rep(NA_real_, NQ); v[qi - Q0 + 1L] <- values
  okv <- which(!is.na(v))
  if (!length(okv)) return(NULL)
  k <- min(okv):max(okv)
  list(s = k[1] - 1L, d = I(signif(v[k], 12)))
}
v <- list()
for (g in govs$id) {
  sub <- nomdb[nomdb$g == g, ]
  if (!nrow(sub)) { warning("No data at all for ", govs$name[govs$id == g], ".", call. = FALSE); next }
  v[[g]] <- list()
  for (k in items$id[items$id %in% sub$k]) v[[g]][[k]] <- pack(sub$qi[sub$k == k], sub$Value[sub$k == k])
}

# Breakdowns: children shouldn't add up to more than the parent (they'd overlap)
for (i in seq_len(nrow(bds))) for (g in names(v)) {
  par <- v[[g]][[bds$parent[i]]]; ch <- intersect(strsplit(bds$children[i], ".", fixed = TRUE)[[1]], names(v[[g]]))
  if (is.null(par) || length(ch) < 2) next
  tot <- rep(NA_real_, NQ); tot[par$s + seq_along(par$d)] <- par$d
  s <- rep(0, NQ)
  for (k in ch) { x <- v[[g]][[k]]; y <- rep(0, NQ); y[x$s + seq_along(x$d)] <- ifelse(is.na(x$d), 0, x$d); s <- s + y }
  over <- which(!is.na(tot) & s - tot > 0.005 * abs(tot) + 1)
  if (length(over)) warning(sprintf("Breakdown '%s' for %s: the parts exceed the total in %d quarter(s), e.g. %d Q%d.",
                                    bds$label[i], g, length(over), (over[1] + Q0 - 1) %/% 4, (over[1] + Q0 - 1) %% 4 + 1), call. = FALSE)
}

# Events: quarters like 2008Q4
qparse <- function(x) { y <- as.integer(substr(x, 1, 4)); q <- as.integer(sub(".*Q", "", x)); ifelse(is.na(y) | is.na(q), NA, y * 4L + q - 1L) }
events$qa <- qparse(events$from) - Q0; events$qb <- qparse(events$to) - Q0
if (anyNA(events$qa) || anyNA(events$qb)) stop("data/events.csv: 'from' and 'to' should look like 2008Q4.")

today <- Sys.Date()
qlab <- function(qi) sprintf("%d Q%d", qi %/% 4L, qi %% 4L + 1L)
DATA <- list(
  settings  = SETTINGS,
  built     = paste0(format(today, "%B "), as.integer(format(today, "%d")), format(today, ", %Y")),
  q0 = Q0, nq = NQ, realBase = REAL_BASE,
  latest    = qlab(Q1),
  govs      = govs[, c("id", "name", "short", "type")],
  items     = items[, c("id", "label", "group", "parent", "note")],
  breakdowns = bds, presets = presets,
  events    = events[, c("qa", "qb", "label", "short")],
  m = list(gdp = I(signif(GDP, 12)), pop = I(signif(POP, 12)), defl = I(signif(DEFL, 12))),
  v = v
)

# ---- 6. Write data.js and the final HTML ---------------------------------------------------
js <- paste0("/* Generated by build.R on ", today,
             " -- do not edit by hand; rerun build.R instead. */\n",
             "window.QFS_DATA = ",
             toJSON(DATA, digits = NA, dataframe = "rows", auto_unbox = TRUE, na = "null", null = "null"),
             ";\n")
writeBin(charToRaw(enc2utf8(js)), "data.js")

# Files are handled as raw bytes so no locale can re-encode characters
read_text <- function(f) { x <- rawToChar(readBin(f, "raw", file.info(f)$size)); Encoding(x) <- "bytes"; x }
replace_once <- function(x, pattern, replacement) {
  Encoding(replacement) <- "bytes"
  pos <- regexpr(pattern, x, fixed = TRUE, useBytes = TRUE)
  if (pos < 0) stop("Placeholder not found in template.html: ", pattern)
  paste0(substr(x, 1, pos - 1), replacement,
         substr(x, pos + attr(pos, "match.length"), nchar(x, type = "bytes")))
}
html <- read_text("template.html")
html <- replace_once(html, '<script src="data.js"></script>', paste0("<script>\n", read_text("data.js"), "</script>"))
html <- replace_once(html, '<script src="model.js"></script>', paste0("<script>\n", read_text("model.js"), "\n</script>"))
logo <- paste0("data:image/png;base64,", base64_enc(readBin("fon-logo.png", "raw", file.info("fon-logo.png")$size)))
html <- replace_once(html, 'src="fon-logo.png"', paste0('src="', logo, '"'))
writeBin(charToRaw(html), OUTPUT)

# ---- 7. Report coverage ------------------------------------------------------------------------
cat(sprintf("Built %s (%.0f KB): %s to %s; real values in %s dollars.\n",
            OUTPUT, file.info(OUTPUT)$size / 1024, qlab(Q0), qlab(Q1), REAL_BASE))
cat("Items with data, by government (latest quarter in brackets where it isn't ", qlab(Q1), "):\n", sep = "")
for (i in seq_len(nrow(govs))) {
  g <- govs$id[i]; if (is.null(v[[g]])) next
  last <- sapply(v[[g]], function(s) s$s + length(s$d) - 1L + Q0)
  stale <- names(last)[last < Q1 & last >= Q1 - 8]   # ended in the past two years: possibly just late
  cat(sprintf("  %-40s %2d items%s\n", govs$name[i], length(v[[g]]),
              if (length(stale)) paste0("  (", paste(sprintf("%s: %s", items$label[match(stale, items$id)], qlab(last[stale])), collapse = "; "), ")") else ""))
}

# ---- 8. Validate ---------------------------------------------------------------------------------
if (requireNamespace("V8", quietly = TRUE)) {
  source("validate.R", local = new.env())
} else {
  message("Skipping validate.R: install the V8 package (install.packages(\"V8\")) to check the build.")
}
