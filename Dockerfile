# Mattermost Build
# MediaServe International B.V.
# https://github.com/MediaServe/mattermost-build

FROM ubuntu:noble

SHELL ["/bin/bash", "-c"]
WORKDIR /app

# Copy Mattermost source files and build script
COPY ./src/ ./src/
COPY ./build.sh ./
COPY ./VERSION ./
COPY ./BUILD ./

# Configuration without user interaction
ENV DEBIAN_FRONTEND=noninteractive

# Setting variables
ENV NVM_DIR="/root/.nvm"
ENV PATH="$NVM_DIR/default/bin:$PATH"

# Prepare and install system packages
RUN apt update
RUN apt install -y -f curl nano iputils-ping expect telnet grep sed gnupg golang-go build-essential git python3

# Use upstream MySQL packages
RUN apt-key adv --keyserver keyserver.ubuntu.com --recv-keys B7B3B788A8D3785C
RUN curl -LO https://dev.mysql.com/get/mysql-apt-config_0.8.36-1_all.deb
RUN apt install -y -f ./mysql-apt-config_0.8.36-1_all.deb
RUN apt update
RUN apt install -y -f mysql-client

# Upgrade other system packages
RUN apt dist-upgrade -y -f

# Install NodeJS
RUN curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash && . "$NVM_DIR/nvm.sh" && nvm install 22 && ln -s "$NVM_DIR/versions/node/$(nvm current)" "$NVM_DIR/default"

# Clean up and configure the local timezone to use UTC time
RUN rm /var/lib/apt/lists/* ./mysql-apt-config_0.8.36-1_all.deb -fr
RUN ln -fs /usr/share/zoneinfo/Etc/UTC /etc/localtime
RUN dpkg-reconfigure --frontend noninteractive tzdata

# Build Mattermost packages
CMD ["/app/build.sh"]
