
#!/bin/bash

set -euo pipefail

# ==========================================
# CONFIGURATION
# ==========================================

AWS_REGION="${aws_region}"
AWS_ACCOUNT_ID="${aws_account_id}"
ECR_REPOSITORY="${ecr_repository}"
IMAGE_TAG="backend-latest"

ECR_REGISTRY="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
IMAGE_URI="${ECR_REGISTRY}/${ECR_REPOSITORY}:${IMAGE_TAG}"

CONTAINER_NAME="goal-tracker-backend"
BACKEND_PORT="8080"

# ==========================================
# LOGGING
# ==========================================

exec > >(tee -a /var/log/backend-bootstrap.log) 2>&1

echo "Starting Backend EC2 Bootstrap..."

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
# PULL BACKEND IMAGE
# ==========================================

echo "Pulling backend image..."

docker pull "$IMAGE_URI"

# ==========================================
# REMOVE OLD CONTAINER IF PRESENT
# ==========================================

docker rm -f "$CONTAINER_NAME" || true

# ==========================================
# RUN BACKEND CONTAINER
# ==========================================

echo "Starting backend application..."

docker run -d \
  --name "$CONTAINER_NAME" \
  --restart always \
  -p "${BACKEND_PORT}:${BACKEND_PORT}" \
  "$IMAGE_URI"

# ==========================================
# VERIFY CONTAINER
# ==========================================

sleep 10

if docker ps --filter "name=$CONTAINER_NAME" --filter "status=running" | grep -q "$CONTAINER_NAME"; then
    echo "Backend application started successfully."
else
    echo "Backend container failed to start."
    docker logs "$CONTAINER_NAME" || true
    exit 1
fi

echo "Backend EC2 Bootstrap Completed."
x