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

Describe how your workflow builds and pushes the image. 
On every push to main, my workflow checks out the code, logs in to Docker Hub using the DOCKERHUB_USERNAME and DOCKERHUB_TOKEN secrets, builds the Dockerfile for linux/amd64, and pushes the image to mmuskan24/clo835-app with two tags: the version (0.2 or 0.3) and the commit SHA.

Name the two secrets that you created.
DOCKERHUB_USERNAME
DOCKERHUB_TOKEN

## 2. The problems that you met

List each problem, then how you solved it. One short paragraph for each.

1.docker run failed with a container name conflict. A container named clo835-test already existed from an earlier run. I removed it with docker rm -f clo835-test and ran the command again.

2.curl -i asked for a Uri in PowerShell. In PowerShell, curl is an alias for Invoke-WebRequest, which does not accept -i. I used curl.exe instead, which runs the real curl.

3.The first GitHub Actions run failed. It was triggered by my initial commit, when the workflow and Dockerfile were still unfinished starter files and the Docker Hub secrets did not exist yet. After I completed the files, added the secrets, and pushed again, the next run succeeded.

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
Before the rollback, the Deployment clo835-app was running version 0.3, and all 3 Pods belonged to the ReplicaSet clo835-app-HASHA, which uses the image mmuskan24/clo835-app:0.3. The older ReplicaSet clo835-app-HASHB, which uses mmuskan24/clo835-app:0.2, was still kept but held 0 Pods. After I ran kubectl rollout undo, Kubernetes scaled clo835-app-HASHB back up to 3 Pods and scaled clo835-app-HASHA down to 0. The application response changed from the Version 0.3 message back to Hello world from the CLO835 class!, and the rollout history showed the restored revision under a new revision number.

## 5. Proof

Add a screenshot of the browser, on a node public address, for both versions.

| Version | Address | Screenshot |
|---|---|---|
| 0.2 | `http://<ip>:30000` | |
| 0.3 | `http://<ip>:30000` | |

**
Docker file **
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





