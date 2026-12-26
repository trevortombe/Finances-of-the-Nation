#!/usr/bin/env bash
# Installs what a fresh cloud session (Ubuntu) needs to update Quarterly-Finances: R and its packages.
set -euo pipefail
SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"
if ! command -v Rscript >/dev/null; then
  $SUDO apt-get update -q >/dev/null 2>&1 || true
  DEBIAN_FRONTEND=noninteractive $SUDO apt-get install -y -q --no-install-recommends \
    r-base-core r-cran-dplyr r-cran-tidyr r-cran-zoo r-cran-jsonlite r-cran-v8 >/dev/null
fi
# Ready-built packages from Posit: building cansim's dependencies from source takes over 10 minutes
CODENAME=$(. /etc/os-release && echo "$VERSION_CODENAME")
$SUDO Rscript -e 'args <- commandArgs(TRUE)
options(HTTPUserAgent = sprintf("R/%s R (%s)", getRversion(), paste(getRversion(), R.version$platform, R.version$arch, R.version$os)),
        repos = paste0("https://packagemanager.posit.co/cran/__linux__/", args[1], "/latest"))
need <- c("zoo", "dplyr", "tidyr", "cansim", "jsonlite", "V8")
new <- need[!need %in% rownames(installed.packages())]
if (length(new)) install.packages(new)
for (p in need) library(p, character.only = TRUE)
cat("R ready\n")' "$CODENAME"
