-- ============================================================================
-- DMERS sample/demo data for the PostgreSQL schema
-- Run only after dmers_postgresql_schema.sql has completed successfully.
-- Intended for a fresh schema with no existing data.
-- ============================================================================
BEGIN;
SET LOCAL search_path TO dmers, public;
SET LOCAL dmers.app_user_id = '1';

-- Security/configuration reference data
INSERT INTO app_role (role_id, role_name, description)
VALUES (1, 'System Administrator', 'Administrative role for the DMERS demonstration.');

INSERT INTO permission (permission_id, permission_code, description)
VALUES (1, 'notification.receive', 'Receive in-system operational notifications.');

INSERT INTO app_user
    (user_id, role_id, full_name, username, password_hash, email_address,
     contact_number, designation, department, account_status, last_login_time)
VALUES
    (1, 1, 'Demo Administrator', 'dmers_admin', '$2b$12$DEMO_HASH_NOT_FOR_AUTHENTICATION',
     'dmers-admin@example.test', '9000000001', 'System Administrator', 'Operations',
     'Active', CURRENT_TIMESTAMP);

INSERT INTO role_permission (app_role_id, permission_id) VALUES (1, 1);

-- Location and disaster. The affected-district constraint is deferred so the
-- disaster and its association can be registered in this same transaction.
INSERT INTO district (district_id, district_name, state_name)
VALUES (1, 'Example District', 'Telangana');

INSERT INTO disaster
    (disaster_id, disaster_name, disaster_type, disaster_category, severity_level,
     date_and_time_of_occurrence, latitude, longitude, current_operational_status, description)
VALUES
    (1, 'Example Flood Response', 'Flood', 'Natural', 'High',
     CURRENT_TIMESTAMP - INTERVAL '2 days', 17.385000, 78.486700, 'Active',
     'Synthetic example data for demonstrating the schema.');

INSERT INTO disaster_affected_district (disaster_id, district_id) VALUES (1, 1);

INSERT INTO disaster_impact_estimate
    (estimate_id, disaster_id, estimated_at, estimated_people_affected,
     estimated_persons_displaced, estimated_casualties, impact_narrative, estimated_by)
VALUES
    (1, 1, CURRENT_TIMESTAMP - INTERVAL '1 day', 250, 60, 2,
     'Initial sample estimate; not real incident data.', 1);

-- Shelter and its facilities
INSERT INTO facility (facility_id, facility_name) VALUES (1, 'First Aid Point');
INSERT INTO shelter
    (shelter_id, disaster_id, district_id, shelter_name, shelter_type, address,
     latitude, longitude, capacity, current_occupancy, medical_support_availability,
     shelter_contact_number, shelter_status)
VALUES
    (1, 1, 1, 'Community Relief Centre', 'Community Hall', 'Example Road, Example District',
     17.385100, 78.486800, 2, 0, 'Available', '9000000002', 'Open');
INSERT INTO shelter_facility (shelter_id, facility_id) VALUES (1, 1);

-- Rescue team and deployment history
INSERT INTO rescue_team
    (team_id, team_name, team_type, team_leader, contact_number, specialization, recorded_availability)
VALUES
    (1, 'Rapid Response Team A', 'Rescue', 'Demo Team Lead', '9000000003',
     'Flood rescue and evacuation', 'Available');

INSERT INTO rescue_team_member
    (member_id, team_id, member_name, role_in_team, contact_number, joined_on, left_on)
VALUES
    (1, 1, 'Demo Responder One', 'Rescuer', '9000000011', CURRENT_DATE - 30, NULL),
    (2, 1, 'Demo Responder Two', 'First Aid', '9000000012', CURRENT_DATE - 20, NULL);

INSERT INTO team_equipment
    (equipment_id, team_id, equipment_name, equipment_type, quantity, condition_status)
VALUES (1, 1, 'Rescue Rope', 'Safety', 3, 'Good');

INSERT INTO rescue_team_deployment
    (deployment_id, team_id, disaster_id, operational_area, deployed_at,
     released_at, deployment_status, remarks, assigned_by)
VALUES
    (1, 1, 1, 'Example District North', CURRENT_TIMESTAMP - INTERVAL '1 day',
     NULL, 'Active', 'Sample active deployment.', 1);

INSERT INTO rescue_mission
    (mission_id, deployment_id, mission_name, objective, target_area, mission_status, started_at, ended_at)
VALUES
    (1, 1, 'Riverbank Evacuation', 'Reach isolated residents.', 'North riverbank', 'Planned', NULL, NULL);

INSERT INTO mission_progress_update
    (update_id, mission_id, update_time, status_at_update, remarks, updated_by)
VALUES
    (1, 1, CURRENT_TIMESTAMP - INTERVAL '2 hours', 'In Progress', 'Team is conducting evacuation.', 1);

-- Volunteer, skills, certification and deployment
INSERT INTO volunteer
    (volunteer_id, full_name, gender, contact_number, email_address, address, organization, recorded_availability)
VALUES
    (1, 'Demo Volunteer', 'Other', '9000000004', 'volunteer@example.test',
     'Example District', 'Community Response Group', 'Available');

INSERT INTO skill (skill_id, skill_name) VALUES (1, 'First Aid');
INSERT INTO volunteer_skill (volunteer_id, skill_id) VALUES (1, 1);
INSERT INTO volunteer_certification
    (certification_id, volunteer_id, certification_name, issuing_organization, issue_date, expiry_date)
VALUES (1, 1, 'Basic First Aid', 'Example Training Body', CURRENT_DATE - 90, CURRENT_DATE + 275);

INSERT INTO volunteer_deployment
    (deployment_id, volunteer_id, disaster_id, team_id, assigned_responsibility,
     deployed_at, released_at, deployment_status, assigned_by)
VALUES
    (1, 1, 1, 1, 'First-aid support', CURRENT_TIMESTAMP - INTERVAL '5 hours',
     NULL, 'Active', 1);

-- Resource inventory has a maintained quantity. It starts at zero and only
-- stock_transaction entries alter quantity_available.
INSERT INTO resource_inventory
    (resource_id, resource_name, resource_category, unit_of_measurement,
     quantity_available, minimum_stock_level, storage_location)
VALUES
    (1, 'Drinking Water', 'Essential Supplies', 'litre', 0, 5, 'Central Store');

INSERT INTO stock_batch
    (stock_batch_id, resource_id, supplier_batch_code, supplier_name, procurement_date, expiry_date)
VALUES
    (1, 1, 'WATER-BATCH-A', 'Example Supplier A', CURRENT_DATE - 30, CURRENT_DATE + 365),
    (2, 1, 'WATER-BATCH-B', 'Example Supplier B', CURRENT_DATE - 15, NULL),
    (3, 1, 'WATER-BATCH-EXPIRED', 'Example Supplier C', CURRENT_DATE - 60, CURRENT_DATE - 1);

INSERT INTO stock_transaction
    (transaction_id, stock_batch_id, transaction_type, quantity_change,
     transaction_date_and_time, distribution_id, reversed_transaction_id, remarks, performed_by)
VALUES
    (1, 1, 'Receipt', 10, CURRENT_TIMESTAMP - INTERVAL '12 hours', NULL, NULL, 'Initial receipt: batch A.', 1),
    (2, 2, 'Receipt', 10, CURRENT_TIMESTAMP - INTERVAL '10 hours', NULL, NULL, 'Initial receipt: batch B.', 1),
    (3, 3, 'Receipt', 5, CURRENT_TIMESTAMP - INTERVAL '8 hours', NULL, NULL, 'Expired batch kept for audit demonstration; do not distribute.', 1);

-- One distribution consumes stock from two different batches. It is marked
-- Completed only after the negative movements have been inserted.
INSERT INTO relief_distribution
    (distribution_id, resource_id, disaster_id, victim_id, shelter_id, district_id,
     quantity_distributed, distribution_location, distribution_date, distribution_time,
     distribution_officer, distribution_status)
VALUES
    (1, 1, 1, 1, NULL, NULL, 6, 'Community Relief Centre', CURRENT_DATE, CURRENT_TIME,
     'Demo Operations Officer', 'Pending');

INSERT INTO stock_transaction
    (transaction_id, stock_batch_id, transaction_type, quantity_change,
     transaction_date_and_time, distribution_id, reversed_transaction_id, remarks, performed_by)
VALUES
    (4, 1, 'Distribution', -3, CURRENT_TIMESTAMP, 1, NULL, 'Distribution from batch A.', 1),
    (5, 2, 'Distribution', -3, CURRENT_TIMESTAMP, 1, NULL, 'Distribution from batch B.', 1);

UPDATE relief_distribution
SET distribution_status = 'Completed'
WHERE distribution_id = 1;

-- Victim and family record. Victims must be created without a shelter and then
-- allocated through the procedure so a Shelter Transfer row is recorded.
INSERT INTO victim
    (victim_id, full_name, gender, date_of_birth, national_identification_number,
     contact_number, permanent_address, emergency_contact_person, medical_condition,
     injury_status, rescue_status, rehabilitation_status, disaster_id,
     current_shelter_id, rescuing_team_id)
VALUES
    (1, 'Demo Victim', 'Other', DATE '1995-06-15', 'DEMO-ID-0001', '9000000005',
     'Example District', 'Demo Contact - 9000000006', 'No known condition', 'No injury',
     'Rescued', 'In Progress', 1, NULL, 1);

INSERT INTO victim_family_member
    (family_member_id, victim_id, member_name, relationship, contact_number, remarks, linked_victim_id)
VALUES (1, 1, 'Demo Family Member', 'Sibling', '9000000006', 'Sample family record.', NULL);

SELECT dmers_set_victim_shelter(1, 1, 1, 'Initial shelter allocation');

-- Medical camp, staff, treatment and open requirement
INSERT INTO medical_camp (camp_id, disaster_id, camp_name, location, capacity, camp_status)
VALUES (1, 1, 'Temporary Medical Camp', 'Community Relief Centre', 40, 'Active');

INSERT INTO medical_staff
    (staff_id, full_name, staff_category, contact_number, email_address, user_id)
VALUES (1, 'Demo Doctor', 'Doctor', '9000000007', 'doctor@example.test', 1);

INSERT INTO camp_staff_assignment (assignment_id, camp_id, staff_id, assigned_from, assigned_to)
VALUES (1, 1, 1, CURRENT_TIMESTAMP - INTERVAL '2 days', NULL);

INSERT INTO medical_assistance
    (medical_record_id, victim_id, camp_id, attending_staff_id, diagnosis, treatment_provided,
     medicines_prescribed, referral_status, referral_details, treatment_date)
VALUES
    (1, 1, 1, 1, 'Minor dehydration', 'Oral rehydration and observation',
     'Oral rehydration solution', 'Not Required', NULL, CURRENT_DATE);

INSERT INTO emergency_medical_requirement
    (requirement_id, disaster_id, victim_id, camp_id, requirement_description,
     urgency_level, requirement_status, raised_at, resolved_at, raised_by)
VALUES
    (1, 1, 1, 1, 'Additional rehydration supplies for the shelter.',
     'High', 'Open', CURRENT_TIMESTAMP, NULL, 1);

-- Example operational alert; the AFTER INSERT trigger routes it to active users
-- whose role has the notification.receive permission.
INSERT INTO notification
    (notification_id, disaster_id, shelter_id, resource_id, requirement_id, team_deployment_id,
     notification_type, priority, message, created_at)
VALUES
    (1, 1, NULL, NULL, NULL, 1, 'Deployment Alert', 'Medium',
     'Sample alert for the active response team.', CURRENT_TIMESTAMP);

-- Advance every identity sequence past any explicit sample IDs, preserving
-- safe use of generated IDs for subsequent manual inserts.
DO $$
DECLARE r RECORD; v_max BIGINT; v_seq TEXT;
BEGIN
  FOR r IN
    SELECT table_name, column_name
    FROM information_schema.columns
    WHERE table_schema='dmers' AND is_identity='YES'
  LOOP
    EXECUTE format('SELECT max(%I) FROM dmers.%I', r.column_name, r.table_name) INTO v_max;
    v_seq := pg_get_serial_sequence(format('%I.%I','dmers',r.table_name), r.column_name);
    IF v_seq IS NOT NULL THEN
      IF v_max IS NULL THEN
        PERFORM setval(v_seq, 1, false);
      ELSE
        PERFORM setval(v_seq, v_max, true);
      END IF;
    END IF;
  END LOOP;
END $$;

COMMIT;

-- Quick sample verification queries (run after COMMIT).
SELECT resource_id, resource_name, quantity_available, minimum_stock_level
FROM dmers.resource_inventory;
SELECT stock_batch_id, resource_id, batch_balance, is_expired
FROM dmers.stock_batch_balance ORDER BY stock_batch_id;
SELECT distribution_id, quantity_distributed, distribution_status
FROM dmers.relief_distribution;
SELECT shelter_id, shelter_name, capacity, current_occupancy, shelter_status
FROM dmers.shelter;
SELECT mission_id, mission_name, mission_status, started_at, ended_at
FROM dmers.rescue_mission;
