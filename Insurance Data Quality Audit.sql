--https://dbsyntax.com/practice/industry-insurance/insurance-data-quality-audit

--Audit 1: Claims Without an Earned-Premium Month
SELECT count(distinct EXTRACT(MONTH FROM claim_date)) as orphan_claim_months
FROM ins_claims a left join ins_premium_facts b
on a.policy_id = b.policy_id
where b.month_date is null

--Audit 2: Paid Exceeding Incurred 
select count(*) as overpaid_claims from (SELECT claim_id FROM ins_claims
Group by claim_id
Having sum(paid_amount) > sum(incurred_amount))

--Audit 3: Written Premium Reconciliation
with t1 as (select * from 
(SELECT policy_id, month_date, round(written_premium,0) as booked_premium,
ROW_NUMBER() OVER(PARTITION BY policy_id order by month_date) as rn 
from ins_premium_facts)
where rn=1)

select t1.policy_id, round(t2.annual_premium,0) as annual_premium,
t1.booked_premium as booked_written, 
(round(t2.annual_premium,0) -  t1.booked_premium) as premium_diff 
from t1 left join ins_policies t2
on t1.policy_id = t2.policy_id