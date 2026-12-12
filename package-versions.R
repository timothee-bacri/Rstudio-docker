# options(repos = c(CRAN = "https://cloud.r-project.org"))
options(repos = c(
  PPM = "https://packagemanager.posit.co/cran/__linux__/noble/latest"
))

# Like Planting-Tools
package_versions <- c(
  # renovate: datasource=cran, depName=adaptMCMC
  "adaptMCMC@1.5",
  # renovate: datasource=cran, depName=arrow
  "arrow@24.0.0",
  # renovate: datasource=cran, depName=BASS
  "BASS@1.3.1",
  # renovate: datasource=cran, depName=bslib
  "bslib@0.11.0",
  # renovate: datasource=cran, depName=car
  "car@3.1-5",
  # renovate: datasource=cran, depName=colorspace
  "colorspace@2.1-2",
  # renovate: datasource=cran, depName=comprehenr
  "comprehenr@0.6.10",
  # renovate: datasource=cran, depName=concordance
  "concordance@2.0.0",
  # renovate: datasource=cran, depName=data.table
  "data.table@1.18.4",
  # renovate: datasource=cran, depName=devtools
  "devtools@2.5.2",
  # renovate: datasource=git-refs, depName=mingdeyu/dgpsi-R
  "git::https://github.com/mingdeyu/dgpsi-R.git@a5a44367ce69e64a1237419add8c90b8612f4e37",
  # renovate: datasource=cran_archive depName=DiceOptim
  "url::https://cran.r-project.org/src/contrib/Archive/DiceOptim/DiceOptim_2.1.1.tar.gz",
  # renovate: datasource=cran, depName=doFuture
  "doFuture@1.2.2",
  # renovate: datasource=cran, depName=dplyr
  "dplyr@1.2.1",
  # renovate: datasource=cran, depName=eaf
  "eaf@2.5.2",
  # renovate: datasource=cran, depName=feather
  "feather@0.4.0",
  # renovate: datasource=cran, depName=flock
  "flock@0.7",
  # renovate: datasource=cran, depName=future.apply
  "future.apply@1.20.2",
  # renovate: datasource=cran, depName=fst
  "fst@0.9.8",
  # renovate: datasource=cran, depName=geojsonsf
  "geojsonsf@2.0.5",
  # renovate: datasource=cran, depName=geosphere
  "geosphere@1.6-8",
  # renovate: datasource=cran, depName=GGally
  "GGally@2.4.0",
  # renovate: datasource=cran, depName=ggmap
  "ggmap@4.0.2",
  # renovate: datasource=cran, depName=ggplot2
  "ggplot2@4.0.3",
  # renovate: datasource=cran, depName=ggpubr
  "ggpubr@0.6.3",
  # renovate: datasource=cran, depName=glue
  "glue@1.8.1",
  # renovate: datasource=cran, depName=gsubfn
  "gsubfn@0.7",
  # renovate: datasource=cran, depName=htmltools
  "htmltools@0.5.9",
  # renovate: datasource=cran, depName=httr
  "httr@1.4.8",
  # renovate: datasource=cran, depName=jsonlite
  "jsonlite@2.0.0",
  # renovate: datasource=cran, depName=leaflet
  "leaflet@2.2.3",
  # renovate: datasource=cran, depName=leaflet.extras
  "leaflet.extras@2.0.2",
  # renovate: datasource=cran, depName=leaflet.minicharts
  "leaflet.minicharts@0.6.3",
  # renovate: datasource=cran, depName=lhs
  "lhs@1.3.0",
  # renovate: datasource=cran, depName=lwgeom
  "lwgeom@0.2-17",
  # renovate: datasource=cran, depName=magrittr
  "magrittr@2.0.5",
  # renovate: datasource=cran, depName=manipulateWidget
  "manipulateWidget@0.11.2",
  # renovate: datasource=cran, depName=mapview
  "mapview@2.11.4",
  # renovate: datasource=cran, depName=MASS
  "MASS@7.3-66",
  # renovate: datasource=cran, depName=Matrix
  "Matrix@1.7-6",
  # renovate: datasource=cran, depName=mclust
  "mclust@6.1.2",
  # renovate: datasource=cran, depName=mgcv
  "mgcv@1.9-4",
  # renovate: datasource=cran, depName=mime
  "mime@0.13",
  # renovate: datasource=cran, depName=mvtnorm
  "mvtnorm@1.4-1",
  # renovate: datasource=cran, depName=pak
  "pak@0.10.0",
  # renovate: datasource=cran, depName=pkgload
  "pkgload@1.5.3",
  # renovate: datasource=cran, depName=plotly
  "plotly@4.12.0",
  # renovate: datasource=cran, depName=plumber
  "plumber@1.3.3",
  # renovate: datasource=cran, depName=progress
  "progress@1.2.3",
  # renovate: datasource=cran, depName=progressr
  "progressr@1.1.0",
  # renovate: datasource=cran, depName=promises
  "promises@1.5.0",
  # renovate: datasource=cran, depName=purrr
  "purrr@1.2.2",
  # renovate: datasource=cran, depName=raster
  "raster@3.6-32",
  # renovate: datasource=cran, depName=reactlog
  "reactlog@1.1.1",
  # renovate: datasource=cran, depName=readr
  "readr@2.2.0",
  # renovate: datasource=cran, depName=rjson
  "rjson@0.2.23",
  # renovate: datasource=git-refs, depName=mbinois/RRembo
  "git::https://github.com/mbinois/RRembo.git@0b7896de3755dd813ec3c46b78af5caaae4b93b9",
  # renovate: datasource=cran, depName=rstudioapi
  "rstudioapi@0.19.0",
  # renovate: datasource=cran, depName=Rtsne
  "Rtsne@0.17",
  # renovate: datasource=cran, depName=sensitivity
  "sensitivity@1.31.0",
  # renovate: datasource=cran, depName=seriation
  "seriation@1.5.8",
  # renovate: datasource=cran, depName=sf
  "sf@1.1-3",
  # renovate: datasource=cran, depName=sp
  "sp@2.2-1",
  # renovate: datasource=cran, depName=stringi
  "stringi@1.8.9",
  # renovate: datasource=cran, depName=terra
  "terra@1.9-60",
  # renovate: datasource=cran, depName=testthat
  "testthat@3.3.2",
  # renovate: datasource=cran, depName=tidyverse
  "tidyverse@2.0.0",
  # renovate: datasource=cran, depName=truncnorm
  "truncnorm@1.0-9",
  # renovate: datasource=cran, depName=units
  "units@1.0-1",
  # renovate: datasource=cran, depName=uuid
  "uuid@1.2-2",
  # renovate: datasource=cran, depName=viridis
  "viridis@0.6.5",
  # renovate: datasource=cran, depName=webshot
  "webshot@0.5.5",
  # renovate: datasource=cran, depName=xgboost
  "xgboost@3.2.1.1",
  # renovate: datasource=cran, depName=zipfR
  "zipfR@0.6-70"
)

package_versions <- c(
  package_versions,
  # renovate: datasource=cran, depName=shiny
  "shiny@1.15.0"
)

package_names <- vapply(package_versions, function(x) {
  if (startsWith(x, "url::")) {
    sub("_[0-9].*$", "", basename(sub("^url::", "", x)))
  } else if (startsWith(x, "git::")) {
    sub("\\.git$", "", basename(sub("@.*$", "", sub("^git::", "", x))))
  } else {
    sub("@.*$", "", x)
  }
}, character(1), USE.NAMES = FALSE)

package_names[grep(pattern = "dgpsi", x = package_names)] <- "dgpsi"

# if (!require("pak")) {
#   install.packages("pak")
# }
# pak::pkg_install(package_versions, ask = FALSE)