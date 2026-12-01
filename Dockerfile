# CLO835 Assignment 2 - Dockerfile for the Python starter app
# Requirements:
#   - the image runs the app and serves on port 8080.
#   - the image must run on linux/amd64 (Kubernetes nodes are x86_64).

FROM python:3.12-slim
WORKDIR /app
COPY apps/python/app.py /app/app.py
EXPOSE 8080
CMD ["python", "app.py"]