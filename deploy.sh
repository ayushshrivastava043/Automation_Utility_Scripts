#!/bin/bash

if [ $# -eq 0 ]; then
  echo "Please provide a SHA256 hash as an argument."
  exit 1
fi

hash=$1

gcloud beta run deploy chat-backend-docker-india \
  --image=asia-south1-docker.pkg.dev/ecom-review-app/chat-backend/main/march@sha256:$hash \
  --set-env-vars=RUN_CONFIG=dev.yaml,mixpanel_token=656cf566a79b4397aa3fc3c974f164ad,shopify_server_url=https://verifast-external-1-sf-3sk4laujwq-uc.a.run.app,QDRANT_URL=https://5b0ca1b8-d527-4dce-bd21-99d67ab06b92.europe-west3-0.gcp.cloud.qdrant.io,QDRANT_API=usBfuMC3_V2qVYliXKPorpoqEvezhiCKk7TDMLOA9qjP-ebLR7hNwA \
  --set-cloudsql-instances=ecom-review-app:asia-south1:app-backend-db \
  --execution-environment=gen2 \
  --region=asia-south2 \
  --project=ecom-review-app \
  && gcloud run services update-traffic chat-backend-docker-india --to-latest
