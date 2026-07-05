-- A singular data test: no encounter should end before it began.
-- The test passes when this query returns zero rows.
select encounter_id
from {{ ref('fct_encounters') }}
where duration_minutes < 0
