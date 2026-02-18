# Mattermost Team Edition
# MediaServe International B.V.
# https://github.com/MediaServe/mattermost

FROM ubuntu:noble

SHELL ["/bin/bash", "-c"]
WORKDIR /opt/mattermost

# Copy Mattermost Team Edition packages
COPY ./mattermost /opt/mattermost
COPY ./config.json /opt/mattermost/config/config.json

# Configuration without user interaction
ENV DEBIAN_FRONTEND noninteractive

# Setting variables
ENV MM_CALLS_GROUP_CALLS_ALLOWED=true
ENV MM_LOGSETTINGS_ENABLEDIAGNOSTICS=false

# Prepare and install system packages
RUN apt update
RUN apt install -y -f curl nano iputils-ping expect telnet grep sed gnupg git wget ubuntu-minimal

# Upgrade other system packages
RUN apt dist-upgrade -y -f

# Clean up and configure the local timezone to use UTC time
RUN rm /var/lib/apt/lists/* -fr
RUN ln -fs /usr/share/zoneinfo/Etc/UTC /etc/localtime
RUN dpkg-reconfigure --frontend noninteractive tzdata

# Start the Mattermost service
CMD ["/opt/mattermost/bin/mattermost"]
