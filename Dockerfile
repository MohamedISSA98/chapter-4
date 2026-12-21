FROM python:3.11-slim-buster
RUN pip3 install --upgrade pip && \
    pip3 install mlflow==3.0.0 "sqlalchemy==2.0.58" boto3 minio psycopg2-binary