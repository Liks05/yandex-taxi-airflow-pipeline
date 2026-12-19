#filename=taxi_payment_summary.py
import os

from pyspark.sql import SparkSession
from pyspark.sql import functions as F


# Параметры подключения задаются в окружении драйвера Spark.
jdbc_host = os.environ["CLICKHOUSE_HOST"]
jdbc_port = os.environ.get("CLICKHOUSE_PORT", "8443")
jdbc_database = os.environ["CLICKHOUSE_DATABASE"]
jdbc_url = f"jdbc:clickhouse://{jdbc_host}:{jdbc_port}/{jdbc_database}?ssl=true"

spark = SparkSession.builder.appName("Taxi_analysis").getOrCreate()

try:
    df = spark.read.parquet("s3a://<S3_BUCKET>/project_04/taxi_data.parquet")

    # Каждая строка входного файла соответствует одной поездке.
    result_df = df.groupBy(F.col("payment_type")).agg(
        F.count("*").alias("trip_count"),
        F.avg(F.col("fare")).alias("avg_fare"),
        F.avg(F.col("tips")).alias("avg_tips"),
        F.sum(F.col("trip_total")).alias("total_revenue"),
    )

    # При повторной загрузке append сохраняет предыдущие строки.
    (
        result_df.write.format("jdbc")
        .option("url", jdbc_url)
        .option("user", os.environ["CLICKHOUSE_USER"])
        .option("password", os.environ["CLICKHOUSE_PASSWORD"])
        .option("dbtable", "taxi_payment_summary")
        .mode("append")
        .save()
    )
finally:
    spark.stop()
