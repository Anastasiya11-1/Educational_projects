# Описание данных

## Источник

- **СУБД:** PostgreSQL (учебная база курса).
- **Период данных:** 01.01.2023 – 31.12.2024.

## Таблицы

### medtube_sales — факты продаж

| Поле | Тип | Описание |
|---|---|---|
| `date_of_sale` | date | Дата продажи, момент совершения сделки |
| `product_id` | int / varchar | Идентификатор продукта (ключ к `medtube_products`) |
| `quantity` | int | Количество проданного продукта |
| `sale_price` | numeric | Цена, по которой продукт был реализован |
| `total_sale_amount` | numeric | Общая сумма продажи |
| `region_id` | int / varchar | Идентификатор региона (ключ к геотаблицам) |
| `supplier_id` | int / varchar | Идентификатор поставщика (ключ к `medtube_suppliers`) |
| `customer_type_id` | int / varchar | Идентификатор типа покупателя (ключ к `medtube_customer`) |
| `sales_channel_id` | int / varchar | Идентификатор канала продажи (ключ к `medtube_channels`) |


### medtube_products — справочник продуктов

| Поле | Тип | Описание |
|---|---|---|
| `product_id` | int / varchar | Идентификатор продукта (PK) |
| `product_name` | varchar | Название продукта |
| `category` | varchar | Категория продукта |

### medtube_suppliers — справочник поставщиков

| Поле | Тип | Описание |
|---|---|---|
| `supplier_id` | int / varchar | Идентификатор поставщика (PK) |
| `supplier_name` | varchar | Название поставщика |

### medtube_customer — справочник типов покупателей

| Поле | Тип | Описание |
|---|---|---|
| `customer_type_id` | int / varchar | Идентификатор типа покупателя (PK) |
| `customer_type` | varchar | Тип покупателя (например, розничный или оптовый) |

### medtube_channels — справочник каналов продаж

| Поле | Тип | Описание |
|---|---|---|
| `sales_channel_id` | int / varchar | Идентификатор канала продажи (PK) |
| `sales_channel` | varchar | Канал продажи |

### geobi_region_name — геосправочник: названия регионов

| Поле | Тип | Описание |
|---|---|---|
| `region_id` | int / varchar | Идентификатор региона (PK) |
| `region_name` | varchar | Название региона |
| `population` | numeric | Численность населения региона |

### geobi_region_coord — геосправочник: геометрия регионов

| Поле | Тип | Описание |
|---|---|---|
| `region_id` | int / varchar | Идентификатор региона (PK) |
| `polygons` | geometry / varchar | Координаты границ региона — используются геочартом с заливкой территорий |

## Датасеты дашборда

В проекте используются два датасета DataLens, собранные на одном подключении:

| Датасет | Состав (таблицы) |
|---|---|
| **Продажи** | `medtube_sales` + `medtube_products` + `medtube_suppliers` + `medtube_customer` + `medtube_channels` + `geobi_region_name` |
| **Продажи — география** | `medtube_sales` + `geobi_region_name` + `geobi_region_coord` |

