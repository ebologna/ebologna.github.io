# Se ejecuta al abrir academic.Rproj en RStudio
if (file.exists("~/.Rprofile")) sys.source("~/.Rprofile", envir = environment())

options(
  blogdown.hugo.version = "0.96.0",  # la misma versión que usa Netlify
  blogdown.method = "html"
)

if (interactive() && file.exists("herramientas.R")) {
  source("herramientas.R", encoding = "UTF-8")
  message("Sitio listo. Escriba ayuda() para ver los comandos.")
}
