ARG ROCKER_VERSION=4.6.2@sha256:ab667f419a10edc60f95da38149644d6f9eea266216b51dcce1d4df9e36dfcd6

FROM rocker/rstudio:${ROCKER_VERSION}

LABEL org.opencontainers.image.source=https://github.com/timothee-bacri/Rstudio-docker

ARG MINIFORGE_PATH=/shared/miniforge
ARG MINIFORGE_VERSION=26.9.4-1

# Set dgpsi path version, BUILD ARG
# curl -sSL https://raw.githubusercontent.com/mingdeyu/dgpsi-R/refs/heads/master/R/initi_py.R | \
#            sed --silent '/devel/,$p' | \
#            grep --max-count 1 --only-matching --perl-regexp '^((?!#).)*env_name.*$' | \
#            grep --only-matching "['\"].*['\"]" | \
#            tr --delete "'" | tr --delete '"'
ARG DGPSI_FOLDER_NAME
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get -y --no-install-recommends install \
    # Generate SSH key for usage with git
    openssh-client \
    # To download files
    libcurl4-openssl-dev \
    # For convenience
    nano man-db curl wget cron finger bind9-dnsutils htop tree less && \
    apt-get -y upgrade && \
    apt-get -y clean && \
    apt-get -y autoremove --purge && \
    rm -rf /var/lib/apt/lists/* /tmp/*

## Miniconda only supports s390x and x86_64 (amd64) and aarch64 (arm64)
# Miniforge only supports ppc64le and x86_64 (amd64) and aarch64 (arm64)
# But rocker:rstudio only supports amd64 and arm64
# Miniforge is now the default used by dgpsi (https://github.com/conda-forge/miniforge#unix-like-platforms-macos-linux--wsl)
RUN mkdir "/shared"
RUN wget "https://github.com/conda-forge/miniforge/releases/download/${MINIFORGE_VERSION}/Miniforge3-${MINIFORGE_VERSION}-$(uname)-$(uname -m).sh" -O "/tmp/miniforge.sh"
RUN bash "/tmp/miniforge.sh" -b -p "${MINIFORGE_PATH}"
RUN rm -f "/tmp/miniforge.sh"
# source is only available in bash, not sh. Alternative: `. ${MINIFORGE_PATH}/etc/profile.d/conda.sh`
RUN ["/bin/bash", "-c", "source ${MINIFORGE_PATH}/etc/profile.d/conda.sh"]

COPY DESCRIPTION_* .
# Packages update once in a while. We (arbitrarily) update them by invalidating the cache monthly by updating DESCRIPTION
RUN Rscript -e "install.packages('pak')" && \
    # Rscript -e "pak::pkg_install('github::mingdeyu/dgpsi-R')" && \
    for description_file in DESCRIPTION_*; do \
        echo "NOW WORKING WITH THE DESCRIPTION FILE WITH NAME $description_file" && \
        # If description_file=DESCRIPTION, cp will fail
        [ "$description_file" != "DESCRIPTION" ] && cp "$description_file" DESCRIPTION; \
        echo "INSTALLING PACKAGES for $description_file" && \
        Rscript -e "pak::local_install_dev_deps(upgrade = TRUE)"; \
        echo "DELETING $description_file" && \
        rm -f DESCRIPTION "$description_file"; \
    done && \
    rm -rf /tmp/*

# Allow users with user id starting from 500 to login
RUN echo "auth-minimum-user-id=500" | tee -a /etc/rstudio/rserver.conf

# Allow GitHub Copilot integration (c.f. https://github.com/rocker-org/rocker-versioned2/issues/826)
# c.f. https://docs.posit.co/ide/user/ide/guide/tools/copilot.html#setup
RUN echo "copilot-enabled=1" | tee -a /etc/rstudio/rsession.conf

# Make conda command available to all
#ARG SPECIAL_PATH='$PATH' # do not interpolate $PATH, this is meant to update path in .bashrc
# export PATH="<MINIFORGE_PATH>/bin:$PATH"
#RUN echo "PATH=\"${MINIFORGE_PATH}/bin:${SPECIAL_PATH}\"" | tee -a /etc/environment
ENV PATH="${MINIFORGE_PATH}/bin:$PATH"

# dgpsi install says:
# To use the package properly, we need to update your R_LD_LIBRARY_PATH.
# Please manually add the following line to your ~/.bashrc:
# export R_LD_LIBRARY_PATH="/shared/miniforge/envs/dgp_si_R_2_6_0_9000/lib${R_LD_LIBRARY_PATH:+:${R_LD_LIBRARY_PATH}}"
# Deyu confirmed that it may lack some dependencies and cannot find the path to those dependencies in the conda env so the path has to be added manually to bash
#ARG SPECIAL_PATH='${R_LD_LIBRARY_PATH:+:${R_LD_LIBRARY_PATH}}'
#RUN echo "export R_LD_LIBRARY_PATH=\"${MINIFORGE_PATH}/envs/${DGPSI_FOLDER_NAME}/lib${SPECIAL_PATH}\"" | tee -a "/etc/bash.bashrc"
#RUN echo "R_LD_LIBRARY_PATH=\"${MINIFORGE_PATH}/envs/${DGPSI_FOLDER_NAME}/lib${R_LD_LIBRARY_PATH:+:${R_LD_LIBRARY_PATH}}\"" | tee -a /etc/environment

# Force using Ubuntu packages before Miniforge (sf requires Ubuntu libxml2 version 2.15.2, but Miniforge uses version 2.15.4 without xmlNanoHTTPCleanup)
ENV R_LD_LIBRARY_PATH="/usr/lib/x86_64-linux-gnu:/usr/lib/aarch64-linux-gnu:${MINIFORGE_PATH}/envs/${DGPSI_FOLDER_NAME}/lib"

# In rocker/r-ver, LD_LIBRARY_PATH is unset so R can't be found easily
#RUN echo 'LD_LIBRARY_PATH=/usr/local/lib/R/lib:${LD_LIBRARY_PATH}' | tee -a /etc/environment
ENV LD_LIBRARY_PATH="/usr/local/lib/R/lib${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}"

ENV TZ=Europe/London

# $R_HOME/etc/ldpaths is not called by /init, so Rstudio doesn't use it
# But env vars can be read by /init in /etc/s6/init/env/*
# RUN echo "${MINIFORGE_PATH}/envs/${DGPSI_FOLDER_NAME}/lib" | tee /etc/s6/init/env/R_LD_LIBRARY_PATH

#ARG SPECIAL_PATH='${R_LD_LIBRARY_PATH:+:${R_LD_LIBRARY_PATH}}'
#RUN echo "R_LD_LIBRARY_PATH=\"${MINIFORGE_PATH}/envs/${DGPSI_FOLDER_NAME}/lib${SPECIAL_PATH}\"" | tee -a "$R_HOME/etc/ldpaths"
#RUN echo "export R_LD_LIBRARY_PATH" | tee -a "$R_HOME/etc/ldpaths"

# Tell all R sessions about it (see details in reticulate:::find_conda())
# rocker/r-ver and rocker/rstudio are based on Debian directly, so R home is in /usr/local/lib/R/, not /etc/R/
RUN echo "options(reticulate.conda_binary = '${MINIFORGE_PATH}/bin/conda')" | tee -a "${R_HOME}/etc/Rprofile.site"
ENV RETICULATE_CONDA="${MINIFORGE_PATH}/bin/conda"

# Initialize dgpsi, and say yes to all prompts
RUN Rscript -e "readline<-function(prompt) {return('Y')};dgpsi::init_py()"

# # Downscaling uses all the magick disk cache -> increase it
# # This seems to not work when done before dgpsi::init_py()
# # https://stackoverflow.com/questions/31407010/cache-resources-exhausted-imagemagick
# RUN sed -E -i 's|  <policy domain="resource" name="disk" value="[0-9]GiB"/>|  <policy domain="resource" name="disk" value="8GiB"/>|' /etc/ImageMagick-*/policy.xml
# RUN grep '  <policy domain="resource" name="disk" value=' /etc/ImageMagick-*/policy.xml

# Users can run some apt commands
RUN groupadd rstudio-users

# Create users if needed, at runtime
# Run plumber in Exec form (https://docs.docker.com/reference/build-checks/json-args-recommended/)
COPY --chmod=110 docker_startup_manage_users.bash /docker_startup_manage_users.bash
COPY --chmod=110 docker_cmd.bash /docker_cmd.bash

RUN mkdir -p /var/log

CMD ["/docker_cmd.bash"]
