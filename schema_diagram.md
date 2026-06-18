# Olist Database Schema

Entity-relationship diagram for the normalized Olist e-commerce database.
Rendered automatically by GitHub when viewed in this repo.

```mermaid
erDiagram
  CUSTOMERS ||--o{ ORDERS : places
  ORDERS ||--o{ ORDER_ITEMS : contains
  ORDERS ||--o{ ORDER_PAYMENTS : "paid via"
  ORDERS ||--o{ ORDER_REVIEWS : receives
  PRODUCTS ||--o{ ORDER_ITEMS : "sold as"
  SELLERS ||--o{ ORDER_ITEMS : sells
  PRODUCTS }o--|| CATEGORY_TRANSLATION : "categorized by"

  CUSTOMERS {
    string customer_id PK
    string customer_unique_id
    string customer_city
    string customer_state
  }
  ORDERS {
    string order_id PK
    string customer_id FK
    string order_status
    datetime order_purchase_timestamp
  }
  ORDER_ITEMS {
    string order_id FK
    int order_item_id
    string product_id FK
    string seller_id FK
    float price
    float freight_value
  }
  ORDER_PAYMENTS {
    string order_id FK
    int payment_sequential
    string payment_type
    float payment_value
  }
  ORDER_REVIEWS {
    string review_id
    string order_id FK
    int review_score
  }
  PRODUCTS {
    string product_id PK
    string product_category_name
  }
  SELLERS {
    string seller_id PK
    string seller_state
  }
  CATEGORY_TRANSLATION {
    string product_category_name PK
    string product_category_name_english
  }
```

## Notes on the schema

- **`customer_id` vs `customer_unique_id`**: Olist assigns a new `customer_id`
  per order, but `customer_unique_id` stays stable per real-world person.
  All customer-level analysis (repeat purchase rate, RFM, churn) groups by
  `customer_unique_id`.
- **`order_items` and `order_payments`** are one-to-many with `orders` — a
  single order can contain multiple items and be split across multiple
  payments.
- **`order_reviews.review_id` is not globally unique** in the raw data (a
  small number of review IDs are reused across different orders), so its
  real primary key is the composite `(review_id, order_id)`.
