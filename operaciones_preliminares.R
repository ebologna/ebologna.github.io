library(blogdown)
# no olvidarse que hay dos config.toml
# cambio en el menu está en config/_default
# hay posibilidad de "cursos" ver qué es
# USA VERSIÓN 0.96.0

build_site()
serve_site()

blogdown::clean_site()
hugo_version()
stop_server()
find_hugo()
options(blogdown.hugo.executable = "C:/Users/eb/AppData/Roaming/Hugo/0.80.0/hugo.exe")
file.exists("C:/Users/eb/AppData/Roaming/Hugo/0.96.0/hugo.exe")
options(blogdown.hugo.executable = "C:/Users/eb/AppData/Roaming/Hugo/0.96.0/hugo.exe")
getOption("blogdown.hugo.executable")
usethis::edit_r_profile()
stop_server()
hugo_version()
install_hugo(version = "0.80.0", force = TRUE)
# pongo active = true en content/home/projects.md
# novedades está en project
