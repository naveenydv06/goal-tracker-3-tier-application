
#!/bin/bash
set -euo pipefail

IMAGE_URI="${docker_image}"
CONTAINER_NAME="goal-tracker-backend"
BACKEND_PORT="8080"

exec > >(tee -a /var/log/backend-bootstrap.log) 2>&1

echo "Starting Backend EC2 Bootstrap..."

apt-get update -y
apt-get install -y docker.io

systemctl enable docker
systemctl start docker

echo "Pulling backend image..."
docker pull "$IMAGE_URI"

docker rm -f "$CONTAINER_NAME" || true

echo "Starting backend application..."
docker run -d \
  --name "$CONTAINER_NAME" \
  --restart always \
  -p "$${BACKEND_PORT}:$${BACKEND_PORT}" \
  "$IMAGE_URI"

sleep 10

if docker ps --filter "name=$CONTAINER_NAME" --filter "status=running" | grep -q "$CONTAINER_NAME"; then
    echo "Backend application started successfully."
else
    echo "Backend container failed to start."
    docker logs "$CONTAINER_NAME" || true
    exit 1
fi

echo "Backend EC2 Bootstrap Completed."
