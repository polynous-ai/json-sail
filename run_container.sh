#!/bin/bash

# Required environment variables:
#   LOG_ORIGIN    Log origin identifier
#   HOST          Target host address
#   PORT          Target port number
#   URI           Target URI path
#   PROJECT_NAME  Target claude code project name; if wildcard, send all project logs

show_usage() {
    echo "Usage: $0 <env_file> <log_folder> <db_folder>"
    echo ""
    echo "Arguments:"
    echo "  env_file      Path to environment file (e.g., .env, .env.dev, .env.prod)"
    echo "  log_folder    Host path to mount as log input directory"
    echo "  db_folder     Host path to mount as database output directory"
    echo ""
    echo "Example:"
    echo "  $0 .env /var/logs /var/db"
    echo "  $0 .env.production ./logs ./database"
}

if [ $# -ne 3 ]; then
    echo "Error: Incorrect number of arguments"
    echo ""
    show_usage
    exit 1
fi

ENV_FILE="$1"
LOG_FOLDER="$2"
DB_FOLDER="$3"

if [ ! -f "$ENV_FILE" ]; then
    echo "Error: Environment file '$ENV_FILE' not found"
    exit 1
fi

echo "Starting json-sail container with:"
echo "  Environment file: $ENV_FILE"
echo "  Log folder: $LOG_FOLDER -> /var/logs/app/"
echo "  Database folder: $DB_FOLDER -> /var/fluent-bit/state"

docker run --rm -it \
    --name json-sail \
    --env-file "$ENV_FILE" \
    -v "$LOG_FOLDER:/var/logs/app:ro" \
    -v "$DB_FOLDER:/var/fluent-bit/state:rw" \
    json-sail