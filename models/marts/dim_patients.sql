-- One row per patient with derived analytics attributes (age at a fixed snapshot
-- date so results are reproducible, an age band, and a deceased flag).
with patients as (
    select * from {{ ref('stg_patients') }}
),

derived as (
    select
        *,
        date_diff('year', birth_date,
                  coalesce(death_date, cast('{{ var("as_of_date") }}' as date))) as age_years,
        death_date is not null as is_deceased
    from patients
)

select
    patient_id,
    gender,
    race,
    ethnicity,
    city,
    state,
    birth_date,
    death_date,
    is_deceased,
    age_years,
    case
        when age_years < 18 then '0-17'
        when age_years < 40 then '18-39'
        when age_years < 65 then '40-64'
        else '65+'
    end as age_band,
    healthcare_expenses,
    income
from derived
