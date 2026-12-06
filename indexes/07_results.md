# Эксперимент 1: B-tree
| Показатель | До | После |
|---|---:|---:|
| План | Seq Scan | Bitmap Heap Scan + Bitmap Index Scan |
| Planning Time, мс | 0.660 | 0.770 |
| Execution Time, мс | 2.530 | 0.244 |
| Shared hit | 70 | 7 |
| Shared read | 0 | 2 |

Ускорение единичного замера 10,37 раза. Повторные замеры пока не проведены. Индексы 2 и 3 ещё не созданы.
