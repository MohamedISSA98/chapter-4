# Design a Machine Learning System (From Scratch) Chapter 4
## Getting Started

This project uses [uv](https://docs.astral.sh/uv/) to manage the virtual environment and dependencies.

Install uv if you don't already have it:
```
curl -LsSf https://astral.sh/uv/install.sh | sh
```

Create the virtual environment and install all the requirements by running
```
uv sync
```

Activate the virtual environment
```
source .venv/bin/activate
```

Any command can also be run directly inside the environment without activating it, e.g.
```
uv run python scripts/push_feature_store_config_to_minio.py --help
```
### Mlflow

Deploy MLFlow and MinIO(part of Kubeflow) by following instructions in the appendix. At the time of writing this book we are using mlflow version 2.6.0

Please create an empty bucket in MinIO called mlflow-datasets

Port forward to mlflow service before running the notebook data_exploration_and_model_training.ipynb



## Feast
Install MinIO and Redis as specified in the Appendix  
feature_store.yaml reads the redis password from the REDIS_PASSWORD environment variable  
Also move the datasets in feast/feature_data to minio bucket feature-data-sets  

Before running the `uv run feast apply` command please set the following environment variables
```
export AWS_SECRET_ACCESS_KEY=minio123 
export AWS_ACCESS_KEY_ID=minio
export FEAST_S3_ENDPOINT_URL=http://127.0.0.1:9100
export AWS_ENDPOINT_URL=http://127.0.0.1:9100
export REDIS_PASSWORD=$(kubectl get secret --namespace redis redis-deployment -o jsonpath="{.data.redis-password}" | base64 -d)
```
Also ensure you are port forwarding to MinIO and Redis. MinIO (served by SeaweedFS in Kubeflow) is forwarded to local port 9100, because VS Code's Jupyter kernels occupy ports 9000-9004:
```
kubectl port-forward svc/minio-service -n kubeflow 9100:9000
```

You can run Feast materialization by running the following command
```
START_TIME="2022-09-16T00:00:00"
END_TIME="2023-09-17T00:00:00"
uv run feast materialize $START_TIME $END_TIME
```
**Please ensure you have run Feast Materialization before continuing to further chapters**  

Once feast apply and feast materialize have run you can try retrieving historicalfeatures by running `uv run python feast_retrieval/retrieve_features.py`, and online features by running `uv run python feast_retrieval/retrieve_online_features.py`.   

Can also try `uv run feast serve` and `uv run feast ui` commands  

To move the feature store yaml to Minio please run the following command  
```
uv run python scripts/push_feature_store_config_to_minio.py --bucket-name=feature-registry --minio-endpoint=127.0.0.1:9100 --access-key=minio --secret-key=minio123 --insecure --feature-store-path feast/feature_store.yaml
```