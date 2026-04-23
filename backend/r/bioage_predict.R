#' ---------------------------------------------------------------
#' BioAge + BAA inference script (single-sample)
#' ---------------------------------------------------------------
#' Usage:
#'   Rscript bioage_predict.R \
#'       --radiomics <radiomics_csv> \
#'       --output <output_json> \
#'       [--tempdir <dir>]
#'
#' The script expects CSV files whose columns match the training
#' data used in radioagev2 (thoraxage/hemaage/bodycomposition tables).
#' It loads pretrained LightGBM models from 02_models/*, runs through
#' organ -> system -> chest levels, applies bias-correction and BAA
#' residual fitting (from 03_predictions/*_all_versions.csv), and
#' writes a JSON with chest/system/organ/modal age results.
#'
#' ---------------------------------------------------------------

suppressPackageStartupMessages({
  library(data.table)
  library(jsonlite)
  library(optparse)
  library(lightgbm)
  library(yaml)
})

setDTthreads(1L)

option_list <- list(
  make_option(c("--radiomics"), type = "character", help = "Radiomics CSV path", metavar = "FILE"),
  make_option(c("--output"), type = "character", help = "Output JSON path", metavar = "FILE"),
  make_option(c("--tempdir"), type = "character", default = tempdir(), help = "Temporary working directory"),
  make_option(c("--root"), type = "character", default = "E:/ctdata/radioagev2", help = "radioagev2 root")
)

opts <- parse_args(OptionParser(option_list = option_list))
stopifnot(!is.null(opts$radiomics), file.exists(opts$radiomics))
stopifnot(!is.null(opts$output))
radio_root <- opts$root
stopifnot(dir.exists(radio_root))

setwd(radio_root)
cfg <- yaml::read_yaml("config/project_config.yml")

# --- Utility helpers extracted from pipeline --------------------------------

apply_log1p_safe <- function(dt, cols) {
  for (col in cols) {
    if (!col %in% names(dt)) next
    vals <- dt[[col]]
    vals[vals < 0] <- NA_real_
    dt[, (col) := log1p(vals)]
  }
  dt
}

apply_impute <- function(dt, impute_vals) {
  if (!length(impute_vals)) {
    return(dt)
  }
  for (nm in names(impute_vals)) {
    if (!nm %in% names(dt)) next
    dt[is.na(get(nm)), (nm) := impute_vals[[nm]]]
  }
  dt
}

iqr_cap_apply <- function(X, caps) {
  for (nm in names(caps)) {
    cap <- caps[[nm]]
    if (!is.null(cap) && nm %in% names(X) && is.numeric(X[[nm]])) {
      lower <- cap["lower"]
      upper <- cap["upper"]
      X[[nm]] <- pmin(pmax(X[[nm]], lower), upper)
    }
  }
  X
}

load_bias_params <- function() {
  files <- list(
    organ = "03_predictions/organ_age_all_versions.csv",
    system = "03_predictions/system_age_all_versions.csv",
    chest = "03_predictions/chest_age_all_versions.csv"
  )
  params <- list()
  for (tag in names(files)) {
    path <- files[[tag]]
    if (!file.exists(path)) next
    dt <- fread(path)
    dt_tr <- dt[dataset_type == "train"]
    corr_cols <- grep("_corr_train$", names(dt_tr), value = TRUE)
    for (corr_col in corr_cols) {
      base_col <- sub("_corr_train$", "", corr_col)
      for (sx in c("Male", "Female")) {
        sub <- dt_tr[sex == sx]
        ok <- is.finite(sub[[corr_col]]) & is.finite(sub$age)
        if (sum(ok) < 10) next
        fit <- tryCatch(lm(sub[[corr_col]][ok] ~ sub$age[ok]), error = function(e) NULL)
        if (is.null(fit)) next
        cf <- coef(fit)
        params[[base_col]][[sx]] <- list(
          intercept = as.numeric(cf[1]),
          slope = ifelse(length(cf) > 1, as.numeric(cf[2]), 0)
        )
      }
    }
  }
  params
}

load_baa_params <- function() {
  files <- list(
    organ = "03_predictions/organ_age_all_versions.csv",
    system = "03_predictions/system_age_all_versions.csv",
    chest = "03_predictions/chest_age_all_versions.csv",
    modal = "03_predictions/modalities_all_versions.csv"
  )
  params <- list()
  for (path in files) {
    if (!file.exists(path)) next
    dt <- fread(path)
    dt_tr <- dt[dataset_type == "train"]
    baa_cols <- grep("_BAA_train$", names(dt_tr), value = TRUE)
    if (!length(baa_cols)) next
    raw_cols <- sub("_BAA_train$", "_corr_train", baa_cols)
    ok_cols <- raw_cols[raw_cols %in% names(dt_tr)]
    for (raw_col in ok_cols) {
      base_col <- sub("_corr_train$", "", raw_col)
      baa_col <- paste0(base_col, "_BAA_train")
      for (sx in c("Male", "Female")) {
        sub <- dt_tr[sex == sx]
        ok <- is.finite(sub[[raw_col]]) & is.finite(sub$age)
        if (sum(ok) < 10) next
        fit <- tryCatch(lm(sub[[raw_col]][ok] ~ sub$age[ok]), error = function(e) NULL)
        if (is.null(fit)) next
        cf <- coef(fit)
        params[[base_col]][[sx]] <- list(
          intercept = as.numeric(cf[1]),
          slope = ifelse(length(cf) > 1, as.numeric(cf[2]), 0)
        )
      }
    }
  }
  params
}

apply_bias_correction <- function(dt, bias_params) {
  corrected <- copy(dt)
  for (col in names(bias_params)) {
    if (!col %in% names(corrected)) next
    par <- bias_params[[col]]
    corr_col <- paste0(col, "_corr_train")
    corrected[, (corr_col) := NA_real_]
    for (sx in names(par)) {
      idx <- which(corrected$sex == sx & is.finite(corrected[[col]]) & is.finite(corrected$age))
      if (!length(idx)) next
      corrected[[corr_col]][idx] <- corrected[[col]][idx] - (par[[sx]]$intercept + par[[sx]]$slope * corrected$age[idx]) + corrected$age[idx]
    }
  }
  corrected
}

apply_baa_residuals <- function(dt, baa_params) {
  out <- copy(dt)
  for (col in names(baa_params)) {
    corr_col <- paste0(col, "_corr_train")
    if (!corr_col %in% names(out)) next
    baa_col <- paste0(col, "_BAA_train")
    out[, (baa_col) := NA_real_]
    for (sx in names(baa_params[[col]])) {
      idx <- which(out$sex == sx & is.finite(out[[corr_col]]) & is.finite(out$age))
      if (!length(idx)) next
      pred_hat <- baa_params[[col]][[sx]]$intercept + baa_params[[col]][[sx]]$slope * out$age[idx]
      out[[baa_col]][idx] <- out[[corr_col]][idx] - pred_hat
    }
  }
  out
}

# --- Model prediction wrappers ---------------------------------------------

predict_organ_models <- function(organ_features) {
  model_files <- list.files("02_models/organ", pattern = "Age_.*\\.rds$", full.names = TRUE)
  result <- organ_features[, .(id, age, sex)]
  for (mf in model_files) {
    model_obj <- readRDS(mf)
    fname <- basename(mf)
    organ_tag <- sub("Age_.*", "", fname)
    sex_tag <- sub("\\.rds$", "", sub(".*_", "", fname))
    subset_dt <- copy(organ_features[sex == sex_tag])
    if (!nrow(subset_dt)) next
    booster <- model_obj[["booster"]]
    if (is.null(booster) || !inherits(booster, "lgb.Booster")) {
      raw_vec <- tryCatch(model_obj$booster[[1]]$raw[["raw"]], error = function(e) NULL)
      if (!is.null(raw_vec)) booster <- lightgbm::lgb.load(model_str = rawToChar(raw_vec))
    }
    feat_cols <- model_obj[["feature_cols"]]
    if (is.null(feat_cols)) next
    missing_cols <- setdiff(feat_cols, names(subset_dt))
    if (length(missing_cols)) subset_dt[, (missing_cols) := NA_real_]
    X <- copy(subset_dt[, ..feat_cols])
    log1p_cols <- model_obj[["log1p_cols"]]
    if (!is.null(log1p_cols)) X <- apply_log1p_safe(X, intersect(log1p_cols, names(X)))
    caps <- model_obj[["caps"]]
    if (!is.null(caps) && length(caps)) X <- iqr_cap_apply(X, caps)
    impute_vals <- model_obj[["impute"]]
    X <- apply_impute(X, impute_vals)
    pred <- predict(booster, as.matrix(X[, ..feat_cols]))
    col_name <- paste0("OrganAge_", organ_tag)
    result[sex == sex_tag, (col_name) := pred]
  }
  result
}

predict_system_models <- function(organ_pred, cfg) {
  sys_map <- cfg$systems
  result <- organ_pred[, .(id, age, sex)]
  model_files <- list.files("02_models/system", pattern = "\\.rds$", full.names = TRUE)
  for (mf in model_files) {
    booster <- readRDS(mf)
    fname <- basename(mf)
    sys_tag <- sub("_.*", "", fname)
    sex_tag <- sub("\\.rds$", "", sub(".*_", "", fname))
    subset_dt <- organ_pred[sex == sex_tag]
    if (!nrow(subset_dt)) next
    organ_inputs <- paste0("OrganAge_", sys_map[[sys_tag]])
    if (!all(organ_inputs %in% names(subset_dt))) next
    X <- as.matrix(subset_dt[, ..organ_inputs])
    pred <- predict(booster, newdata = X)
    col_name <- paste0("SystemAge_", sys_tag)
    result[sex == sex_tag, (col_name) := pred]
  }
  result
}

predict_modalities <- function(hema_dt, bodycomp_dt) {
  res <- data.table(id = hema_dt$id, age = hema_dt$age, sex = hema_dt$sex)
  for (label in c("HemaAge", "BodyCompAge")) {
    for (sx in c("Female", "Male")) {
      model_path <- file.path("02_models/modalities", paste0(label, "_", sx, ".rds"))
      if (!file.exists(model_path)) next
      model_obj <- readRDS(model_path)
      subset_dt <- if (label == "HemaAge") hema_dt[sex == sx] else bodycomp_dt[sex == sx]
      if (!nrow(subset_dt)) next
      booster <- model_obj$booster
      pipeline <- model_obj$pipeline
      numeric_cols <- pipeline$numeric_cols
      X <- copy(subset_dt[, ..numeric_cols])
      if (length(pipeline$log1p_cols)) X <- apply_log1p_safe(X, intersect(pipeline$log1p_cols, names(X)))
      if (length(pipeline$caps)) X <- iqr_cap_apply(X, pipeline$caps)
      if (pipeline$standardize_flag) {
        for (nm in names(pipeline$standardize)) {
          if (!nm %in% names(X)) next
          info <- pipeline$standardize[[nm]]
          X[[nm]] <- (X[[nm]] - info$mean) / info$sd
        }
      }
      X <- apply_impute(X, pipeline$impute)
      pred <- predict(booster, as.matrix(X[, ..numeric_cols]))
      col_name <- label
      res[sex == sx, (col_name) := pred]
    }
  }
  res
}

predict_chest_models <- function(system_pred) {
  chest_models <- list.files("02_models/chest", pattern = "\\.rds$", full.names = TRUE)
  sys_cols <- grep("^SystemAge_", names(system_pred), value = TRUE)
  result <- copy(system_pred)
  for (mf in chest_models) {
    booster <- readRDS(mf)
    fname <- basename(mf)
    base_name <- sub("\\.rds$", "", fname)
    sex_tag <- sub(".*_", "", base_name)
    variant <- sub(paste0("_", sex_tag, "$"), "", base_name)
    subset_dt <- result[sex == sex_tag]
    if (!nrow(subset_dt)) next
    if (variant == "ChestAge_imaging") {
      feat_cols <- sys_cols
    } else {
      next
    }
    missing_cols <- setdiff(feat_cols, names(subset_dt))
    if (length(missing_cols)) next
    pred <- predict(booster, newdata = as.matrix(subset_dt[, ..feat_cols]))
    result[sex == sex_tag, (variant) := pred]
  }
  if ("ChestAge_imaging" %in% names(result)) result[, ChestAge := ChestAge_imaging]
  chest_cols <- c(
    "id", "age", "sex",
    grep("^ChestAge", names(result), value = TRUE)
  )
  result[, ..chest_cols]
}

combine_predictions <- function(organ_pred, system_pred, chest_pred) {
  merged <- organ_pred
  merged <- merge(merged, system_pred, by = c("id", "age", "sex"), all = TRUE)
  merged <- merge(merged, chest_pred, by = c("id", "age", "sex"), all = TRUE)
  merged
}

# --- Input Preparation ------------------------------------------------------

clean_input <- function(dt) {
  make_clean_names_local <- function(x) {
    x <- gsub("[^A-Za-z0-9]+", "_", x)
    x <- gsub("_+", "_", x)
    x <- gsub("^_|_$", "", x)
    tolower(x)
  }
  setnames(dt, make_clean_names_local(names(dt)))
  dt
}

load_single_sample <- function(path, required_cols = c("id", "age", "sex")) {
  dt <- fread(path)
  dt <- clean_input(dt)
  if (!all(required_cols %in% names(dt))) {
    stop("Missing required columns: ", paste(setdiff(required_cols, names(dt)), collapse = ", "))
  }
  dt[, id := as.character(id)]
  dt[, sex := ifelse(tolower(sex) %in% c("female", "f"), "Female",
    ifelse(tolower(sex) %in% c("male", "m"), "Male", NA_character_)
  )]
  if (anyNA(dt$sex)) stop("Sex must be Male/Female in input")
  dt[, age := as.numeric(age)]
  dt
}

radiomics_dt <- load_single_sample(opts$radiomics)

# ensure single sample
if (nrow(radiomics_dt) != 1) {
  stop("Each input CSV should contain exactly one row/sample.")
}

sample_id <- radiomics_dt$id[1]

organ_features <- radiomics_dt

organ_pred <- predict_organ_models(organ_features)
system_pred <- predict_system_models(organ_pred, cfg)
chest_pred <- predict_chest_models(system_pred)

raw_pred <- combine_predictions(organ_pred, system_pred, chest_pred)

params <- jsonlite::fromJSON("E:/ctdata/bioage_calculator/config/bias_baa_params.json")
corrected <- apply_bias_correction(raw_pred, params$bias)
final_pred <- apply_baa_residuals(corrected, params$baa)

output_list <- list(
  id = sample_id,
  age = final_pred$age[1],
  sex = final_pred$sex[1],
  organ = final_pred[, grep("^OrganAge", names(final_pred), value = TRUE), with = FALSE],
  system = final_pred[, grep("^SystemAge", names(final_pred), value = TRUE), with = FALSE],
  chest = final_pred[, grep("^ChestAge", names(final_pred), value = TRUE), with = FALSE],
  baa = final_pred[, grep("_BAA_train$", names(final_pred), value = TRUE), with = FALSE]
)

write_json(output_list, path = opts$output, auto_unbox = TRUE, pretty = TRUE, na = "null")
