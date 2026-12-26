# Herramientas para actualizar ebologna.rbind.io
# Se cargan solas al abrir academic.Rproj (ver .Rprofile)

ayuda <- function() {
  cat('
  ver_sitio()                      vista previa local
  nuevo_posteo("Título", ...)      crea un posteo
  nueva_novedad("Título", ...)     crea una novedad
  nueva_publicacion("Título", ...) crea una publicación
  publicacion_desde_doi("10....")  crea una publicación a partir del DOI
  actualizar_cv("ruta/cv.pdf")     reemplaza el CV
  revisar()                        busca borradores, fechas futuras, faltantes
  publicar("qué cambió")           sube a GitHub (Netlify publica solo)
')
}

# ---- auxiliares ----------------------------------------------------------

.slug <- function(x) {
  x <- tolower(enc2utf8(x))
  x <- chartr("áàäâãéèëêíìïîóòöôõúùüûñç", "aaaaaeeeeiiiiooooouuuunc", x)
  x <- gsub("[^a-z0-9]+", "-", x)
  x <- gsub("^-|-$", "", substr(x, 1, 60))
  gsub("-$", "", x)
}

.q <- function(x) paste0("'", gsub("'", "''", paste(x, collapse = " ")), "'")

.lista <- function(x) paste0("[", paste(vapply(x, .q, ""), collapse = ", "), "]")

.autores <- function(x) {
  x[grepl("^Eduardo( Le[oó]n)? Bologna$", x)] <- "admin"  # enlaza con el perfil
  .lista(x)
}

.escribir <- function(lineas, ruta) {
  con <- file(ruta, open = "wb")
  on.exit(close(con))
  writeLines(enc2utf8(lineas), con, useBytes = TRUE)
}

.crear <- function(seccion, titulo, campos, cuerpo = "", archivo = "index.md",
                   abrir = interactive()) {
  if (!file.exists("config.toml")) stop("Abra primero el proyecto academic.Rproj")
  carpeta <- file.path("content", seccion, paste0(format(Sys.Date()), "-", .slug(titulo)))
  if (seccion == "publication") carpeta <- file.path("content", seccion, .slug(titulo))
  if (dir.exists(carpeta)) stop("Ya existe: ", carpeta)
  dir.create(carpeta, recursive = TRUE)
  ruta <- file.path(carpeta, archivo)
  .escribir(c("---", paste0("title: ", .q(titulo)), campos, "---", "", cuerpo), ruta)
  message("Creado: ", ruta)
  if (abrir) utils::file.edit(ruta)
  invisible(ruta)
}

# ---- contenidos ----------------------------------------------------------

nuevo_posteo <- function(titulo, resumen = "", etiquetas = character(),
                         texto = "Escriba aquí.", con_codigo = FALSE,
                         borrador = FALSE) {
  campos <- c(paste0("date: '", Sys.Date(), "'"),
              "authors: [admin]",
              paste0("summary: ", .q(resumen)),
              paste0("tags: ", .lista(etiquetas)),
              paste0("draft: ", tolower(borrador)))
  .crear("post", titulo, campos, texto,
         archivo = if (con_codigo) "index.Rmarkdown" else "index.md")
}

nueva_novedad <- function(titulo, resumen = "", texto = "Escriba aquí.",
                          enlace = NULL) {
  campos <- c(paste0("date: '", Sys.Date(), "'"),
              "authors: [admin]",
              paste0("summary: ", .q(resumen)))
  if (!is.null(enlace)) texto <- c(texto, "", paste0("[Más información](", enlace, ")"))
  .crear("project", titulo, campos, texto)
}

# tipo: congreso, articulo, preprint, informe, libro, capitulo, tesis
nueva_publicacion <- function(titulo, autores = "Eduardo Bologna",
                              anio = format(Sys.Date(), "%Y"),
                              tipo = "articulo", revista = "", enlace = "",
                              doi = "", resumen = "", etiquetas = character()) {
  tipos <- c(congreso = 1, articulo = 2, preprint = 3, informe = 4,
             libro = 5, capitulo = 6, tesis = 7)
  tipo <- match.arg(tipo, names(tipos))
  campos <- c(paste0("date: '", anio, "-01-01'"),
              paste0("publishDate: '", Sys.Date(), "'"),
              paste0("authors: ", .autores(autores)),
              paste0("publication_types: ['", tipos[[tipo]], "']"),
              paste0("publication: ", .q(if (nzchar(revista)) paste0("*", revista, "*") else "")),
              paste0("abstract: ", .q(resumen)),
              paste0("tags: ", .lista(etiquetas)),
              paste0("doi: ", .q(doi)),
              "featured: false")
  if (nzchar(enlace))
    campos <- c(campos, "links:", "- name: acceder", paste0("  url: ", .q(enlace)))
  .crear("publication", titulo, campos)
}

publicacion_desde_doi <- function(doi) {
  if (!requireNamespace("jsonlite", quietly = TRUE)) stop('Instale: install.packages("jsonlite")')
  doi <- sub("^https?://(dx\\.)?doi\\.org/", "", trimws(doi))
  tmp <- tempfile(fileext = ".json")
  utils::download.file(paste0("https://doi.org/", doi), tmp, quiet = TRUE, mode = "wb",
                       headers = c(Accept = "application/vnd.citationstyles.csl+json"))
  d <- jsonlite::fromJSON(tmp, simplifyVector = FALSE)
  autores <- vapply(d$author, function(a)
    if (!is.null(a$literal)) a$literal else trimws(paste(a$given, a$family)), "")
  tipo <- switch(if (is.null(d$type)) "" else d$type,
                 "paper-conference" = , "proceedings-article" = "congreso",
                 "book" = "libro", "chapter" = , "book-chapter" = "capitulo",
                 "report" = "informe", "articulo")
  primero <- function(x) if (length(x)) as.character(unlist(x)[1]) else ""
  nueva_publicacion(primero(d$title), autores,
                    anio = d$issued$`date-parts`[[1]][[1]], tipo = tipo,
                    revista = primero(d$`container-title`),
                    enlace = paste0("https://doi.org/", doi), doi = doi)
}

actualizar_cv <- function(ruta) {
  stopifnot(file.exists(ruta), grepl("\\.pdf$", ruta, ignore.case = TRUE))
  file.copy(ruta, "static/files/cv.pdf", overwrite = TRUE)
  message("CV actualizado.")
}

# ---- revisión y publicación ----------------------------------------------

ver_sitio <- function() blogdown::serve_site()

revisar <- function() {
  archivos <- list.files(file.path("content", c("post", "project", "publication")),
                         pattern = "^index.*\\.(md|markdown|Rmd|Rmarkdown)$",
                         recursive = TRUE, full.names = TRUE)
  avisos <- character()
  for (a in archivos) {
    x <- readLines(a, encoding = "UTF-8", warn = FALSE)
    cerco <- which(x == "---")
    if (length(cerco) < 2) next
    m <- x[cerco[1]:cerco[2]]
    valor <- function(k) {
      l <- grep(paste0("^", k, ":"), m, value = TRUE)
      if (length(l)) gsub("^[^:]+:\\s*|[\"']", "", l[1]) else ""
    }
    fecha <- as.Date(substr(valor("date"), 1, 10), format = "%Y-%m-%d")
    if (valor("draft") %in% c("true", "yes")) avisos <- c(avisos, paste("Borrador:", a))
    if (!is.na(fecha) && fecha > Sys.Date()) avisos <- c(avisos, paste("Fecha futura:", a))
    if (grepl("content/post", a) && !nzchar(valor("summary")))
      avisos <- c(avisos, paste("Sin resumen:", a))
  }
  if (length(avisos)) cat(avisos, sep = "\n") else cat("Todo en orden.\n")
  invisible(avisos)
}

publicar <- function(mensaje = paste("Actualización", Sys.Date())) {
  git <- function(...) {
    if (system2("git", c(...)) != 0) stop("Falló git ", paste(..1), call. = FALSE)
  }
  revisar()
  git("status", "--short")
  if (interactive() && !identical(readline("¿Publicar estos cambios? (s/n) "), "s"))
    return(invisible(FALSE))
  git("add", "-A")
  git("commit", "-m", shQuote(mensaje))
  git("push")
  message("Enviado a GitHub. Netlify publica en unos minutos.")
}
