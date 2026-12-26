# =============================================================================
# update_data.R -- rebuild qtr_revexp_data.csv from Statistics Canada
# -----------------------------------------------------------------------------
# Fetches the latest quarterly GDP (36-10-0104), population (17-10-0009),
# government revenue and expenditure (36-10-0477) and monthly CPI (18-10-0004),
# and writes ../qtr_revexp_data.csv. Then run ../explorer/build.R.
# Usage: source("update_data.R", chdir = TRUE), or Rscript update_data.R.
# =============================================================================

# Setup the Environment: work from the Quarterly-Finances folder, wherever it is
if (!file.exists("R/setup.R") && file.exists("setup.R")) setwd("..")
if (!file.exists("R/setup.R")) {
  f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  if (length(f)) setwd(dirname(dirname(normalizePath(f[1]))))
}
if (!file.exists("R/setup.R")) stop("Set the working directory to the Quarterly-Finances folder.")
source("R/setup.R")

# Fetch the Quarterly GDP, Population, Rev/Exp Data, and monthly CPI data
gdpdata<-getTABLE("36100104")
gdp<-gdpdata %>%
  filter(GEO=="Canada" & 
           Estimates=="Gross domestic product at market prices" & 
           Prices=="Current prices" &
           Seasonal.adjustment=="Seasonally adjusted at annual rates") %>%
  select(Ref_Date,GDP=Value)
popdata<-getTABLE("17100009")
pop<-popdata %>%
  filter(GEO=="Canada",Ref_Date>="Jan 1961") %>%
  select(Ref_Date,Pop=Value)
revexpdata<-getTABLE("36100477")
revexp<-revexpdata %>%
  filter(Seasonal.adjustment=="Seasonally adjusted at annual rates",
         Levels.of.government %in% c("Federal general government",
                                     "Provincial and territorial general governments",
                                     "Local general governments",
                                     "Canada Pension Plan",
                                     "Quebec Pension Plan",
                                     "General governments"),
         Estimates %in% c("General governments revenue",
                          "Income taxes",
                          "From corporations and government business enterprises, liabilities",
                          "Taxes on products",
                          "Sales taxes",
                          "Licences, permits and fees",
                          "Contributions to social insurance plans",
                          "Taxes on production and imports",
                          "Current transfers to households",
                          "Subsidies",
                          "Goods and services tax (GST)",
                          "Excise taxes",
                          "Goods and Services Tax credit",
                          "Old age security",
                          "Canada Child Benefit",
                          "University Childcare Benefit",
                          "Child Tax Credit",
                          "Defence",
                          "Family and youth allowances",
                          "Canada Assistance Plan",
                          "General governments expenditure",
                          "Canada Health and Social Transfer",
                          "Canada Health Transfer",
                          "Canada Social Transfer",
                          "Territorial governments",
                          "Official languages",
                          "To provincial and territorial general governments",
                          "To provincial and territorial administration",
                          "To provincial and territorial education",
                          "To provincial health and social services",
                          "To local general governments",
                          "To Aboriginal general governments",
                          "Current transfers to non-residents",
                          "Gasoline and motive fuel taxes",
                          "Royalties",
                          "Military veterans' benefits",
                          "Research and scholarship grants",
                          "Other federal transfers to households",
                          "Other current transfers to households",
                          "Interest and other investment income",
                          "Real property taxes",
                          "Social assistance",
                          "Sales of goods and services",
                          "Manufacturers' sales tax",
                          "Taxation agreements",
                          "Custom import duties",
                          "Employment Insurance benefits",
                          "Remitted profits of government business enterprises",
                          "Final expenditure on goods and services",
                          "Current transfers from general governments",
                          "Current transfers to general governments",
                          "General governments surplus or deficit",
                          "Net financial worth",
                          "Liabilities",
                          "Financial assets",
                          "Non-financial assets",
                          "Net worth",
                          "Interest on debt")) %>%
  select(Ref_Date,Levels.of.government,Estimates,Value) %>%
  mutate(Estimates=case_when(
    Estimates=="From corporations and government business enterprises, liabilities" ~ "Corporate Income Taxes",
    Estimates=="Income taxes" ~ "Personal Income Taxes",
    Estimates=="General governments surplus or deficit" ~ "Surplus or deficit",
    Estimates=="General governments revenue" ~ "Total revenue",
    Estimates=="General governments expenditure" ~ "Total expenditure",
    TRUE ~ as.character(Estimates)
  ))
cpidata<-getTABLE("18100004")
cpi<-cpidata %>%
  filter(Products.and.product.groups=="All-items",
         GEO=="Canada") %>%
  select(Ref_Date,CPI=Value)

# Add program expenditures
revexp<-revexp %>%
  rbind(
    revexp %>%
      filter(Estimates %in% c("Interest on debt","Total expenditure")) %>%
      spread(Estimates,Value) %>%
      mutate(Value=`Total expenditure`-`Interest on debt`,
             Estimates="Total program spending") %>%
      select(Ref_Date,Levels.of.government,Estimates,Value)
  )

# Merge the Data Together to Construct the Several Normalizations
maindata<-revexp %>%
  left_join(cpi,by="Ref_Date") %>%
  left_join(pop,by="Ref_Date") %>%
  left_join(gdp,by="Ref_Date") %>%
  group_by(Levels.of.government,Estimates) %>%
  mutate(percap=1000000*Value/Pop,
         nominal=Value,
         gdpshare=Value/GDP,
         real=Value*CPI[n()]/CPI,
         realpercap=1000000*real/Pop,
         Date=as.Date(Ref_Date)) %>%
  select(Date,Levels.of.government,Estimates,
         percap,nominal,gdpshare,real,realpercap) %>%
  gather(Normalization,Value,-Date,-Levels.of.government,-Estimates) %>%
  mutate(Normalization=case_when(
    Normalization=="real" ~ paste0("Millions (Real $ ",max(revexp$Ref_Date),")"),
    Normalization=="realpercap" ~ paste0("Dollars per Capita (Real $ ",max(revexp$Ref_Date),")"),
    Normalization=="nominal" ~ "Millions (Nominal $)",
    Normalization=="percap" ~ "Dollars per Capita (Nominal)",
    Normalization=="gdpshare" ~ "Share of GDP",
  )) %>%
  ungroup() %>%
  mutate(Value=ifelse(Value==0,NA,Value)) %>%
  arrange(Date,Levels.of.government,Estimates,Normalization)

# Create a CSV File
write.csv(maindata,"qtr_revexp_data.csv",row.names = F)
