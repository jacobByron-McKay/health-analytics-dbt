select
    Id                                  as encounter_id,
    PATIENT                             as patient_id,
    ORGANIZATION                        as organization_id,
    cast(START as timestamp)            as started_at,
    cast(nullif(STOP, '') as timestamp) as stopped_at,
    lower(ENCOUNTERCLASS)               as encounter_class,
    DESCRIPTION                         as description,
    cast(BASE_ENCOUNTER_COST as double) as base_cost,
    cast(TOTAL_CLAIM_COST as double)    as total_claim_cost,
    REASONDESCRIPTION                   as reason
from {{ source('synthea', 'encounters') }}
