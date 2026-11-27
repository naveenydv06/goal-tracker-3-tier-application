
#!/bin/bash

set -euo pipefail

# ==========================================
# CONFIGURATION
# ==========================================

AWS_REGION="${aws_region}"
AWS_ACCOUNT_ID="${aws_account_id}"
ECR_REPOSITORY="${ecr_repository}"
IMAGE_TAG="frontend-latest"
 
ECR_REGISTRY="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
IMAGE_URI="${ECR_REGISTRY}/${ECR_REPOSITORY}:${IMAGE_TAG}"

CONTAINER_NAME="goal-tracker-frontend"

# ==========================================
# LOGGING
# ==========================================

exec > >(tee -a /var/log/frontend-bootstrap.log) 2>&1

echo "Starting Frontend EC2 Bootstrap..."

# ==========================================
# INSTALL DOCKER
# ==========================================

dnf update -y

dnf install -y docker awscli

systemctl enable docker
systemctl start docker

# ==========================================
# AUTHENTICATE WITH AWS ECR
# ==========================================

echo "Logging into Amazon ECR..."

aws ecr get-login-password \
  --region "$AWS_REGION" \
  | docker login \
      --username AWS \
      --password-stdin "$ECR_REGISTRY"

# ==========================================
# PULL FRONTEND IMAGE
# ==========================================

echo "Pulling frontend image..."

docker pull "$IMAGE_URI"

# ==========================================
# REMOVE OLD CONTAINER IF PRESENT
# ==========================================

docker rm -f "$CONTAINER_NAME" || true

# ==========================================
# RUN FRONTEND CONTAINER
# ==========================================

echo "Starting frontend application..."

docker run -d \
  --name "$CONTAINER_NAME" \
  --restart always \
  -p 80:80 \
  "$IMAGE_URI"

# ==========================================
# VERIFY CONTAINER
# ==========================================

sleep 10

if docker ps --filter "name=$CONTAINER_NAME" --filter "status=running" | grep -q "$CONTAINER_NAME"; then
    echo "Frontend application started successfully."
else
    echo "Frontend container failed to start."
    docker logs "$CONTAINER_NAME" || true
    exit 1
fi

echo "Frontend EC2 Bootstrap Completed."
