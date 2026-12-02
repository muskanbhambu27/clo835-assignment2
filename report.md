# CLO835 Assignment 2 — report

The report is mandatory. Keep it short. Write what you met, not a tutorial.

| | |
|---|---|
| Name | Muskan |
| Student ID | 135054252 |
| Language chosen | Python |
| Docker Hub image | mmuskan24/clo835-app |
| Your repository | https://github.com/muskanbhambu27/clo835-assignment2 |

## 1. The pipeline

Describe how your workflow builds and pushes the image. Name the two secrets
that you created.
DOCKERHUB_USERNAME
DOCKERHUB_TOKEN

## 2. The problems that you met

List each problem, then how you solved it. One short paragraph for each.

1.
2.
3.

## 3. The rollout

Give the output of these three commands, after you released version 0.3.

```
kubectl rollout history deployment/<name>
kubectl get rs
kubectl get pods -o wide
```

## 4. The rollback

Explain what changed after `kubectl rollout undo`. Say which ReplicaSet held
the Pods before, and which one holds them after.

## 5. Proof

Add a screenshot of the browser, on a node public address, for both versions.

| Version | Address | Screenshot |
|---|---|---|
| 0.2 | `http://<ip>:30000` | |
| 0.3 | `http://<ip>:30000` | |

**
Docker file **
# CLO835 Assignment 2 - Dockerfile for the Python starter app
# Requirements:
#   - the image runs the app and serves on port 8080.
#   - the image must run on linux/amd64 (Kubernetes nodes are x86_64).
FROM python:3.12-slim
WORKDIR /app
COPY apps/python/app.py /app/app.py
EXPOSE 8080
CMD ["python", "app.py"]



docker.yml
name: Build and Push Docker Image
on:
  push:
    branches: [main]
jobs:
  docker:
    runs-on: ubuntu-latest
    steps:
      - name: Check out the code
        uses: actions/checkout@v4
      - name: Set up Docker Buildx
        uses: docker/setup-buildx-action@v3

     - name: Log in to Docker Hub
        uses: docker/login-action@v3
        with:
          username: ${{ secrets.DOCKERHUB_USERNAME }}
          password: ${{ secrets.DOCKERHUB_TOKEN }}
      - name: Build and push the image
        uses: docker/build-push-action@v6
        with:
          context: .
          file: ./Dockerfile
          platforms: linux/amd64
          push: true
          tags: |
            ${{ secrets.DOCKERHUB_USERNAME }}/clo835-app:0.2
            ${{ secrets.DOCKERHUB_USERNAME }}/clo835-app:${{ github.sha }}




**deployment.yaml**
apiVersion: apps/v1
kind: Deployment
metadata:
  name: clo835-app
spec:
  replicas: 3
  selector:
    matchLabels:
      app: clo835-app
  template:
    metadata:
      labels:
        app: clo835-app
    spec:
      containers:
        - name: clo835-container
          image: mmuskan24/clo835-app:0.2
          ports:
            - containerPort: 8080


**service.yaml**
apiVersion: v1
kind: Service
metadata:
  name: clo835-service
spec:
  type: NodePort
  selector:
    app: clo835-app
  ports:
    - port: 80
      targetPort: 8080
      nodePort: 30000





