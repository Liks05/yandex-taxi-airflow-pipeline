#filename=taxi_payment_summary_dag.py
from datetime import datetime

from airflow import DAG
from airflow.providers.amazon.aws.sensors.s3 import S3KeySensor
from airflow.providers.yandex.operators.dataproc import DataprocCreatePysparkJobOperator


with DAG(
    dag_id="taxi_payment_summary_dag",
    start_date=datetime(2026, 12, 1),
    schedule="@daily",
    catchup=False,
) as dag:
    # Проверяем наличие того же файла, который читает Spark.
    wait_for_input = S3KeySensor(
        task_id="data_s3_sensor",
        aws_conn_id="s3",
        bucket_name="<S3_BUCKET>",
        bucket_key="project_04/taxi_data.parquet",
        poke_interval=600,
        timeout=3600,
        mode="reschedule",
        wildcard_match=False,
    )

    run_taxi_summary = DataprocCreatePysparkJobOperator(
        task_id="run_taxi_payment_summary",
        cluster_id="<DATAPROC_CLUSTER_ID>",
        main_python_file_uri="s3a://<S3_BUCKET>/<USER_PREFIX>/jobs/taxi_payment_summary.py",
    )

    wait_for_input >> run_taxi_summary
