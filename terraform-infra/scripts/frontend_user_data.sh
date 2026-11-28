
#!/bin/bash
set -euo pipefail

IMAGE_URI="${docker_image}"
CONTAINER_NAME="goal-tracker-frontend"

exec > >(tee -a /var/log/frontend-bootstrap.log) 2>&1

echo "Starting Frontend EC2 Bootstrap..."

apt-get update -y
apt-get install -y docker.io

systemctl enable docker
systemctl start docker

echo "Pulling frontend image..."
docker pull "$IMAGE_URI"

docker rm -f "$CONTAINER_NAME" || true

echo "Starting frontend application..."
docker run -d \
  --name "$CONTAINER_NAME" \
  --restart always \
  -p 80:80 \
  "$IMAGE_URI"

sleep 10

if docker ps --filter "name=$CONTAINER_NAME" --filter "status=running" | grep -q "$CONTAINER_NAME"; then
    echo "Frontend application started successfully."
else
    echo "Frontend container failed to start."
    docker logs "$CONTAINER_NAME" || true
    exit 1
fi

echo "Frontend EC2 Bootstrap Completed."
