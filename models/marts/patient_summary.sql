-- One row per patient rolling up their encounters, conditions and medications -
-- the kind of wide analytics table a dashboard or cohort query sits on top of.
with encounters as (
    select
        patient_id,
        count(*)                    as n_encounters,
        min(encounter_date)         as first_encounter,
        max(encounter_date)         as last_encounter,
        sum(total_claim_cost)       as total_encounter_cost
    from {{ ref('fct_encounters') }}
    group by patient_id
),

conditions as (
    select patient_id, count(distinct condition_code) as n_conditions
    from {{ ref('stg_conditions') }}
    group by patient_id
),

medications as (
    select patient_id, count(distinct medication_code) as n_medications
    from {{ ref('stg_medications') }}
    group by patient_id
)

select
    p.patient_id,
    p.gender,
    p.age_band,
    p.is_deceased,
    coalesce(e.n_encounters, 0)         as n_encounters,
    e.first_encounter,
    e.last_encounter,
    coalesce(e.total_encounter_cost, 0) as total_encounter_cost,
    coalesce(c.n_conditions, 0)         as n_conditions,
    coalesce(m.n_medications, 0)        as n_medications
from {{ ref('dim_patients') }} p
left join encounters as e on p.patient_id = e.patient_id
left join conditions as c on p.patient_id = c.patient_id
left join medications as m on p.patient_id = m.patient_id
