-- How common each condition is in the cohort: the share of patients who have ever
-- had it. A small epidemiological summary built from the modelled tables.
with patient_condition as (
    select distinct patient_id, description
    from {{ ref('stg_conditions') }}
),

cohort as (
    select count(*) as n_patients from {{ ref('dim_patients') }}
)

select
    pc.description                                         as condition,
    count(*)                                               as patients_with_condition,
    round(100.0 * count(*) / max(cohort.n_patients), 1)    as prevalence_pct
from patient_condition as pc
cross join cohort
group by pc.description
order by patients_with_condition desc
