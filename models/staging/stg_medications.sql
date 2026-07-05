select
    PATIENT                             as patient_id,
    ENCOUNTER                           as encounter_id,
    cast(START as timestamp)            as started_at,
    cast(nullif(STOP, '') as timestamp) as stopped_at,
    CODE                                as medication_code,
    DESCRIPTION                         as description,
    cast(TOTALCOST as double)           as total_cost
from {{ source('synthea', 'medications') }}
