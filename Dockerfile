# spatialecotyper-core — Spatial EcoTyper 运行时镜像（不含 R 包源码）
# 基底：ecoty-core（NMF、ComplexHeatmap、Seurat 栈）
# 叠加：spdep、pals、RANN
# SpatialEcoTyper R 包源码与 extdata 模型由 PVC 挂载：
#   SPATIALECOTYPER_DIR=/galaxy/server/database/config/spatialecotyper
#   同步脚本：TOOL-k8s/k8s/sync_local_spatialecotyper_to_galaxy_pvc.sh
#
# 构建示例：
#   cd /home/ubuntu/zhaoyiran/TOOL-Dockerfile/SpatialEcoTyper/spatialecotyper-core
#   docker build -t quay.io/1733295510/spatialecotyper-core:V1.0.1 .
#   docker tag quay.io/1733295510/spatialecotyper-core:V1.0.1 \
#     genaibase-cn-beijing.cr.volces.com/genaibase/spatialecotyper-core:v1
#   docker push genaibase-cn-beijing.cr.volces.com/genaibase/spatialecotyper-core:v1

FROM quay.io/1733295510/ecoty-core:V1.2

LABEL maintainer="1733295510 <1733295510@qq.com>"
LABEL org.opencontainers.image.title="spatialecotyper-core"
LABEL org.opencontainers.image.description="Spatial EcoTyper runtime (Seurat + spdep + NMF); package source on PVC."

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8
ENV SPATIALECOTYPER_DIR=/galaxy/server/database/config/spatialecotyper

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      libgdal-dev \
      libgeos-dev \
      libproj-dev \
      libudunits2-dev \
      libsqlite3-dev \
 && rm -rf /var/lib/apt/lists/*

RUN R -e "install.packages(c('spdep', 'pals', 'RANN', 'tidyr'), repos = 'https://cloud.r-project.org')"

RUN R -e "BiocManager::install('hdf5r', ask = FALSE, update = FALSE)"

RUN R -e " \
  suppressPackageStartupMessages({ \
    library(spdep); \
    library(pals); \
    library(RANN); \
    library(Seurat); \
    library(NMF); \
    library(ComplexHeatmap); \
  }); \
  cat('spatialecotyper-core OK (package source expected on PVC)\n') \
"

WORKDIR /work
