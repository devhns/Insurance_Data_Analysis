--https://dbsyntax.com/practice/industry-insurance/insurance-graded-drills

--Easy 1: Active Policies by Product Line
SELECT product_line, count(policy_id) as active_policies
FROM ins_policies
where policy_status = 'Active'
group by product_line

--Easy 2: Policies per Customer
SELECT a.customer_id, 
a.customer_name, 
count(b.policy_id) as total_policies,
sum(case when b.policy_status = 'Active' then 1 else 0 end) as active_policies
FROM ins_customers a left join ins_policies b on a.customer_id = b.customer_id
group by a.customer_id, a.customer_name

--Medium 1: Monthly Earned Premium
SELECT month_date, 
sum(earned_premium) as earned_premium, 
sum(written_premium) as written_premium
FROM ins_premium_facts
group by month_date

--Medium 2: Incurred and Paid by Product Line
SELECT product_line,
sum(incurred_amount) as incurred_amount,
sum(paid_amount) as paid_amount
FROM ins_claims a right join ins_policies b
on a.policy_id = b.policy_id
group by product_line

--Hard 1: Loss Ratio by Product Line (Fanout-Safe)
with t1 as(select policy_id, sum(incurred_amount) as incurred_amount from ins_claims group by policy_id),
t2 as (select policy_id, sum(earned_premium) as earned_premium from ins_premium_facts group by policy_id)

select t3.product_line,
round(sum(t2.earned_premium),2) as earned_premium, 
round(sum(t1.incurred_amount),2) as incurred_claims,
round((sum(t1.incurred_amount)/sum(t2.earned_premium)),4) as loss_ratio 
from t1 right join ins_policies t3 on 
t1.policy_id = t3.policy_id 
inner join t2 on t2.policy_id = t3.policy_id
group by t3.product_line

--loss_ratio: (gerçekleþen hasar/kazanýlmýþ prim)
--kazanýlmýþ prim ve gerçekleþen hasarý kendi tablolarýnda aggregate sum aldýk 
--çünkü joinleri yapýp sum alýnca poliçe bazlý çoklama sorunu yaþanacaktý.

--Hard 2: Active Policy Claim Rate by Product Line
--burada satir çoklamamasýna çok dikkat etmek gerekiyor, insurance verisinde çalýþýrken en büyük sorun olabilecek
--kýsým row multiplicationlar
with t1 as (
SELECT distinct policy_id, product_line
from ins_policies 
where policy_status = 'Active')

select t1.product_line,
count(distinct t1.policy_id) as active_policies,
count(distinct case when a.policy_id is not null then t1.policy_id end) as 
policies_with_claim,
(count(distinct case when a.policy_id is not null then t1.policy_id end)*1.0/count(distinct t1.policy_id)) as claim_rate
FROM ins_claims a right join t1
on a.policy_id = t1.policy_id 
group by product_line











