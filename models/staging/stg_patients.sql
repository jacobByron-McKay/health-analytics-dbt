-- One clean row per patient. Identifiers and free-text name fields from the
-- source are deliberately dropped; only analytics-relevant attributes are kept.
select
    Id                                as patient_id,
    cast(BIRTHDATE as date)           as birth_date,
    cast(nullif(DEATHDATE, '') as date) as death_date,
    GENDER                            as gender,
    RACE                              as race,
    ETHNICITY                         as ethnicity,
    CITY                              as city,
    STATE                             as state,
    cast(HEALTHCARE_EXPENSES as double) as healthcare_expenses,
    cast(nullif(INCOME, '') as integer) as income
from {{ source('synthea', 'patients') }}
