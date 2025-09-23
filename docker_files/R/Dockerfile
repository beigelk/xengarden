FROM rocker/r-base

# Install Python & tools
RUN apt-get update && apt-get install -y python3 python3-venv python3-pip

# Create virtual environment for radian
RUN python3 -m venv /opt/venv \
    && /opt/venv/bin/pip install radian

# Add radian to PATH
ENV PATH="/opt/venv/bin:$PATH"

# Install system dependencies needed for R packages like tidyverse
RUN apt-get update && apt-get install -y \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev \
    libharfbuzz-dev \
    libfribidi-dev \
    libfreetype6-dev \
    libpng-dev \
    libtiff5-dev \
    libjpeg-dev \
    libgit2-dev \
    libfontconfig1-dev \
    libcairo2-dev \
    && rm -rf /var/lib/apt/lists/*

# Install R packages
RUN R -e "install.packages(c( \
    'optparse', \
    'qs2', \
    'ragg', \
    'tidyverse', \
    'future', \
    'ggplot2', \
    'Seurat', \
    'arrow' \
    ))"
