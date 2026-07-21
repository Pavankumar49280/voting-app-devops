#!/bin/bash

set -e
set -x

REPO_URL="https://dev.azure.com/guntreddipavan49/project2/_git/project2"

rm -rf /tmp/temp_repo

git -c http.extraheader="AUTHORIZATION: bearer $SYSTEM_ACCESSTOKEN" \
    clone "$REPO_URL" /tmp/temp_repo

cd /tmp/temp_repo

git config user.name "Azure DevOps Pipeline"
git config user.email "azure-pipeline@example.com"

DEPLOYMENT_FILE="k8s-specifications/$1-deployment.yaml"

if [ ! -f "$DEPLOYMENT_FILE" ]; then
    echo "ERROR: File not found: $DEPLOYMENT_FILE"
    exit 1
fi

sed -i "s|image:.*|image: myrgis3.azurecr.io/$2:$3|g" \
    "$DEPLOYMENT_FILE"

git diff

git add "$DEPLOYMENT_FILE"

if git diff --cached --quiet; then
    echo "No changes to commit."
else
    git commit -m "Update Kubernetes manifest"

    git -c http.extraheader="AUTHORIZATION: bearer $SYSTEM_ACCESSTOKEN" \
        push
fi

cd /
rm -rf /tmp/temp_repo
