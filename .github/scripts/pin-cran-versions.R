#!/usr/bin/env Rscript
# Pin all CRAN package versions in DESCRIPTION_* files to their latest CRAN release
# Run: Rscript .github/scripts/pin-cran-versions.R
#
# Packages listed in Remotes (GitHub installs, archive URLs) are skipped
# since they don't come from CRAN.

library(tools)

# Query CRAN repository metadata directly (no HTML scraping)
cran_db <- as.data.frame(available.packages(repos = "https://cloud.r-project.org"),
                         stringsAsFactors = FALSE)
cran_versions <- setNames(cran_db$Version, cran_db$Package)

DESCRIPTION_FILES <- Sys.glob("DESCRIPTION_*")

for (df in DESCRIPTION_FILES) {
  cat(sprintf("Processing %s...\n", df))

  # Read the DCF file (read.dcf only)
  dcf <- read.dcf(df)

  # Fields that get comma-separated values expanded to newlines
  # Package and Version are excluded; everything else gets continuation lines
  MULTILINE_FIELDS <- setdiff(colnames(dcf), c("Package", "Version"))

  # Parse Imports field
  imports_raw <- dcf[, "Imports"]
  imports_pkgs <- unlist(strsplit(imports_raw, ",\\s*|\\n"))
  imports_pkgs <- gsub("\\s*\\(.*\\)", "", imports_pkgs)  # remove existing version constraints
  imports_pkgs <- trimws(imports_pkgs)
  imports_pkgs <- imports_pkgs[nzchar(imports_pkgs)]
  imports_pkgs <- imports_pkgs[!is.na(imports_pkgs)]

  # Parse Remotes field to get package names to skip (if column exists)
  remote_pkgs <- c()
  if ("Remotes" %in% colnames(dcf)) {
    remotes_raw <- dcf[, "Remotes"]
    if (nzchar(remotes_raw)) {
      remotes_pkgs_list <- unlist(strsplit(remotes_raw, ",\\s*|\\n"))
      remotes_pkgs_list <- trimws(remotes_pkgs_list)
      remotes_pkgs_list <- remotes_pkgs_list[nzchar(remotes_pkgs_list)]
      remote_pkgs <- gsub("=.*", "", remotes_pkgs_list)
      remote_pkgs <- trimws(remote_pkgs)
    }
  }

  # Build new Imports lines with version pins
  new_imports_lines <- c()
  for (pkg in imports_pkgs) {
    if (pkg %in% remote_pkgs) {
      cat(sprintf("  %s: in Remotes, skipping CRAN pin\n", pkg))
      new_imports_lines <- c(new_imports_lines, pkg)
    } else if (pkg %in% names(cran_versions)) {
      cran_ver <- cran_versions[[pkg]]
      new_imports_lines <- c(new_imports_lines, sprintf("%s (== %s)", pkg, cran_ver))
      cat(sprintf("  %s == %s\n", pkg, cran_ver))
    } else {
      cat(sprintf("  %s: not on CRAN, keeping original\n", pkg))
      new_imports_lines <- c(new_imports_lines, pkg)
    }
  }

  # Write the file manually with full control over newlines
  out_lines <- c()

  for (field_name in colnames(dcf)) {
    value <- dcf[, field_name]

    if (field_name == "Imports") {
      # Field name on its own line with colon
      out_lines <- c(out_lines, paste0("Imports:"))
      # Each pinned package on its own continuation line
      if (length(new_imports_lines) > 0) {
        for (k in seq_len(length(new_imports_lines))) {
          pkg <- new_imports_lines[k]
          if (k == length(new_imports_lines)) {
            out_lines <- c(out_lines, paste0("  ", pkg))
          } else {
            out_lines <- c(out_lines, paste0("  ", pkg, ","))
          }
        }
      }
    } else if (field_name %in% MULTILINE_FIELDS) {
      # Split comma-separated values onto continuation lines
      value_clean <- gsub("\r?\n", " ", value)
      parts <- strsplit(value_clean, ",\\s*")[[1]]
      parts <- trimws(parts)
      parts <- parts[nzchar(parts)]

      # Field name on its own line with colon
      out_lines <- c(out_lines, paste0(field_name, ":"))
      # Each part on its own continuation line
      if (length(parts) > 0) {
        for (k in seq_len(length(parts))) {
          part <- parts[k]
          if (k == length(parts)) {
            out_lines <- c(out_lines, paste0("  ", part))
          } else {
            out_lines <- c(out_lines, paste0("  ", part, ","))
          }
        }
      }
    } else {
      # Package and Version: single line, no continuation
      out_lines <- c(out_lines, paste0(field_name, ": ", value))
    }
  }

  # Add trailing blank line
  out_lines <- c(out_lines, "")

  writeLines(out_lines, df)
  cat(sprintf("Done: %s\n\n", df))
}

cat("All DESCRIPTION files updated.\n")
