## Анализ запросов

### Заросы
```
+---------------------------------------------------------------------------------------------------------------------------------------+
| QUERY PLAN                                                                                                                            |
|---------------------------------------------------------------------------------------------------------------------------------------|
| Gather Motion 2:1  (slice1; segments: 2)  (cost=0.00..431.12 rows=57 width=49) (actual time=0.282..0.283 rows=10 loops=1)             |
|   Merge Key: (sum(new_customers))                                                                                                     |
|   ->  Sort  (cost=0.00..431.10 rows=29 width=49) (actual time=0.105..0.106 rows=8 loops=1)                                            |
|         Sort Key: (sum(new_customers)) DESC                                                                                           |
:
+---------------------------------------------------------------------------------------------------------------------------------------+
| QUERY PLAN                                                                                                                            |
|---------------------------------------------------------------------------------------------------------------------------------------|
| Gather Motion 2:1  (slice1; segments: 2)  (cost=0.00..431.12 rows=57 width=49) (actual time=0.383..0.386 rows=10 loops=1)             |
|   Merge Key: (avg(roi))                                                                                                               |
|   ->  Sort  (cost=0.00..431.11 rows=29 width=49) (actual time=0.077..0.079 rows=8 loops=1)                                            |
|         Sort Key: (avg(roi)) DESC                                                                                                     |
|         Sort Method:  quicksort  Memory: 50kB                                                                                         |
|         Executor Memory: 52kB  Segments: 2  Max: 26kB (segment 0)                                                                     |
|         ->  HashAggregate  (cost=0.00..431.07 rows=29 width=49) (actual time=0.068..0.072 rows=8 loops=1)                             |
|               Group Key: campaign_id, campaign_name                                                                                   |
|               Extra Text: (seg0)   hash table(s): 1; chain length 2.0 avg, 2 max; using 8 of 32 buckets; total 0 expansions.          |
|                                                                                                                                       |
|               ->  Seq Scan on dm_sales_performance  (cost=0.00..431.01 rows=160 width=49) (actual time=0.012..0.034 rows=256 loops=1) |
| Optimizer: GPORCA                                                                                                                     |
| Planning Time: 1.724 ms                                                                                                               |
|   (slice0)    Executor memory: 33K bytes.                                                                                             |
| * (slice1)    Executor memory: 29K bytes avg x 2 workers, 29K bytes max (seg0).  Work_mem: 26K bytes max, 24K bytes wanted.           |
| Memory used:  128000kB                                                                                                                |
| Memory wanted:  248kB                                                                                                                 |
| Execution Time: 0.671 ms                                                                                                              |
+---------------------------------------------------------------------------------------------------------------------------------------+
EXPLAIN
+---------------------------------------------------------------------------------------------------------------------------------+
| QUERY PLAN                                                                                                                      |
|---------------------------------------------------------------------------------------------------------------------------------|
| Gather Motion 2:1  (slice1; segments: 2)  (cost=0.00..431.09 rows=57 width=57) (actual time=0.362..0.364 rows=10 loops=1)       |
|   ->  HashAggregate  (cost=0.00..431.07 rows=29 width=57) (actual time=0.127..0.132 rows=8 loops=1)                             |
|         Group Key: campaign_id, campaign_name                                                                                   |
|         Extra Text: (seg0)   hash table(s): 1; chain length 2.0 avg, 2 max; using 8 of 32 buckets; total 0 expansions.          |
|                                                                                                                                 |
|         ->  Seq Scan on dm_sales_performance  (cost=0.00..431.01 rows=160 width=56) (actual time=0.015..0.042 rows=256 loops=1) |
| Optimizer: GPORCA                                                                                                               |
| Planning Time: 2.680 ms                                                                                                         |
|   (slice0)    Executor memory: 30K bytes.                                                                                       |
| * (slice1)    Executor memory: 27K bytes avg x 2 workers, 28K bytes max (seg0).  Work_mem: 24K bytes max, 24K bytes wanted.     |
| Memory used:  128000kB                                                                                                          |
| Memory wanted:  224kB                                                                                                           |
| Execution Time: 0.584 ms                                                                                                        |
+---------------------------------------------------------------------------------------------------------------------------------+
EXPLAIN
+---------------------------------------------------------------------------------------------------------------------------------------+
| QUERY PLAN                                                                                                                            |
|---------------------------------------------------------------------------------------------------------------------------------------|
| Gather Motion 2:1  (slice1; segments: 2)  (cost=0.00..431.12 rows=57 width=49) (actual time=0.282..0.283 rows=10 loops=1)             |
|   Merge Key: (sum(new_customers))                                                                                                     |
|   ->  Sort  (cost=0.00..431.10 rows=29 width=49) (actual time=0.105..0.106 rows=8 loops=1)                                            |
|         Sort Key: (sum(new_customers)) DESC                                                                                           |
+---------------------------------------------------------------------------------------------------------------------------------------+
```

### Оптимизация
В целом все запросы выполняются эффективно, но сортировка проходит на местере -> перенести сортировку с мастера на ноды, если это станет проблемой

### Дистриьбьюция и партиционирование

дитрибьюция:  
Выбор id обусловлен равномерностью распределния id
партиционирование  
Выбор дат обусловлен простотой решения и предсказуемостью отсечки
