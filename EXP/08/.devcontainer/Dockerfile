# Base image pulled via DaoCloud China mirror (identical to jupyter/pyspark-notebook:latest, Spark 3.5.0)
FROM docker.m.daocloud.io/jupyter/pyspark-notebook:latest

# Switch to root to install system packages
USER root

# Conda environment name and Python version (matching base Python 3.11)
ARG conda_env=vscode_pyspark
ARG py_ver=3.11

# Set environment variables so Driver and Workers use the exact same Python 3.11 environment
ENV SPARK_HOME=/usr/local/spark \
    PYSPARK_PYTHON=/opt/conda/envs/${conda_env}/bin/python \
    PYSPARK_DRIVER_PYTHON=/opt/conda/envs/${conda_env}/bin/python \
    DEBIAN_FRONTEND=noninteractive

# Switch APT to USTC mirror with ForceIPv4 and install network diagnostic tools
RUN if [ -f /etc/apt/sources.list ]; then \
        sed -i 's/archive.ubuntu.com/mirrors.ustc.edu.cn/g' /etc/apt/sources.list && \
        sed -i 's/security.ubuntu.com/mirrors.ustc.edu.cn/g' /etc/apt/sources.list; \
    fi && \
    apt-get clean && \
    apt-get -o Acquire::ForceIPv4=true update && \
    apt-get -o Acquire::ForceIPv4=true install -y --no-install-recommends \
        iputils-ping \
        net-tools \
    && rm -rf /var/lib/apt/lists/*

# Create necessary Spark directories and set permissions
RUN mkdir -p /usr/local/spark/logs /usr/local/spark/work /home/jovyan/spark-logs && \
    chown -R 1000:100 /usr/local/spark /home/jovyan/spark-logs && \
    chmod -R 777 /usr/local/spark/logs /usr/local/spark/work

# Setup conda environment with mamba via USTC conda-forge mirror
RUN mamba create --yes --override-channels \
    -c https://mirrors.ustc.edu.cn/anaconda/cloud/conda-forge \
    -p "/opt/conda/envs/${conda_env}" \
    python=${py_ver} \
    ipython \
    ipykernel \
    && mamba clean --all -f -y \
    && echo "conda activate ${conda_env}" >> /home/jovyan/.bashrc \
    && echo "conda activate ${conda_env}" >> /root/.bashrc

# Install lightweight Python packages via Aliyun PyPI mirror and link bundled Spark 3.5.0 Python/Py4J via .pth
RUN "/opt/conda/envs/${conda_env}/bin/pip" install \
    --no-cache-dir \
    -i https://mirrors.aliyun.com/pypi/simple \
    findspark \
    requests \
    pandas \
    && /opt/conda/bin/pip install \
        --no-cache-dir \
        -i https://mirrors.aliyun.com/pypi/simple \
        findspark \
        requests \
    && PY4J_ZIP=$(ls /usr/local/spark/python/lib/py4j-*-src.zip | head -n 1) \
    && printf "/usr/local/spark/python\n%s\n" "${PY4J_ZIP}" > "/opt/conda/envs/${conda_env}/lib/python${py_ver}/site-packages/spark.pth" \
    && printf "/usr/local/spark/python\n%s\n" "${PY4J_ZIP}" > "/opt/conda/lib/python3.11/site-packages/spark.pth" \
    && "/opt/conda/envs/${conda_env}/bin/python" -m ipykernel install \
        --prefix=/opt/conda \
        --name "${conda_env}" \
        --display-name "Python (${conda_env})" \
    && chown -R 1000:100 "/opt/conda/envs/${conda_env}"

# Switch back to notebook user
USER jovyan

EXPOSE 8888 7077 8080 4040

# Set working directory
WORKDIR /home/jovyan/code
