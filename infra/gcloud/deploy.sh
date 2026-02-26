#!/bin/bash
set -e

PROJECT_ID="${GCP_PROJECT_ID:-your-project-id}"
REGION="${GCP_REGION:-us-central1}"
SERVICE_NAME="docs-summarizer-bot"

echo "Deploying Docs Summarizer Bot to GCP..."

# Enable APIs
gcloud services enable run.googleapis.com artifactregistry.googleapis.com aiplatform.googleapis.com storage.googleapis.com bigquery.googleapis.com --project=$PROJECT_ID

# Create Artifact Registry
gcloud artifacts repositories create $SERVICE_NAME \
    --repository-format=docker \
    --location=$REGION \
    --project=$PROJECT_ID \
    --quiet 2>/dev/null || true

# Create Cloud Storage bucket
gsutil mb -l $REGION gs://docs-summarizer-${PROJECT_ID} 2>/dev/null || true

# Build and push image
IMAGE_TAG="$REGION-docker.pkg.dev/$PROJECT_ID/$SERVICE_NAME/$SERVICE_NAME:latest"
gcloud builds submit --tag=$IMAGE_TAG --project=$PROJECT_ID

# Deploy to Cloud Run
gcloud run deploy $SERVICE_NAME \
    --image=$IMAGE_TAG \
    --platform=managed \
    --region=$REGION \
    --allow-unauthenticated \
    --project=$PROJECT_ID \
    --set-env-vars=GCP_PROJECT_ID=$PROJECT_ID

echo "Deployment complete!"
