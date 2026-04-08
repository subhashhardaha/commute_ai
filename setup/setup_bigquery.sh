#!/bin/bash

PROJECT_ID=$(gcloud config get-value project)
DATASET_NAME="mcp_traffic_data"
LOCATION="US"

# Generate bucket name if not provided
if [ -z "$1" ]; then
    BUCKET_NAME="gs://mcp-traffic-data-$PROJECT_ID"
    echo "No bucket provided. Using default: $BUCKET_NAME"
else
    BUCKET_NAME=$1
fi

echo "----------------------------------------------------------------"
echo "MCP Commute AI Setup"
echo "Project: $PROJECT_ID"
echo "Dataset: $DATASET_NAME"
echo "Bucket:  $BUCKET_NAME"
echo "----------------------------------------------------------------"

# 1. Create Bucket if it doesn't exist
echo "[1/2] Checking bucket $BUCKET_NAME..."
if gcloud storage buckets describe $BUCKET_NAME >/dev/null 2>&1; then
    echo "      Bucket already exists."
else
    echo "      Creating bucket $BUCKET_NAME..."
    gcloud storage buckets create $BUCKET_NAME --location=$LOCATION
fi

# 2. Upload Data
echo "[2/2] Uploading traffic data to $BUCKET_NAME..."
gcloud storage cp data/traffic_routes.csv $BUCKET_NAME

# 3. Create Dataset
echo "Creating Dataset '$DATASET_NAME'..."
if bq show "$PROJECT_ID:$DATASET_NAME" >/dev/null 2>&1; then
    echo "Dataset already exists. Skipping creation."
else    
    bq mk --location=$LOCATION --dataset "$PROJECT_ID:$DATASET_NAME"
    echo "Dataset created."
fi

# 4. Create Traffic Routes Table
echo "Setting up Table: traffic_routes..."
bq query --use_legacy_sql=false \
"CREATE OR REPLACE TABLE \`$PROJECT_ID.$DATASET_NAME.traffic_routes\` (
    query STRING OPTIONS(description='Query used for scraping routes'),
    way STRING OPTIONS(description='Name of the route or road'),
    distance_meters INT64 OPTIONS(description='Distance in meters'),
    distance_label STRING OPTIONS(description='Human-readable distance'),
    origin STRING OPTIONS(description='Origin location name'),
    origin_coordinates STRING OPTIONS(description='Origin latitude and longitude'),
    destination STRING OPTIONS(description='Destination location name'),
    destination_coordinates STRING OPTIONS(description='Destination latitude and longitude'),
    duration_min_minutes FLOAT64 OPTIONS(description='Minimum duration in minutes'),
    duration_max_minutes FLOAT64 OPTIONS(description='Maximum duration in minutes'),
    duration_minutes FLOAT64 OPTIONS(description='Average duration in minutes'),
    road_distance_timing STRING OPTIONS(description='Detailed timing along the route as JSON'),
    query_origin STRING OPTIONS(description='Origin from query'),
    query_destination STRING OPTIONS(description='Destination from query'),
    timestamp INT64 OPTIONS(description='Unix timestamp'),
    datetime_utc STRING OPTIONS(description='UTC datetime string')
)
OPTIONS(
    description='Detailed traffic routes and timing data scraped from Google Maps.'
);"

bq load --source_format=CSV --skip_leading_rows=1 --ignore_unknown_values=true --replace \
    "$PROJECT_ID:$DATASET_NAME.traffic_routes" "$BUCKET_NAME/traffic_routes.csv"

echo "----------------------------------------------------------------"
echo "Setup Complete!"
echo "----------------------------------------------------------------"