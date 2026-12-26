# Cómo actualizar el sitio

## Instalar estos cambios (una sola vez)
1. Haga una copia de seguridad o trabaje en una rama: `git checkout -b mejoras`
2. Descomprima `actualizacion_sitio.zip` **dentro** de la carpeta del repositorio y acepte reemplazar.
3. Abra `academic.Rproj` y ejecute `source("limpiar.R")`.
4. Si hace falta: `blogdown::install_hugo("0.96.0")`
5. `ver_sitio()` para revisar y `publicar("Mejoras del sitio")`.
   Si usó una rama: `git push -u origin mejoras`, y luego fusiónela en `main`.

## Uso diario
| Quiero...               | Comando |
|-------------------------|---------|
| Ver el sitio            | `ver_sitio()` |
| Escribir un posteo      | `nuevo_posteo("Título", resumen = "...", etiquetas = c("migraciones"))` |
| Posteo con código R     | agregar `con_codigo = TRUE` |
| Anunciar un curso       | `nueva_novedad("Curso 2027", resumen = "...", enlace = "https://...")` |
| Sumar una publicación   | `publicacion_desde_doi("10.17428/rmi.v6i24.715")` |
| Publicación sin DOI     | `nueva_publicacion("Título", c("Eduardo Bologna", "Otra Persona"), anio = 2026, tipo = "libro", enlace = "https://...")` |
| Cambiar el CV           | `actualizar_cv("C:/ruta/cv.pdf")` |
| Revisar y subir         | `publicar("qué cambió")` |

Imagen de un posteo o novedad: copie `featured.jpg` o `featured.png` en su carpeta.

## Dónde está cada cosa
- Perfil: `content/authors/admin/_index.md` (foto: `avatar.png` en la misma carpeta)
- Experiencia: `content/home/experience.md`
- Menú: `config/_default/menus.toml`
- Apariencia: `config/_default/params.toml` y `assets/scss/custom.scss`

No actualice el tema ni la versión de Hugo sin probar antes: este tema (Academic 4.7)
no es compatible con las versiones nuevas de Hugo Blox.

## Visibilidad (fuera del código)
- Google Search Console: enviar `https://ebologna.rbind.io/sitemap.xml`.
- Poner la dirección del sitio en Google Scholar, ORCID, GitHub, la firma de correo y las páginas de la UNC.
- En cada posteo: título descriptivo, resumen de una o dos frases y 2 a 5 etiquetas, reutilizando las ya existentes.
