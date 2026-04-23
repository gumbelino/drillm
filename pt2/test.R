
# source("pt2/get_dri_llm_response.R")

remove.packages("deliberr")

install.packages("deliberr")

library(devtools)
install_github("gumbelino/deliberr", force = TRUE)
library(deliberr)

open_gui()

human_data %>%
  group_by(survey, case) %>%
  summarise(n = n()) %>%
  filter(survey == "uppsala_speaks")

surveys %>%
  filter(name == "uppsala_speaks", type == "C") %>%
  print(n = 100)

#### TESTING

library(dplyr)

api_key <- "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"

Sys.setenv(OPENROUTER_API_KEY = api_key)


## TODO: deal with invalid responses; pnums; error messages
llm_data <- get_dri_llm_response(model_id, survey_name, role_uid, n = 5)

ic <- get_dri_ic(llm_data)

get_dri_ind(ic)

plot_dri_ic(ic, dri = get_dri(ic))

