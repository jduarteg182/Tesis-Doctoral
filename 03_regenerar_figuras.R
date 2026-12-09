root <- 'fuentes'
out <- 'reproduccion_mapas'
dir.create(out,showWarnings=FALSE)
f <- readRDS(file.path(root,'20_FINAL_INTEGRATED_MODELS/stage47C_corrected_20260915T041414Z/47C_CORR_FINAL_INTEGRATED_MODELS_AND_PREDICTIONS.rds'))
d <- readRDS(file.path(root,'21_FINAL_PRODUCTS/stage47D_20260915T043218Z/47D_FINAL_THESIS_PRODUCTS.rds'))
PRED_MEXICO <- f$final_predictions
LOCALITIES <- d$localities
LOCALITIES$region_key <- tolower(iconv(LOCALITIES$region,to='ASCII//TRANSLIT'))
LOCALITIES$region_key <- gsub('[^a-z0-9]+',' ',LOCALITIES$region_key)
label_longitude <- function(x) paste0(abs(x),'\u00b0 O')
label_latitude <- function(x) paste0(x,'\u00b0 N')
SUITABILITY_COLORS <- c(
  "#0D0887",
  "#5B02A3",
  "#9A179B",
  "#CB4679",
  "#ED7953",
  "#FB9F3A",
  "#F0F921"
)


# ==============================================================================
# 47D-V2.9 MAPA BASE
# ==============================================================================

LAND <- sf::st_read('cartografia_base.geojson',quiet=TRUE)

LAND <- sf::st_make_valid(
  LAND
)


# ==============================================================================
# 47D-V2.10 FUNCION PARA OBTENER EXTENSION
# ==============================================================================

calculate_extent <- function(
    longitude,
    latitude,
    pad_x = 0.25,
    pad_y = 0.20
) {
  
  longitude <- longitude[
    is.finite(longitude)
  ]
  
  latitude <- latitude[
    is.finite(latitude)
  ]
  
  
  if (
    length(longitude) == 0L ||
    length(latitude) == 0L
  ) {
    
    stop(
      "No fue posible calcular una extension geografica."
    )
  }
  
  
  c(
    xmin = min(longitude) - pad_x,
    xmax = max(longitude) + pad_x,
    ymin = min(latitude) - pad_y,
    ymax = max(latitude) + pad_y
  )
}


# ==============================================================================
# 47D-V2.11 EXTENSION MEXICANA COMPLETA
# ==============================================================================

EXT_MEXICO <- calculate_extent(
  PRED_MEXICO$longitude,
  PRED_MEXICO$latitude,
  pad_x = 0.25,
  pad_y = 0.20
)


# ==============================================================================
# 47D-V2.12 EXTENSIONES REGIONALES DESDE LAS LOCALIDADES REALES
# ==============================================================================

get_region_extent <- function(
    region_pattern,
    pad_x,
    pad_y
) {
  
  idx <- grepl(
    region_pattern,
    LOCALITIES$region_key,
    fixed = TRUE
  )
  
  
  if (!any(idx)) {
    
    stop(
      paste0(
        "No se encontraron localidades para la region: ",
        region_pattern
      )
    )
  }
  
  
  calculate_extent(
    LOCALITIES$longitude[idx],
    LOCALITIES$latitude[idx],
    pad_x = pad_x,
    pad_y = pad_y
  )
}


EXT_TAM_VER <- get_region_extent(
  "tamaulipas veracruz",
  pad_x = 0.28,
  pad_y = 0.20
)


EXT_TAB_CAM <- get_region_extent(
  "tabasco campeche",
  pad_x = 0.30,
  pad_y = 0.18
)


EXT_YUC_QR <- get_region_extent(
  "yucatan quintana roo",
  pad_x = 0.35,
  pad_y = 0.20
)


# ==============================================================================
# 47D-V2.13 PREPARAR DATOS MEXICANOS POR ESPECIE
# ==============================================================================

TAL_MEXICO <- data.frame(
  longitude = as.numeric(
    PRED_MEXICO$longitude
  ),
  latitude = as.numeric(
    PRED_MEXICO$latitude
  ),
  suitability = as.numeric(
    PRED_MEXICO$Emerita_talpoida
  ),
  stringsAsFactors = FALSE
)


BEN_MEXICO <- data.frame(
  longitude = as.numeric(
    PRED_MEXICO$longitude
  ),
  latitude = as.numeric(
    PRED_MEXICO$latitude
  ),
  suitability = as.numeric(
    PRED_MEXICO$Emerita_benedicti
  ),
  stringsAsFactors = FALSE
)


# ==============================================================================
# 47D-V2.14 FUNCION DE MAPA MEXICANO
# ==============================================================================

make_mexico_map <- function(
    prediction_data,
    species_refit_column,
    extent_values,
    show_labels = TRUE,
    show_legend = TRUE,
    prediction_size = 2.2,
    label_size = 4.0
) {
  
  local_sub <- LOCALITIES[
    LOCALITIES$longitude >= extent_values["xmin"] &
      LOCALITIES$longitude <= extent_values["xmax"] &
      LOCALITIES$latitude >= extent_values["ymin"] &
      LOCALITIES$latitude <= extent_values["ymax"],
    ,
    drop = FALSE
  ]
  
  
  prediction_sub <- prediction_data[
    prediction_data$longitude >= extent_values["xmin"] &
      prediction_data$longitude <= extent_values["xmax"] &
      prediction_data$latitude >= extent_values["ymin"] &
      prediction_data$latitude <= extent_values["ymax"],
    ,
    drop = FALSE
  ]
  
  
  refit_sub <- local_sub[
    local_sub[[species_refit_column]],
    ,
    drop = FALSE
  ]
  
  
  p <- ggplot2::ggplot() +
    
    ggplot2::geom_sf(
      data = LAND,
      fill = "grey95",
      color = "grey50",
      linewidth = 0.28
    ) +
    
    ggplot2::geom_point(
      data = prediction_sub,
      ggplot2::aes(
        x = longitude,
        y = latitude,
        color = suitability
      ),
      shape = 15,
      size = prediction_size
    ) +
    
    ggplot2::geom_point(
      data = local_sub,
      ggplot2::aes(
        x = longitude,
        y = latitude
      ),
      shape = 21,
      size = 3.6,
      stroke = 0.9,
      fill = "white",
      color = "black"
    ) +
    
    ggplot2::geom_point(
      data = refit_sub,
      ggplot2::aes(
        x = longitude,
        y = latitude
      ),
      shape = 24,
      size = 4.5,
      stroke = 0.7,
      fill = "black",
      color = "white"
    ) +
    
    ggplot2::scale_color_gradientn(
      colours = SUITABILITY_COLORS,
      limits = c(
        0,
        1
      ),
      breaks = c(
        0,
        0.2,
        0.4,
        0.6,
        0.8,
        1
      ),
      name = "Favorabilidad\nambiental relativa"
    ) +
    
    ggplot2::coord_sf(
      xlim = c(
        extent_values["xmin"],
        extent_values["xmax"]
      ),
      ylim = c(
        extent_values["ymin"],
        extent_values["ymax"]
      ),
      expand = FALSE,
      clip = "on",
      default_crs = sf::st_crs(4326)
    ) +
    
    ggplot2::scale_x_continuous(
      labels = label_longitude
    ) +
    
    ggplot2::scale_y_continuous(
      labels = label_latitude
    ) +
    
    ggplot2::labs(
      title = NULL,
      subtitle = NULL,
      x = "Longitud",
      y = "Latitud"
    ) +
    
    ggplot2::theme_minimal(
      base_size = 12
    ) +
    
    ggplot2::theme(
      plot.title = ggplot2::element_blank(),
      plot.subtitle = ggplot2::element_blank(),
      axis.title = ggplot2::element_text(
        face = "bold",
        size = 12
      ),
      axis.text = ggplot2::element_text(
        color = "grey25",
        size = 10
      ),
      panel.grid.major = ggplot2::element_line(
        color = "grey85",
        linewidth = 0.35
      ),
      panel.grid.minor = ggplot2::element_blank(),
      legend.position = if (
        show_legend
      ) {
        "right"
      } else {
        "none"
      },
      legend.title = ggplot2::element_text(
        face = "bold",
        size = 10
      ),
      legend.text = ggplot2::element_text(
        size = 9
      ),
      plot.margin = ggplot2::margin(
        12,
        22,
        12,
        22
      )
    )
  
  
  if (
    show_labels &&
    nrow(local_sub) > 0L
  ) {
    
    p <- p +
      
      ggrepel::geom_text_repel(
        data = local_sub,
        ggplot2::aes(
          x = longitude,
          y = latitude,
          label = localidad
        ),
        size = label_size,
        seed = 4727,
        min.segment.length = 0,
        segment.color = "grey35",
        segment.size = 0.35,
        box.padding = 0.45,
        point.padding = 0.35,
        max.overlaps = Inf
      )
  }
  
  
  p
}


# ==============================================================================
# 47D-V2.15 MAPAS MEXICANOS DE E. TALPOIDA
# ==============================================================================

tal_mexico_full <- make_mexico_map(
  TAL_MEXICO,
  "talpoida_refit",
  EXT_MEXICO,
  show_labels = FALSE,
  show_legend = TRUE,
  prediction_size = 1.8
)


tal_mexico_tamver <- make_mexico_map(
  TAL_MEXICO,
  "talpoida_refit",
  EXT_TAM_VER,
  show_labels = TRUE,
  show_legend = TRUE,
  prediction_size = 2.8,
  label_size = 4.1
)


tal_mexico_tabcam <- make_mexico_map(
  TAL_MEXICO,
  "talpoida_refit",
  EXT_TAB_CAM,
  show_labels = TRUE,
  show_legend = TRUE,
  prediction_size = 3.0,
  label_size = 4.1
)


tal_mexico_yucqr <- make_mexico_map(
  TAL_MEXICO,
  "talpoida_refit",
  EXT_YUC_QR,
  show_labels = TRUE,
  show_legend = TRUE,
  prediction_size = 3.0,
  label_size = 4.1
)


# ==============================================================================


plots <- list(tal_mexico_full,tal_mexico_tamver,tal_mexico_tabcam,tal_mexico_yucqr,make_mexico_map(BEN_MEXICO,"benedicti_refit",EXT_MEXICO,FALSE,TRUE,1.8),make_mexico_map(BEN_MEXICO,"benedicti_refit",EXT_TAM_VER,TRUE,TRUE,2.8,4.1),make_mexico_map(BEN_MEXICO,"benedicti_refit",EXT_TAB_CAM,TRUE,TRUE,3,4.1),make_mexico_map(BEN_MEXICO,"benedicti_refit",EXT_YUC_QR,TRUE,TRUE,3,4.1))
for(i in 1:8) { p <- plots[[i]] + ggplot2::scale_color_gradientn(colours=SUITABILITY_COLORS,limits=c(0,0.5),breaks=seq(0,0.5,0.1),labels=c("0.0","0.1","0.2","0.3","0.4","\u22650.5"),oob=scales::squish,name="Favorabilidad\nambiental relativa"); ggplot2::ggsave(file.path(out,paste0("Figura_",i+11,"_escala_0_05.png")),p,width=if(i %in% c(1,5))13 else 10,height=if(i %in% c(1,5))7 else 8,dpi=300,bg="white") }
