# =============================================================================
# validate.R -- check the explorer's numbers against the quarterly dataset
# -----------------------------------------------------------------------------
# Loads data.js and model.js into a JavaScript engine (V8) and compares what
# the page shows with ../qtr_revexp_data.csv:
#   * every quarterly value in all five normalisations (millions, real
#     millions, per capita, real per capita, share of GDP), for each
#     government, item and quarter, and that the page shows nothing where the
#     CSV has no value;
#   * calendar-year and fiscal-year values, recomputed in R from the CSV alone
#     (the average of the four quarters' annual-rate values; GDP and
#     population for the year are the averages of the quarters');
#   * changes and growth rates from a year earlier, and the 4-quarter average.
# Ends with PASS or FAIL. build.R runs this automatically.
#
# Usage: set the working directory to this folder, then source("validate.R").
# Requires: jsonlite, V8
# =============================================================================
suppressPackageStartupMessages({ library(jsonlite); library(V8) })

ct <- v8()
invisible(ct$eval("var window = this;"))
invisible(ct$source("data.js"))
invisible(ct$source("model.js"))

rd <- function(f) { x <- read.csv(f, stringsAsFactors = FALSE, check.names = FALSE, encoding = "UTF-8", colClasses = "character"); names(x) <- sub("^[^A-Za-z0-9_]+", "", names(x), useBytes = TRUE); x }
govs  <- rd("data/governments.csv")
items <- rd("data/items.csv")
db <- read.csv("../qtr_revexp_data.csv", stringsAsFactors = FALSE, check.names = FALSE, encoding = "UTF-8")
names(db) <- sub("^[^A-Za-z0-9_]+", "", names(db), useBytes = TRUE)
db$Value <- suppressWarnings(as.numeric(db$Value))
db$g <- govs$id[match(db$Levels.of.government, govs$csv_name)]
k_ids <- items$id[match(db$Estimates, items$csv_name)]
# Items build.R added under "Other items" have ids it made up; take them from data.js
js_items <- fromJSON(ct$eval("JSON.stringify(QFS_DATA.items)"))
db$k <- ifelse(is.na(k_ids), js_items$id[match(db$Estimates, js_items$label)], k_ids)
db$u <- ifelse(db$Normalization == "Millions (Nominal $)", "nom", ifelse(db$Normalization == "Share of GDP", "gdp",
        ifelse(db$Normalization == "Dollars per Capita (Nominal)", "pc", ifelse(grepl("^Millions \\(Real", db$Normalization), "real",
        ifelse(grepl("^Dollars per Capita \\(Real", db$Normalization), "rpc", NA)))))
if (anyNA(db$u) || anyNA(db$g) || anyNA(db$k)) stop("validate.R: unrecognised rows in the dataset.")
d <- as.Date(db$Date)
db$qi <- as.integer(format(d, "%Y")) * 4L + (as.integer(format(d, "%m")) - 1L) %/% 3L
db <- db[!duplicated(db[, c("qi", "g", "k", "u")]), ]
Q0 <- ct$get("QFS_DATA.q0"); NQ <- ct$get("QFS_DATA.nq")
db$i <- db$qi - Q0

# One row per government x item x quarter, with each normalisation as a column
W <- reshape(db[, c("i", "g", "k", "u", "Value")], idvar = c("i", "g", "k"), timevar = "u", direction = "wide")
names(W) <- sub("^Value\\.", "", names(W))
# Convert the CSV to the page's units: billions, per cent of GDP
W$nom_b <- W$nom / 1000; W$real_b <- W$real / 1000; W$gdp_p <- W$gdp * 100

cmp <- function(a, b, what) {
  a <- as.numeric(a); b <- as.numeric(b); b[!is.finite(b)] <- NA
  na_bad <- sum(is.na(a) != is.na(b))
  ok <- !is.na(a) & !is.na(b)
  rel <- abs(a[ok] - b[ok]) / pmax(1e-9, abs(b[ok]))
  bad <- sum(rel > 1e-7) + na_bad
  cat(sprintf("  %-50s %7d cells  max rel. diff %.1e  %s\n", what, sum(ok), if (any(ok)) max(rel) else 0,
              if (bad) paste0(bad, " MISMATCHES", if (na_bad) paste0(" (", na_bad, " missing on one side)") else "") else "ok"))
  bad
}
# Ask the page for values: q is a data frame with g, k and either i (quarter) or j (period index), u, f, show, ma
page <- function(q) {
  ct$assign("Q", q)
  out <- fromJSON(ct$eval("JSON.stringify(Q.map(function (q) { var M = QFSModel, D = QFS_DATA;
    if (q.f === undefined) return M.value(D, q.g, q.k, q.u, [q.i]);
    return M.get(D, q.g, q.k, q.u, q.f, q.j, { show: q.show, ma: q.ma }); }))"))
  out <- unlist(lapply(out, function(x) if (is.null(x)) NA_real_ else x))
  out
}

cat("Checking the explorer against qtr_revexp_data.csv:\n")
fails <- 0
pairs <- c(nom = "nom_b", real = "real_b", pc = "pc", rpc = "rpc", gdp = "gdp_p")
for (u in names(pairs)) {
  got <- page(data.frame(g = W$g, k = W$k, i = W$i, u = u))
  fails <- fails + cmp(got, W[[pairs[u]]], paste0("quarterly, ", u))
}

# ---- Calendar and fiscal years, recomputed from the CSV -----------------------------------------
# Macro series for each quarter, from the CSV itself
okm <- !is.na(W$nom) & W$nom != 0
mac <- function(x) { m <- tapply(x[okm], W$i[okm], median, na.rm = TRUE); out <- rep(NA_real_, NQ); out[as.integer(names(m)) + 1L] <- m; out }
gdpq <- mac(W$nom / W$gdp); popq <- mac(W$nom * 1e6 / W$pc); deflq <- mac(W$real / W$nom)

annual <- function(f) {
  P <- fromJSON(ct$eval(sprintf("JSON.stringify(QFSModel.periods(QFS_DATA, '%s'))", f)), simplifyVector = FALSE)
  first_q <- sapply(P, function(p) p$qs[[1]])
  res <- list()
  for (s in split(W, paste(W$g, W$k))) {
    x <- rep(NA_real_, NQ); x[s$i + 1L] <- s$nom
    for (j in seq_along(P)) {
      qs <- first_q[j] + 0:3 + 1L
      xx <- x[qs]
      res[[length(res) + 1]] <- data.frame(g = s$g[1], k = s$k[1], j = j - 1L,
        nom = if (anyNA(xx)) NA else mean(xx) / 1000,
        real = if (anyNA(xx)) NA else mean(xx * deflq[qs]) / 1000,
        pc = if (anyNA(xx)) NA else sum(xx) * 1e6 / sum(popq[qs]),
        rpc = if (anyNA(xx)) NA else sum(xx * deflq[qs]) * 1e6 / sum(popq[qs]),
        gdp = if (anyNA(xx)) NA else sum(xx) / sum(gdpq[qs]) * 100)
    }
  }
  do.call(rbind, res)
}
for (f in c("cy", "fy")) {
  A <- annual(f)
  for (u in c("nom", "real", "pc", "rpc", "gdp")) {
    got <- page(data.frame(g = A$g, k = A$k, j = A$j, u = u, f = f, show = "lvl", ma = 0))
    fails <- fails + cmp(got, A[[u]], paste0(if (f == "cy") "calendar years, " else "fiscal years, ", u))
  }
  # Changes and growth from a year earlier
  key <- paste(A$g, A$k, A$j); prev <- match(paste(A$g, A$k, A$j - 1L), key)
  got <- page(data.frame(g = A$g, k = A$k, j = A$j, u = "gdp", f = f, show = "chg", ma = 0))
  fails <- fails + cmp(got, A$gdp - A$gdp[prev], paste0(f, ": change from a year earlier, % of GDP"))
  got <- page(data.frame(g = A$g, k = A$k, j = A$j, u = "nom", f = f, show = "pct", ma = 0))
  base <- A$nom[prev]
  fails <- fails + cmp(got, ifelse(!is.na(base) & base > 0, (A$nom / base - 1) * 100, NA), paste0(f, ": growth from a year earlier, $"))
}

# ---- Quarterly: 4-quarter average and growth over four quarters ------------------------------------
X <- W[W$g == "FED", ]
key <- paste(X$k, X$i)
lagv <- function(col, L) X[[col]][match(paste(X$k, X$i - L), key)]
ma_exp <- (X$nom + lagv("nom", 1) + lagv("nom", 2) + lagv("nom", 3)) / 4 / 1000
got <- page(data.frame(g = X$g, k = X$k, j = X$i, u = "nom", f = "q", show = "lvl", ma = 1))
fails <- fails + cmp(got, ma_exp, "federal, 4-quarter average, $")
b4 <- lagv("nom", 4)
got <- page(data.frame(g = X$g, k = X$k, j = X$i, u = "nom", f = "q", show = "pct", ma = 0))
fails <- fails + cmp(got, ifelse(!is.na(b4) & b4 > 0, (X$nom / b4 - 1) * 100, NA), "federal, growth over four quarters, $")

cat(if (fails == 0) "\nPASS\n" else paste0("\nFAIL (", fails, " mismatches).\n"))
