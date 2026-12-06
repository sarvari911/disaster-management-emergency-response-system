-- ============================================================================
-- DMERS PostgreSQL smoke/integrity tests
-- Prerequisites: schema SQL and sample data SQL have both run successfully.
-- Tests make one retained Closed shelter record and one retained Cancelled
-- distribution to demonstrate terminal states and append-only audit history.
-- ============================================================================
SET search_path TO dmers, public;

DO $$
DECLARE
  v_n BIGINT;
  v_failed BOOLEAN;
  v_before NUMERIC(12,3);
  v_after NUMERIC(12,3);
  v_distribution_id BIGINT;
  v_original_tx BIGINT;
  v_cancel_tx BIGINT;
  v_test_shelter_id BIGINT;
BEGIN
  -- T01: exactly 37 relational tables (33 entity tables + 4 pure associations).
  SELECT count(*) INTO v_n FROM information_schema.tables
  WHERE table_schema='dmers' AND table_type='BASE TABLE';
  IF v_n <> 37 THEN RAISE EXCEPTION 'T01 FAIL: expected 37 tables, found %', v_n; END IF;
  RAISE NOTICE 'T01 PASS: found all 37 relations';

  -- T02: resource aggregate equals sum of batch-ledger balances.
  SELECT quantity_available INTO v_before FROM resource_inventory WHERE resource_id=1;
  SELECT COALESCE(sum(batch_balance),0) INTO v_after FROM stock_batch_balance WHERE resource_id=1;
  IF v_before <> v_after THEN RAISE EXCEPTION 'T02 FAIL: resource total %, batch sum %', v_before, v_after; END IF;
  IF v_before <> 19 THEN RAISE EXCEPTION 'T02 FAIL: expected sample total 19, found %', v_before; END IF;
  RAISE NOTICE 'T02 PASS: inventory total matches batch balances (%)', v_before;

  -- T03: completed distribution ledger balances exactly to quantity distributed.
  SELECT sum(t.quantity_change) INTO v_after FROM stock_transaction t WHERE t.distribution_id=1;
  IF v_after <> -6 THEN RAISE EXCEPTION 'T03 FAIL: signed distribution quantity is %', v_after; END IF;
  IF (SELECT distribution_status FROM relief_distribution WHERE distribution_id=1) <> 'Completed' THEN
    RAISE EXCEPTION 'T03 FAIL: distribution 1 should be Completed';
  END IF;
  RAISE NOTICE 'T03 PASS: distribution uses two batches and reconciles to 6 units';

  -- T04: shelter occupancy matches live victim assignments.
  SELECT count(*) INTO v_n FROM victim WHERE current_shelter_id=1;
  IF (SELECT current_occupancy FROM shelter WHERE shelter_id=1) <> v_n THEN
    RAISE EXCEPTION 'T04 FAIL: shelter occupancy does not match current victim assignments';
  END IF;
  RAISE NOTICE 'T04 PASS: shelter occupancy is maintained';

  -- T05: derived age, roster counts and current deployment availability.
  IF (SELECT age FROM victim_with_age WHERE victim_id=1) IS NULL THEN RAISE EXCEPTION 'T05 FAIL: age should be derived'; END IF;
  IF (SELECT number_of_team_members FROM rescue_team_roster_summary WHERE team_id=1) <> 2 THEN
    RAISE EXCEPTION 'T05 FAIL: expected two active roster members';
  END IF;
  IF (SELECT current_availability FROM rescue_team_roster_summary WHERE team_id=1) <> 'Deployed' THEN
    RAISE EXCEPTION 'T05 FAIL: active team should be derived as Deployed';
  END IF;
  RAISE NOTICE 'T05 PASS: derived views return age, active roster count and team availability';

  -- T06: nullable alternate keys allow NULL but prevent duplicate non-NULL national IDs.
  v_failed := false;
  BEGIN
    INSERT INTO victim
      (full_name, gender, national_identification_number, rescue_status, disaster_id,
       current_shelter_id, rescuing_team_id)
    VALUES ('Duplicate National ID Test', 'Other', 'DEMO-ID-0001', 'Rescued', 1, NULL, NULL);
  EXCEPTION WHEN unique_violation THEN v_failed := true;
  END;
  IF NOT v_failed THEN RAISE EXCEPTION 'T06 FAIL: duplicate national identification number was accepted'; END IF;
  RAISE NOTICE 'T06 PASS: duplicate national identification number rejected';

  -- T07: every relief distribution must have at least one recipient.
  v_failed := false;
  BEGIN
    INSERT INTO relief_distribution
      (resource_id, disaster_id, victim_id, shelter_id, district_id,
       quantity_distributed, distribution_location, distribution_date, distribution_time,
       distribution_officer, distribution_status)
    VALUES (1,1,NULL,NULL,NULL,1,'Test',CURRENT_DATE,CURRENT_TIME,'Test Officer','Pending');
  EXCEPTION WHEN check_violation THEN v_failed := true;
  END;
  IF NOT v_failed THEN RAISE EXCEPTION 'T07 FAIL: distribution without recipient was accepted'; END IF;
  RAISE NOTICE 'T07 PASS: recipient requirement enforced';

  -- T08: a stock movement cannot make a batch balance negative.
  v_failed := false;
  BEGIN
    INSERT INTO stock_transaction
      (stock_batch_id, transaction_type, quantity_change, transaction_date_and_time,
       distribution_id, reversed_transaction_id, remarks, performed_by)
    VALUES (1,'Issue',-999,CURRENT_TIMESTAMP,NULL,NULL,'Expected-to-fail test',1);
  EXCEPTION WHEN raise_exception THEN v_failed := true;
  END;
  IF NOT v_failed THEN RAISE EXCEPTION 'T08 FAIL: negative batch balance was accepted'; END IF;
  RAISE NOTICE 'T08 PASS: negative stock balance rejected';

  -- T09: an expired batch cannot be consumed for a relief distribution.
  v_failed := false;
  BEGIN
    INSERT INTO relief_distribution
      (resource_id, disaster_id, victim_id, shelter_id, district_id,
       quantity_distributed, distribution_location, distribution_date, distribution_time,
       distribution_officer, distribution_status)
    VALUES (1,1,1,NULL,NULL,1,'Test expired batch',CURRENT_DATE,CURRENT_TIME,'Test Officer','Pending')
    RETURNING distribution_id INTO v_distribution_id;
    INSERT INTO stock_transaction
      (stock_batch_id, transaction_type, quantity_change, transaction_date_and_time,
       distribution_id, reversed_transaction_id, remarks, performed_by)
    VALUES (3,'Distribution',-1,CURRENT_TIMESTAMP,v_distribution_id,NULL,'Expected-to-fail expired distribution',1);
  EXCEPTION WHEN raise_exception THEN v_failed := true;
  END;
  IF NOT v_failed THEN RAISE EXCEPTION 'T09 FAIL: expired stock was accepted for distribution'; END IF;
  RAISE NOTICE 'T09 PASS: expired batch distribution rejected';

  -- T10: quantity_available cannot be edited directly outside the ledger trigger.
  v_failed := false;
  BEGIN
    UPDATE resource_inventory SET quantity_available=quantity_available+1 WHERE resource_id=1;
  EXCEPTION WHEN raise_exception THEN v_failed := true;
  END;
  IF NOT v_failed THEN RAISE EXCEPTION 'T10 FAIL: direct resource quantity edit was accepted'; END IF;
  RAISE NOTICE 'T10 PASS: inventory totals are ledger-maintained';

  -- T11: direct victim shelter changes must use the transfer procedure.
  v_failed := false;
  BEGIN
    UPDATE victim SET current_shelter_id=NULL WHERE victim_id=1;
  EXCEPTION WHEN raise_exception THEN v_failed := true;
  END;
  IF NOT v_failed THEN RAISE EXCEPTION 'T11 FAIL: direct shelter assignment change was accepted'; END IF;
  RAISE NOTICE 'T11 PASS: allocation changes must be logged through procedure';

  -- T12: direct shelter occupancy edits are blocked; occupancy is maintained from victim assignment.
  v_failed := false;
  BEGIN
    UPDATE shelter SET current_occupancy=current_occupancy+1 WHERE shelter_id=1;
  EXCEPTION WHEN raise_exception THEN v_failed := true;
  END;
  IF NOT v_failed THEN RAISE EXCEPTION 'T12 FAIL: direct shelter occupancy edit was accepted'; END IF;
  RAISE NOTICE 'T12 PASS: shelter occupancy is trigger-maintained';

  -- T13: Closed shelters are terminal; reopening is rejected.
  INSERT INTO shelter
    (disaster_id, district_id, shelter_name, address, capacity, current_occupancy,
     medical_support_availability, shelter_status)
  VALUES (1,1,'Lifecycle Test Shelter','Test Address',1,0,'Unavailable','Open')
  RETURNING shelter_id INTO v_test_shelter_id;
  UPDATE shelter SET shelter_status='Closed' WHERE shelter_id=v_test_shelter_id;
  v_failed := false;
  BEGIN
    UPDATE shelter SET shelter_status='Open' WHERE shelter_id=v_test_shelter_id;
  EXCEPTION WHEN raise_exception THEN v_failed := true;
  END;
  IF NOT v_failed THEN RAISE EXCEPTION 'T13 FAIL: a Closed shelter was reopened'; END IF;
  RAISE NOTICE 'T13 PASS: Closed shelter status is terminal';

  -- T14: append-only stock transaction rows cannot be modified.
  v_failed := false;
  BEGIN
    UPDATE stock_transaction SET remarks='tampered' WHERE transaction_id=1;
  EXCEPTION WHEN SQLSTATE '55000' THEN v_failed := true;
  END;
  IF NOT v_failed THEN RAISE EXCEPTION 'T14 FAIL: stock transaction update was accepted'; END IF;
  RAISE NOTICE 'T14 PASS: stock ledger is append-only';

  -- T15: multiple active deployments for one team are rejected.
  v_failed := false;
  BEGIN
    INSERT INTO rescue_team_deployment
      (team_id, disaster_id, operational_area, deployed_at, released_at,
       deployment_status, remarks, assigned_by)
    VALUES (1,1,'Duplicate active deployment',CURRENT_TIMESTAMP,NULL,'Active','Expected-to-fail',1);
  EXCEPTION WHEN unique_violation THEN v_failed := true;
  END;
  IF NOT v_failed THEN RAISE EXCEPTION 'T15 FAIL: second active team deployment was accepted'; END IF;
  RAISE NOTICE 'T15 PASS: one active deployment per team enforced';

  -- T16: cancellation of a completed distribution requires a compensating ledger.
  -- Create a separate one-unit distribution, consume it, complete it, reverse it,
  -- then cancel. This test's data remains as retained history after it succeeds.
  INSERT INTO relief_distribution
    (resource_id, disaster_id, victim_id, shelter_id, district_id, quantity_distributed,
     distribution_location, distribution_date, distribution_time, distribution_officer, distribution_status)
  VALUES (1,1,1,NULL,NULL,1,'Test cancellation',CURRENT_DATE,CURRENT_TIME,'Test Officer','Pending')
  RETURNING distribution_id INTO v_distribution_id;

  INSERT INTO stock_transaction
    (stock_batch_id, transaction_type, quantity_change, transaction_date_and_time,
     distribution_id, reversed_transaction_id, remarks, performed_by)
  VALUES (1,'Distribution',-1,CURRENT_TIMESTAMP,v_distribution_id,NULL,'Cancellation test consumption',1)
  RETURNING transaction_id INTO v_original_tx;

  UPDATE relief_distribution SET distribution_status='Completed'
  WHERE distribution_id=v_distribution_id;

  INSERT INTO stock_transaction
    (stock_batch_id, transaction_type, quantity_change, transaction_date_and_time,
     distribution_id, reversed_transaction_id, remarks, performed_by)
  VALUES (1,'Reversal',1,CURRENT_TIMESTAMP,v_distribution_id,v_original_tx,'Compensating cancellation entry',1)
  RETURNING transaction_id INTO v_cancel_tx;

  UPDATE relief_distribution SET distribution_status='Cancelled'
  WHERE distribution_id=v_distribution_id;
  IF (SELECT COALESCE(sum(quantity_change),0) FROM stock_transaction WHERE distribution_id=v_distribution_id) <> 0 THEN
    RAISE EXCEPTION 'T16 FAIL: cancelled distribution ledger is not net zero';
  END IF;
  RAISE NOTICE 'T16 PASS: completed distribution cancellation is compensated';

  RAISE NOTICE 'ALL DMERS SMOKE TESTS PASSED';
END $$;

-- Readable verification output
SELECT 'relations' AS check_name, count(*) AS result
FROM information_schema.tables WHERE table_schema='dmers' AND table_type='BASE TABLE'
UNION ALL
SELECT 'completed_distributions', count(*)
FROM dmers.relief_distribution WHERE distribution_status='Completed'
UNION ALL
SELECT 'cancelled_distributions', count(*)
FROM dmers.relief_distribution WHERE distribution_status='Cancelled';

SELECT resource_id, resource_name, quantity_available,
       (SELECT COALESCE(sum(batch_balance),0) FROM dmers.stock_batch_balance b WHERE b.resource_id=r.resource_id) AS batch_sum
FROM dmers.resource_inventory r ORDER BY resource_id;
