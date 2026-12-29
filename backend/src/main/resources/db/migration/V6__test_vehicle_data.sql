-- 车辆数据替换为明显的测试数据，保持主键不变以维持关联数据完整性。

UPDATE vehicles SET
  name = '测试车辆 T-01', license_plate = 'TEST-001', vin = 'TESTVIN00000000001',
  chassis_number = 'TEST-CH-001', model_code = 'TEST-M01', year = 2024, color = '测试色',
  mileage = 1000, hours = 100, purchase_date = '2024-01-01', purchase_price = 10000,
  base_price = 10000, dealer_name = '测试供应商', warranty_provider = '测试服务商',
  warranty_expiration_date = '2027-01-01', notes = '测试数据，仅用于演示'
WHERE id = 'aaaaaaaa-0001-4000-8000-000000000001';

UPDATE vehicles SET
  name = '测试车辆 T-02', license_plate = 'TEST-002', vin = 'TESTVIN00000000002',
  chassis_number = 'TEST-CH-002', model_code = 'TEST-M02', year = 2024, color = '测试色',
  mileage = 2000, hours = 200, purchase_date = '2024-01-01', purchase_price = 10000,
  base_price = 10000, dealer_name = '测试供应商', warranty_provider = '测试服务商',
  warranty_expiration_date = '2027-01-01', notes = '测试数据，仅用于演示'
WHERE id = 'aaaaaaaa-0002-4000-8000-000000000002';

UPDATE vehicles SET
  name = '测试车辆 T-03', license_plate = 'TEST-003', vin = 'TESTVIN00000000003',
  chassis_number = 'TEST-CH-003', model_code = 'TEST-M03', year = 2024, color = '测试色',
  mileage = 3000, hours = 300, purchase_date = '2024-01-01', purchase_price = 10000,
  base_price = 10000, dealer_name = '测试供应商', warranty_provider = '测试服务商',
  warranty_expiration_date = '2027-01-01', notes = '测试数据，仅用于演示'
WHERE id = 'aaaaaaaa-0003-4000-8000-000000000003';

UPDATE vehicles SET
  name = '测试车辆 T-04', license_plate = 'TEST-004', vin = 'TESTVIN00000000004',
  chassis_number = 'TEST-CH-004', model_code = 'TEST-M04', year = 2024, color = '测试色',
  mileage = 4000, hours = 400, purchase_date = '2024-01-01', purchase_price = 10000,
  base_price = 10000, dealer_name = '测试供应商', warranty_provider = '测试服务商',
  warranty_expiration_date = '2027-01-01', notes = '测试数据，仅用于演示'
WHERE id = 'aaaaaaaa-0011-4000-8000-000000000011';

UPDATE vehicles SET
  name = '测试车辆 T-05', license_plate = 'TEST-005', vin = 'TESTVIN00000000005',
  chassis_number = 'TEST-CH-005', model_code = 'TEST-M05', year = 2024, color = '测试色',
  mileage = 5000, hours = 500, purchase_date = '2024-01-01', purchase_price = 10000,
  base_price = 10000, dealer_name = '测试供应商', warranty_provider = '测试服务商',
  warranty_expiration_date = '2027-01-01', notes = '测试数据，仅用于演示'
WHERE id = 'aaaaaaaa-0011-4000-8000-000000000012';

UPDATE vehicles SET
  name = '测试车辆 T-06', license_plate = 'TEST-006', vin = 'TESTVIN00000000006',
  chassis_number = 'TEST-CH-006', model_code = 'TEST-M06', year = 2024, color = '测试色',
  mileage = 6000, hours = 600, purchase_date = '2024-01-01', purchase_price = 10000,
  base_price = 10000, dealer_name = '测试供应商', warranty_provider = '测试服务商',
  warranty_expiration_date = '2027-01-01', notes = '测试数据，仅用于演示'
WHERE id = 'aaaaaaaa-0011-4000-8000-000000000013';

UPDATE vehicles SET
  name = '测试车辆 T-07', license_plate = 'TEST-007', vin = 'TESTVIN00000000007',
  chassis_number = 'TEST-CH-007', model_code = 'TEST-M07', year = 2024, color = '测试色',
  mileage = 7000, hours = 700, purchase_date = '2024-01-01', purchase_price = 10000,
  base_price = 10000, dealer_name = '测试供应商', warranty_provider = '测试服务商',
  warranty_expiration_date = '2027-01-01', notes = '测试数据，仅用于演示'
WHERE id = 'aaaaaaaa-0011-4000-8000-000000000014';

UPDATE vehicles SET
  name = '测试车辆 T-08', license_plate = 'TEST-008', vin = 'TESTVIN00000000008',
  chassis_number = 'TEST-CH-008', model_code = 'TEST-M08', year = 2024, color = '测试色',
  mileage = 8000, hours = 800, purchase_date = '2024-01-01', purchase_price = 10000,
  base_price = 10000, dealer_name = '测试供应商', warranty_provider = '测试服务商',
  warranty_expiration_date = '2027-01-01', notes = '测试数据，仅用于演示'
WHERE id = 'aaaaaaaa-0011-4000-8000-000000000015';

UPDATE vehicles SET
  name = '测试车辆 T-09', license_plate = 'TEST-009', vin = 'TESTVIN00000000009',
  chassis_number = 'TEST-CH-009', model_code = 'TEST-M09', year = 2024, color = '测试色',
  mileage = 9000, hours = 900, purchase_date = '2024-01-01', purchase_price = 10000,
  base_price = 10000, dealer_name = '测试供应商', warranty_provider = '测试服务商',
  warranty_expiration_date = '2027-01-01', notes = '测试数据，仅用于演示'
WHERE id = 'aaaaaaaa-0011-4000-8000-000000000016';

UPDATE vehicles SET
  name = '测试车辆 T-10', license_plate = 'TEST-010', vin = 'TESTVIN00000000010',
  chassis_number = 'TEST-CH-010', model_code = 'TEST-M10', year = 2024, color = '测试色',
  mileage = 10000, hours = 1000, purchase_date = '2024-01-01', purchase_price = 10000,
  base_price = 10000, dealer_name = '测试供应商', warranty_provider = '测试服务商',
  warranty_expiration_date = '2027-01-01', notes = '测试数据，仅用于演示'
WHERE id = 'aaaaaaaa-0011-4000-8000-000000000017';

UPDATE vehicles SET
  name = '测试车辆 T-11', license_plate = 'TEST-011', vin = 'TESTVIN00000000011',
  chassis_number = 'TEST-CH-011', model_code = 'TEST-M11', year = 2024, color = '测试色',
  mileage = 11000, hours = 1100, purchase_date = '2024-01-01', purchase_price = 10000,
  base_price = 10000, dealer_name = '测试供应商', warranty_provider = '测试服务商',
  warranty_expiration_date = '2027-01-01', notes = '测试数据，仅用于演示'
WHERE id = 'aaaaaaaa-0011-4000-8000-000000000018';

UPDATE vehicles SET
  name = '测试车辆 T-12', license_plate = 'TEST-012', vin = 'TESTVIN00000000012',
  chassis_number = 'TEST-CH-012', model_code = 'TEST-M12', year = 2024, color = '测试色',
  mileage = 12000, hours = 1200, purchase_date = '2024-01-01', purchase_price = 10000,
  base_price = 10000, dealer_name = '测试供应商', warranty_provider = '测试服务商',
  warranty_expiration_date = '2027-01-01', notes = '测试数据，仅用于演示'
WHERE id = 'aaaaaaaa-0011-4000-8000-000000000019';

-- 同步通知中写死的车辆名称
UPDATE notifications SET
  title = REPLACE(REPLACE(REPLACE(title, '五十铃 NPR', '测试车辆 T-01'), '沃尔沃 FH460', '测试车辆 T-05'), '日野 700 自卸', '测试车辆 T-09'),
  body = REPLACE(REPLACE(REPLACE(REPLACE(body, '五十铃 NPR', '测试车辆 T-01'), '沃尔沃 FH460', '测试车辆 T-05'), '五十铃 FVR', '测试车辆 T-06'), '日野 700 自卸', '测试车辆 T-09');
