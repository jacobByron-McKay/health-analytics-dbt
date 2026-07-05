-- One row per encounter (the grain), with a clean date and duration.
select
    encounter_id,
    patient_id,
    encounter_class,
    description,
    cast(started_at as date)                       as encounter_date,
    date_diff('minute', started_at, stopped_at)    as duration_minutes,
    base_cost,
    total_claim_cost,
    reason
from {{ ref('stg_encounters') }}
