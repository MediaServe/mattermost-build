#!/bin/bash

# Get the current build version
BUILD=$(cat BUILD)

# Prepare the Mattermost webapp
cd /app/src/webapp
npm install

# Build the server
cd /app/src/server
make build BUILD_NUMBER="${BUILD}"
make package

# Copy the package files to the bind directory
cp --update=none /app/src/server/dist/* /app/package/
