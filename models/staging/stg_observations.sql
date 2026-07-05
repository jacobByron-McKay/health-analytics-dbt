-- Observations are a tall table (one row per measurement). VALUE stays text
-- because it holds both numbers (e.g. body weight) and codes; a numeric copy is
-- provided for the rows that are genuinely numeric.
select
    PATIENT                          as patient_id,
    ENCOUNTER                        as encounter_id,
    cast(DATE as timestamp)          as observed_at,
    CODE                             as observation_code,
    DESCRIPTION                      as description,
    VALUE                            as value_text,
    try_cast(VALUE as double)        as value_numeric,
    UNITS                            as units
from {{ source('synthea', 'observations') }}
