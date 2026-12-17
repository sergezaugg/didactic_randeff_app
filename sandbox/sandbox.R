# ---------------------------
# Description : sandbox to draft code pieces
# Author : Serge Zaugg
#
# renv cheatsheet
# renv::init()
# renv::status()   # Check whether lockfile and library are synchronised
# renv::snapshot() # Update renv.lock (uses static code analysis, not the packages currently loaded)
# renv::activate()
# renv::restore()  # Restore packages from renv.lock

# renv::settings$ignored.packages(c("testthat", "shinytest2"))
# renv::snapshot()


#
# lock <- renv::lockfile_read("renv.lock")
#
# c(
#   tidyverse = "tidyverse" %in% names(lock$Packages),
#   ragg = "ragg" %in% names(lock$Packages)
# )


# install.packages("styler")
# styler::style_file("app.R")
# styler::style_file("src/utils.R")
# styler::style_file("src/utils_styles.R")
# styler::style_file("src/ui_static_pages.R")
# styler::style_file("src/server_modules.R")
# styler::style_file("src/ui_modules.R")

styler::style_dir(
  path = ".",
  filetype = "R"
)
