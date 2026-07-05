select
    PATIENT                           as patient_id,
    ENCOUNTER                         as encounter_id,
    cast(START as date)               as onset_date,
    cast(nullif(STOP, '') as date)    as resolved_date,
    CODE                              as condition_code,
    DESCRIPTION                       as description
from {{ source('synthea', 'conditions') }}
