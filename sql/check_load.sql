-- Витрина в ClickHouse. Выполнять в базе, указанной в CLICKHOUSE_DATABASE.

-- 1. Результат выгрузки из DBeaver от 19.12.2026.
-- Без ORDER BY при следующем запросе порядок строк может измениться.
SELECT *
FROM taxi_payment_summary;

/*
payment_type|trip_count|avg_fare          |avg_tips            |total_revenue     |
------------+----------+------------------+--------------------+------------------+
Cash        |   1410155|11.194248598877067|0.003325194540318936|16971150.869999863|
Credit Card |   1108843|15.869293343229563|   3.477157157788922|23160130.960003342|
Dispute     |      1842|13.327953311617806|                 0.0|          27052.29|
No Charge   |     12843|13.535953437670331|  0.1256941524565911|184374.59000000003|
Prcard      |       968|11.172262396694215| 0.25764462809917354|11513.149999999998|
Unknown     |      5180| 11.79162804171493| 0.35713595983005136| 67725.07000000005|
Way2ride    |         3|               3.5|  0.7933333333333333|14.379999999999999|
Pcard       |       878| 9.833428246013668| 0.18314350797266515|           9175.55|
*/

-- 2. Проверка загрузки. За один запуск ожидается одна строка на способ оплаты.
-- Если summary_rows больше payment_types, в таблице есть повторяющиеся категории.
SELECT
    count(*) AS summary_rows,
    uniqExact(payment_type) AS payment_types,
    sum(trip_count) AS trips,
    round(sum(total_revenue), 2) AS trip_total_sum
FROM taxi_payment_summary;

/*
summary_rows|payment_types|trips  |trip_total_sum|
------------+-------------+-------+--------------+
           8|            8|2540712|   40431136.86|
*/

-- 3. Сравнение категорий для одной загрузки.
-- Доли рассчитаны по всем восьми строкам из первой таблицы.
SELECT
    payment_type,
    trip_count,
    round(100.0 * trip_count / nullIf(sum(trip_count) OVER (), 0), 2) AS trip_share_pct,
    round(avg_fare, 2) AS mean_fare,
    round(avg_tips, 4) AS mean_tips,
    round(total_revenue, 2) AS trip_total_sum,
    round(100.0 * total_revenue / nullIf(sum(total_revenue) OVER (), 0), 2) AS amount_share_pct
FROM taxi_payment_summary
ORDER BY trip_count DESC, payment_type;

/*
payment_type|trip_count|trip_share_pct|mean_fare|mean_tips|trip_total_sum|amount_share_pct|
------------+----------+--------------+---------+---------+--------------+----------------+
Cash        |   1410155|         55.50|    11.19|   0.0033|   16971150.87|           41.98|
Credit Card |   1108843|         43.64|    15.87|   3.4772|   23160130.96|           57.28|
No Charge   |     12843|          0.51|    13.54|   0.1257|     184374.59|            0.46|
Unknown     |      5180|          0.20|    11.79|   0.3571|      67725.07|            0.17|
Dispute     |      1842|          0.07|    13.33|   0.0000|      27052.29|            0.07|
Prcard      |       968|          0.04|    11.17|   0.2576|      11513.15|            0.03|
Pcard       |       878|          0.03|     9.83|   0.1831|       9175.55|            0.02|
Way2ride    |         3|          0.00|     3.50|   0.7933|         14.38|            0.00|
*/
