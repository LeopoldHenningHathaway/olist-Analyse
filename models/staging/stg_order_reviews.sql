select
    review_id,
    order_id,
    {{ to_int('review_score') }}                         as review_score,
    review_comment_title                                 as comment_title,
    review_comment_message                               as comment_message,
    try_cast(review_creation_date as datetime2(0))       as created_at,
    try_cast(review_answer_timestamp as datetime2(0))    as answered_at
from {{ source('olist_raw', 'order_reviews') }}
