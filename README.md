# mattermost-build
Environment to change, build and run Mattermost Team Edition in Docker

## License and disclaimer

These instructions are for educational usage only. You are using Mattermost source code, the license can be found here: https://github.com/mattermost/mattermost/blob/master/LICENSE.txt

In this project is a patch included to remove the license warning from Mattermost by changing the source code. This does not mean that you own a Mattermost license. Make changes to the source code at your own discretion. The only purpose of these instructions are to help you out with building your own Mattermost Team Edition packages and to run them in Docker.

## Installation and upgrading

Warning: during these instructions we will remove existing Docker containers, please read carefully and continue only if you know what you are doing.

```bash
git clone https://github.com/MediaServe/mattermost-build
cd mattermost-build
git submodule update --init --recursive

# Set the Mattermost version and choose a random password
VERSION=$(cat VERSION)
PASSWORD=bjVgsK74az9Aj9py
```

Clean up from the last build if this is not your first build.

```bash
# Remove the old Mattermost packages
rm -fr package
( cd mattermost; rm -fr mattermost )

# Stop and remove the Mattermost docker if it exists
sudo docker rm -f mattermost
```

Prepare your Docker environment.

```bash
# Make sure Docker is installed
sudo apt install docker.io

# Create a Docker network for Mattermost and PostgreSQL
sudo docker network create -d bridge mattermost

# Get the latest images from Docker hub
sudo docker pull ubuntu:noble
sudo docker pull postgres:18
```

Prepare the PostgreSQL database for Mattermost.

```bash
# Start a PostgreSQL container
sudo docker run -it \
 --name postgres \
 --network mattermost \
 --restart=unless-stopped \
 --log-opt max-size=16m \
 -e POSTGRES_PASSWORD=${PASSWORD} \
postgres:18

# Detach from console using Ctrl-PQ once the server has been started successfully (database system is ready to accept connections)

# Connect to PostgreSQL
sudo docker run -it \
 --name psql \
 --network mattermost \
 --rm \
 --log-opt max-size=16m \
postgres:18 psql -h postgres -U postgres

# Use the same password to get access
# Prepare the Mattermost database

CREATE DATABASE mattermost;
CREATE USER mmuser WITH PASSWORD 'bjVgsK74az9Aj9py';
GRANT ALL ON DATABASE mattermost TO mmuser;
ALTER DATABASE mattermost OWNER TO mmuser;
GRANT USAGE, CREATE ON SCHEMA PUBLIC TO mmuser;

# Logout and remove the container using Ctrl-D
# You can always get access again by creating the same psql container again
```

Build the Mattermost Team Edition packages.

```bash
# Checkout the submodule at the right version tag
( cd src; git checkout v${VERSION} )

# Apply any patches
( cd src; git apply ../patches/*.patch )

# Create a build tag
( cd src; echo "${VERSION}-mediaserve~$(git rev-parse --short HEAD)" > ../BUILD )

# Build the Docker image to create the Mattermost packages
sudo docker build -t mattermost-build:${VERSION} .

# Create a directory for the package and build the patched Mattermost package from source
mkdir ./package
sudo docker run --rm -it -v ./package:/app/package mattermost-build:${VERSION}
```

The package should now be available in the `./package` directory and we can clean up the build environment.

```bash
ls -lsh ./package

# Clean up the Mattermost build container if the package has been built successfully
sudo docker rmi mattermost-build:${VERSION}
```

Finally we can extract the files and create the Mattermost container to run Mattermost Team Edition on your server.

```bash
cd mattermost

# First make sure the PostgreSQL password in the config.json file matches your chosen password
# See documentation online here https://docs.mattermost.com/administration-guide/configure/configuration-settings.html
sensible-editor config.json

# Extract the files from the Mattermost Team Edition package
tar -zxf ../package/mattermost-team-linux-amd64.tar.gz

# Build the Mattermost Team Edition Docker image
sudo docker build -t mattermost:${VERSION} .

# Now run the Mattermost server
sudo docker run -it \
 --name mattermost \
 --network mattermost \
 --restart=unless-stopped \
 --log-opt max-size=16m \
 -p 8065:8065 \
mattermost:${VERSION}

# Detach from the container with Ctrl-PQ once Mattermost has been started successfully
```

Configuration

```bash
# Use mmctl commands from the Docker host directly
sudo docker exec -it mattermost /opt/mattermost/bin/mmctl version
```

You should now be able to access Mattermost in the browser: http://localhost:8065/

## Running in production

Please notice that these instructions are just a base installation. You should make proper backups of both the Mattermost files and the PostgreSQL database. Make sure you set the configuration file correctly. For security I would highly recommend to keep your Docker host in a private network and use a reverse HTTP proxy (nginx) to get remote access. Read the official documentation here: https://docs.mattermost.com/install/config-proxy-nginx.html

## Customizing Mattermost source code

You could make additional changes to the source code if you wish. Make sure to check the license first. After checking out the latest version from the Mattermost source, you can make any changes. Use `git diff` to store these changes in the `patches` directory so you can apply them again next time after upgrading to a newer version.
