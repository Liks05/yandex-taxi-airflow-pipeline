CREATE TABLE taxi_payment_summary
(
    `payment_type` String,
    `trip_count` Int64,
    `avg_fare` Float64,
    `avg_tips` Float64,
    `total_revenue` Float64
)
ENGINE = MergeTree
ORDER BY payment_type;
