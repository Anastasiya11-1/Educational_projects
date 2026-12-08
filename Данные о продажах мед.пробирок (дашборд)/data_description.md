# Описание данных

## Источник

- **СУБД:** PostgreSQL
- **Период данных:** 01.01.2023 – 31.12.2024.

## Таблицы

### medtube_sales — факты продаж

| Поле | Тип | Описание |
|---|---|---|
| `date_of_sale` | date | Дата продажи, момент совершения сделки |
| `product_id` | int | Идентификатор продукта |
| `quantity` | int | Количество проданного продукта |
| `sale_price` | numeric | Цена, по которой продукт был реализован |
| `total_sale_amount` | numeric | Общая сумма продажи |
| `region_id` | int | Идентификатор региона (ключ к геотаблицам) |
| `supplier_id` | int | Идентификатор поставщика |
| `customer_type_id` | int | Идентификатор типа покупателя |
| `sales_channel_id` | int | Идентификатор канала продажи |


### medtube_products — справочник продуктов

| Поле | Тип | Описание |
|---|---|---|
| `product_id` | int | Идентификатор продукта |
| `product_name` | varchar | Название продукта |
| `category` | varchar | Категория продукта |

### medtube_suppliers — справочник поставщиков

| Поле | Тип | Описание |
|---|---|---|
| `supplier_id` | int | Идентификатор поставщика |
| `supplier_name` | varchar | Название поставщика |

### medtube_customer — справочник типов покупателей

| Поле | Тип | Описание |
|---|---|---|
| `customer_type_id` | int | Идентификатор типа покупателя |
| `customer_type` | varchar | Тип покупателя (например, розничный или оптовый) |

### medtube_channels — справочник каналов продаж

| Поле | Тип | Описание |
|---|---|---|
| `sales_channel_id` | int | Идентификатор канала продажи |
| `sales_channel` | varchar | Канал продажи |

### geobi_region_name — геосправочник: названия регионов

| Поле | Тип | Описание |
|---|---|---|
| `region_id` | int | Идентификатор региона |
| `region_name` | varchar | Название региона |

### geobi_region_coord — геосправочник: геометрия регионов

| Поле | Тип | Описание |
|---|---|---|
| `region_id` | int | Идентификатор региона |
| `polygons` | geopolygon | Координаты границ региона |

## Датасеты дашборда

В проекте используются два датасета DataLens, собранные на одном подключении:

| Датасет | Состав (таблицы) |
|---|---|
| **Продажи** | `medtube_sales` + `medtube_products` + `medtube_suppliers` + `medtube_customer` + `medtube_channels` + `geobi_region_name` |
| **Продажи — география** | `medtube_sales` + `geobi_region_name` + `geobi_region_coord` |

