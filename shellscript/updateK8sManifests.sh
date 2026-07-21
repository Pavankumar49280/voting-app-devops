```bash
#!/bin/bash

set -e
set -x

# Azure DevOps repository URL
REPO_URL="https://dev.azure.com/guntreddipavan49/project1/_git/project1"

# Remove old temporary repository if it exists
rm -rf /tmp/temp_repo

# Clone repository using System.AccessToken
git -c http.extraheader="AUTHORIZATION: bearer $SYSTEM_ACCESSTOKEN" \
    clone "$REPO_URL" /tmp/temp_repo

# Navigate to cloned repository
cd /tmp/temp_repo

# Configure Git identity
git config user.name "Azure DevOps Pipeline"
git config user.email "azure-pipeline@example.com"

# Define Kubernetes deployment file
DEPLOYMENT_FILE="k8s-specifications/$1-deployment.yaml"

# Check whether deployment file exists
if [ ! -f "$DEPLOYMENT_FILE" ]; then
    echo "ERROR: File not found: $DEPLOYMENT_FILE"
    exit 1
fi

# Update Kubernetes container image
sed -i "s|image:.*|image: myrgis3.azurecr.io/$2:$3|g" \
    "$DEPLOYMENT_FILE"

# Display changes
git diff

# Stage changes
git add "$DEPLOYMENT_FILE"

# Commit only if there are changes
if git diff --cached --quiet; then
    echo "No Kubernetes manifest changes to commit."
else
    git commit -m "Update Kubernetes manifest image to $2:$3"

    # Push using System.AccessToken
    git -c http.extraheader="AUTHORIZATION: bearer $SYSTEM_ACCESSTOKEN" \
        push
fi

# Cleanup
cd /
rm -rf /tmp/temp_repo
```
