# Finances of the Nation

Data tools for [Finances of the Nation](https://financesofthenation.ca). GitHub Pages serves this repository, and the pages on financesofthenation.ca load the tools from it. Merging an update to `main` updates the site within about 10 minutes.

| Folder or file | What it is |
|---|---|
| `Quarterly-Finances/` | Quarterly government revenue and expenditure since 1961: the dataset, the R code that updates it, and the finished page (`explorer/quarterly_finances_explorer.html`). |
| `Tools/` | The finished pages of the other tools, one self-contained HTML file each. Their data and code are kept elsewhere. |
| `wordpress-embeds.md` | The code to paste into each WordPress page. |

The Fiscal Monitor has [its own repository](https://github.com/trevortombe/FiscalMonitor).

## Updating the quarterly data

Statistics Canada releases table 36-10-0477 about two months after each quarter ends. In R, from `Quarterly-Finances/`:

```r
source("R/update_data.R")                      # fetches the latest tables, rewrites qtr_revexp_data.csv
source("explorer/build.R", chdir = TRUE)       # rebuilds the page and checks it: must end with PASS
```

Then commit the changes. The newest quarter becomes the default by itself.

## GitHub Pages

Settings → Pages → Deploy from a branch → `main`, `/ (root)`. The tools are then at `https://trevortombe.github.io/Finances-of-the-Nation/Tools/<file>.html`. The repository has to be public.

## Licence

© Finances of the Nation, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Source data remain under their publishers' licences, such as the Statistics Canada Open Licence.
