# Ejecutar UNA vez, desde la carpeta del sitio. Borra ejemplos de la plantilla y archivos obsoletos.
stopifnot(file.exists("config.toml"), file.exists("content/project/_index.md"))
borrar <- c(
  "config/_default/config.toml",
  "content/talk",
  "content/courses",
  "content/slides",
  "content/privacy.md",
  "content/terms.md",
  "content/publication/conference-paper",
  "content/publication/journal-article",
  "content/publication/preprint",
  "content/project/external-project",
  "content/project/internal-project",
  "static/admin",
  "update_academic.sh",
  "content/home/hero.md",
  "content/home/slider.md",
  "content/home/demo.md",
  "content/home/people.md",
  "content/home/accomplishments.md",
  "content/home/talks.md",
  "content/home/featured.md",
  "content/home/projects.md",
  "content/project/index.md",
  "content/publication/OIM_2024/cite.bib"
)
unlink(borrar, recursive = TRUE)
message("Listo.")
