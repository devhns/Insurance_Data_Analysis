--https://dbsyntax.com/practice/industry-insurance/insurance-kpi-assignments

--Assignment 1: Policies Per Customer
SELECT a.customer_id, a.customer_name, count(b.policy_id) as policy_count
FROM ins_customers a inner join ins_policies b on
a.customer_id = b.customer_id
group by a.customer_id, a.customer_name

--Assignment 2: Written and Earned Premium by Product Line 
SELECT a.product_line, sum(b.written_premium) as written_premium, sum(earned_premium) as earned_premium
FROM ins_policies a, ins_premium_facts b
where a.policy_id = b.policy_id
group by a.product_line

--Assignment 3: Claim Severity by Product Line 
SELECT b.product_line, 
count(a.claim_id) as claim_count, 
sum(a.incurred_amount) as incurred_claims, 
round((sum(a.incurred_amount)/count(a.claim_id)),2) as avg_claim_severity
FROM ins_claims a right join ins_policies b
on a.policy_id = b.policy_id
group by b.product_line

--Assignment 4: Policy Retention (Active Rate) by Product Line
SELECT
product_line,
count(policy_id) AS total_policies,
sum(CASE WHEN policy_status = 'Active' then 1 else 0 end) as  active_policies,
sum(CASE WHEN policy_status = 'Active' then 1 else 0 end) / count(policy_id) as active_rate FROM ins_policies 
group by product_line