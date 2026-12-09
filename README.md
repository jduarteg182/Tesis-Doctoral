# Datos y modelos de nicho de Emerita

Archivos analíticos de los modelos MaxEnt del capítulo 1 de la tesis de Julio Alberto Duarte Gutiérrez. Las predicciones se expresan como favorabilidad ambiental relativa.

## Contenido

- `presencias_calibracion_*.csv` contiene 192 presencias de *E. talpoida* y 5 de *E. benedicti*.
- `presencias_campo_*.csv` documenta las 2 y 6 celdas incorporadas posteriormente. Los ajustes finales reúnen 194 y 11 presencias.
- `fondo_original_*.csv`, `ENMeval_original_*.rds` y `modelo_reconstruido_*` contienen el fondo, las particiones y los modelos de evaluación.
- `predicciones_finales_3870_celdas.csv` y `modelos_finales_originales.rds` contienen las predicciones y objetos del reajuste corregido.
- `ROC_predicciones_*.csv`, `ROC_curvas_*.csv` y `ROC_verificacion_AUC.csv` permiten rastrear las curvas empíricas y contrastar sus AUC con los valores archivados.
- `figuras/` contiene la curva ROC (figura 7) y los ocho mapas mexicanos (figuras 12–19).
- `fuentes/` conserva archivos seleccionados de OBIS, auditoría, áreas de calibración, selección, evaluación externa y reajuste. El script original está incluido como registro histórico y contiene rutas de la computadora de origen.
- `DICCIONARIO_DATOS.csv` describe campos de los archivos principales. `MANIFIESTO_SHA256.csv` registra las huellas de integridad.

## Reproducción

En R 4.4.2, desde esta carpeta, ejecute:

```r
source("01_reconstruir_ROC.R", encoding = "UTF-8")
source("02_graficar_ROC.R", encoding = "UTF-8")
source("03_regenerar_figuras.R", encoding = "UTF-8")
```

Se requieren ENMeval 2.0.5.2, maxnet 0.1.4 y los paquetes registrados en `sessionInfo_reconstruccion.txt`, además de pROC, ggplot2, sf, ggrepel, patchwork y scales. Los scripts crean las carpetas `reproduccion_ROC` y `reproduccion_mapas`. Véase `COMPROBACION.txt` para el resultado de la ejecución en el entorno de trabajo.

Los AUC reconstruidos corresponden a la validación interna, no al ajuste final. La evaluación de *E. talpoida* reprodujo 9,952 puntos de fondo por partición, como en la rutina original de ENMeval 2.0.5.2. Para *E. benedicti* se utilizaron 10,000. Los datos de fondo no son ausencias verificadas.

Los mapas usan una escala común de 0 a 0.5. Las predicciones iguales o superiores a 0.5 comparten el color máximo; las predicciones originales no fueron truncadas. En *E. benedicti*, 3,334 de 3,870 celdas quedan en esa categoría gráfica.

## Alcance

El conjunto permite reconstruir los productos indicados desde los datos analíticos archivados. No incluye todos los rasters de origen ni pretende reproducir la cadena completa desde la descarga inicial de OBIS. La ubicación pública de GitHub y sus condiciones de acceso aún no se han establecido.

Referencias metodológicas: Sbrocco y Barber (2013), DOI 10.1890/12-1358.1; Phillips et al. (2006), DOI 10.1016/j.ecolmodel.2005.03.026; Phillips et al. (2017), DOI 10.1111/ecog.03049; Kass et al. (2021), DOI 10.1111/2041-210X.13628.
