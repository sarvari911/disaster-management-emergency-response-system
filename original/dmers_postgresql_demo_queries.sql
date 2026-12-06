-- DMERS query examples for the implementation demo / screenshots.
-- Run after the schema and sample data have been created.
SET search_path TO dmers, public;

-- Q1. Disaster overview, affected districts and latest impact estimate.
SELECT d.disaster_id, d.disaster_name, d.disaster_type,
       d.severity_level, d.current_operational_status,
       districts.affected_districts,
       latest.estimated_people_affected,
       latest.estimated_persons_displaced,
       latest.estimated_casualties,
       latest.estimated_at AS latest_estimate_time
FROM disaster d
LEFT JOIN (
    SELECT dad.disaster_id,
           string_agg(DISTINCT dist.district_name, ', ' ORDER BY dist.district_name) AS affected_districts
    FROM disaster_affected_district dad
    JOIN district dist ON dist.district_id = dad.district_id
    GROUP BY dad.disaster_id
) districts ON districts.disaster_id = d.disaster_id
LEFT JOIN latest_disaster_impact_estimate latest ON latest.disaster_id = d.disaster_id
ORDER BY d.date_and_time_of_occurrence DESC;

-- Q2. Victim directory with derived age and current shelter.
SELECT v.victim_id, v.full_name, v.age, v.rescue_status,
       d.disaster_name, s.shelter_name AS current_shelter,
       v.injury_status, v.rehabilitation_status
FROM victim_with_age v
JOIN disaster d ON d.disaster_id = v.disaster_id
LEFT JOIN shelter s ON s.shelter_id = v.current_shelter_id
ORDER BY v.full_name;

-- Q3. Shelter occupancy and remaining capacity.
SELECT shelter_id, shelter_name, shelter_status, capacity,
       current_occupancy,
       capacity - current_occupancy AS spaces_remaining,
       round(100.0 * current_occupancy / NULLIF(capacity, 0), 1) AS occupancy_percent
FROM shelter
ORDER BY shelter_status, shelter_name;

-- Q4. Rescue team roster and current availability (availability is derived).
SELECT team_id, team_name, recorded_availability, current_availability,
       number_of_team_members
FROM rescue_team_roster_summary
ORDER BY team_name;

-- Q5. Each mission with its latest progress update (timestamp + update_id tie-break).
SELECT m.mission_id, m.mission_name, m.mission_status,
       d.disaster_name, p.update_time AS latest_update_time,
       p.status_at_update AS latest_reported_status, p.remarks AS latest_remarks
FROM rescue_mission m
JOIN rescue_team_deployment td ON td.deployment_id = m.deployment_id
JOIN disaster d ON d.disaster_id = td.disaster_id
LEFT JOIN LATERAL (
    SELECT update_time, status_at_update, remarks
    FROM mission_progress_update p
    WHERE p.mission_id = m.mission_id
    ORDER BY p.update_time DESC, p.update_id DESC
    LIMIT 1
) p ON TRUE
ORDER BY m.mission_id;

-- Q6. Resource inventory plus per-batch balance and expiry eligibility.
SELECT r.resource_id, r.resource_name, r.quantity_available AS resource_total,
       r.minimum_stock_level, b.stock_batch_id, b.supplier_name,
       b.supplier_batch_code, b.batch_balance, b.expiry_date,
       b.is_expired,
       (b.expiry_date IS NULL OR b.expiry_date >= CURRENT_DATE) AS not_expired_today
FROM resource_inventory r
LEFT JOIN stock_batch_balance b ON b.resource_id = r.resource_id
ORDER BY r.resource_name, b.stock_batch_id;

-- Q7. Distribution ledger reconciliation. Completed distributions should have
-- ledger_net = -quantity_distributed; Cancelled ones should have ledger_net = 0.
SELECT rd.distribution_id, rd.distribution_status, r.resource_name,
       rd.quantity_distributed,
       COALESCE(sum(st.quantity_change), 0)::numeric(12,3) AS ledger_net,
       CASE WHEN rd.distribution_status = 'Completed'
                  AND COALESCE(sum(st.quantity_change), 0) = -rd.quantity_distributed THEN 'RECONCILED'
            WHEN rd.distribution_status = 'Cancelled'
                  AND COALESCE(sum(st.quantity_change), 0) = 0 THEN 'COMPENSATED'
            WHEN rd.distribution_status = 'Pending' THEN 'PENDING'
            ELSE 'CHECK REQUIRED' END AS reconciliation_status
FROM relief_distribution rd
JOIN resource_inventory r ON r.resource_id = rd.resource_id
LEFT JOIN stock_transaction st ON st.distribution_id = rd.distribution_id
GROUP BY rd.distribution_id, r.resource_name
ORDER BY rd.distribution_id;

-- Q8. Emergency medical requirement status.
SELECT er.requirement_id, d.disaster_name, er.requirement_description,
       er.urgency_level, er.requirement_status, er.raised_at, er.resolved_at
FROM emergency_medical_requirement er
JOIN disaster d ON d.disaster_id = er.disaster_id
ORDER BY CASE er.urgency_level WHEN 'Critical' THEN 1 WHEN 'High' THEN 2
                               WHEN 'Medium' THEN 3 ELSE 4 END,
         er.raised_at;

-- Q9. Notification inbox, including acknowledgement status for each recipient.
SELECT n.notification_id, n.notification_type, n.priority, n.message,
       n.created_at, u.username,
       nr.read_at, nr.acknowledged_at
FROM notification n
JOIN notification_recipient nr ON nr.notification_id = n.notification_id
JOIN app_user u ON u.user_id = nr.user_id
ORDER BY n.created_at DESC, n.notification_id, u.username;
