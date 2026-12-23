-- Demo data equivalent to legacy/priv/repo/seeds.exs ("Kabwe Haulage Ltd").
-- Password for manager@kabwehaulage.example is password1234 (BCrypt strength 12).

INSERT IGNORE INTO organizations
  (id, name, public_id, unit_system, currency, timezone, date_format, account_type, status, inserted_at, updated_at)
VALUES
  ('11111111-1111-4111-8111-111111111111', 'Kabwe Haulage Ltd', 'kabwe-haulage',
   'metric', 'USD', 'UTC', 'YYYY-MM-DD', 'business', 'active', NOW(6), NOW(6));

INSERT IGNORE INTO users (id, email, hashed_password, confirmed_at, is_super_admin, username)
VALUES
  ('22222222-2222-4222-8222-222222222222', 'manager@kabwehaulage.example',
   '$2a$12$KIJcaA9JxqPCmloLUEsLe.9dr8zDm2qkUN9cbj.jBgOaK9HwyJlP.', NOW(6), 0, 'manager'),
  ('33333333-3333-4333-8333-333333333333', 'admin@fleetms.example',
   '$2a$12$KIJcaA9JxqPCmloLUEsLe.9dr8zDm2qkUN9cbj.jBgOaK9HwyJlP.', NOW(6), 1, 'admin');

INSERT IGNORE INTO user_organizations (id, organization_id, user_id, status, inserted_at, updated_at)
VALUES
  ('44444444-4444-4444-8444-444444444444', '11111111-1111-4111-8111-111111111111',
   '22222222-2222-4222-8222-222222222222', 'active', NOW(6), NOW(6));

INSERT IGNORE INTO roles (id, name, description, is_system, organization_id)
VALUES
  ('55555555-5555-4555-8555-555555555555', 'Admin', 'Full access to the organization', 1, '11111111-1111-4111-8111-111111111111'),
  ('55555555-5555-4555-8555-555555555556', 'Manager', 'Manage fleet operations', 0, '11111111-1111-4111-8111-111111111111'),
  ('55555555-5555-4555-8555-555555555557', 'Driver', 'Log fuel, inspections and issues', 0, '11111111-1111-4111-8111-111111111111');

INSERT IGNORE INTO user_roles (id, user_id, role_id, organization_id)
VALUES
  ('66666666-6666-4666-8666-666666666666', '22222222-2222-4222-8222-222222222222',
   '55555555-5555-4555-8555-555555555555', '11111111-1111-4111-8111-111111111111');

INSERT IGNORE INTO permissions (id, name, label, active)
VALUES
  ('77777777-0001-4000-8000-000000000001', 'create_vehicle', 'Create vehicle', 1),
  ('77777777-0001-4000-8000-000000000002', 'read_vehicle', 'View vehicles', 1),
  ('77777777-0001-4000-8000-000000000003', 'update_vehicle', 'Update vehicle', 1),
  ('77777777-0001-4000-8000-000000000004', 'destroy_vehicle', 'Delete vehicle', 1),
  ('77777777-0002-4000-8000-000000000001', 'create_work_order', 'Create work order', 1),
  ('77777777-0002-4000-8000-000000000002', 'read_work_order', 'View work orders', 1),
  ('77777777-0002-4000-8000-000000000003', 'update_work_order', 'Update work order', 1),
  ('77777777-0003-4000-8000-000000000001', 'create_issue', 'Report issue', 1),
  ('77777777-0003-4000-8000-000000000002', 'read_issue', 'View issues', 1),
  ('77777777-0004-4000-8000-000000000001', 'create_inspection', 'Submit inspection', 1),
  ('77777777-0004-4000-8000-000000000002', 'read_inspection', 'View inspections', 1),
  ('77777777-0005-4000-8000-000000000001', 'create_fuel_entry', 'Log fuel', 1),
  ('77777777-0005-4000-8000-000000000002', 'read_fuel_entry', 'View fuel entries', 1),
  ('77777777-0006-4000-8000-000000000001', 'manage_settings', 'Manage organization settings', 1);

INSERT IGNORE INTO role_permissions (id, role_id, permission_id, organization_id)
SELECT UUID(), '55555555-5555-4555-8555-555555555555', id, '11111111-1111-4111-8111-111111111111'
FROM permissions;

INSERT IGNORE INTO vehicles (id, organization_id, name, license_plate, vin, model_code, category, type, status, year, mileage, notes, inserted_at, updated_at)
VALUES
  ('aaaaaaaa-0001-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111',
   'Isuzu NPR', 'KAB-101-A', 'JALNPR12345678901', 'NPR-75', 'Truck', 'Light Duty', 'Active', 2022, 45200, 'Demo vehicle', NOW(6), NOW(6)),
  ('aaaaaaaa-0002-4000-8000-000000000002', '11111111-1111-4111-8111-111111111111',
   'Hino 500', 'KAB-202-B', 'JALHNO50098765432', '500-2628', 'Truck', 'Heavy Duty', 'Maintenance', 2021, 91800, 'In for service', NOW(6), NOW(6)),
  ('aaaaaaaa-0003-4000-8000-000000000003', '11111111-1111-4111-8111-111111111111',
   'Toyota Hilux', 'KAB-303-C', 'JALHIL30311223344', 'GD6', 'Pickup', 'Light Duty', 'Active', 2023, 18750, NULL, NOW(6), NOW(6));

INSERT IGNORE INTO drivers (id, organization_id, first_name, last_name, status, phone, license_number, inserted_at, updated_at)
VALUES
  ('bbbbbbbb-0001-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111',
   'Chanda', 'Banda', 'Active', '+260 97 000 0001', 'DL-1001', NOW(6), NOW(6)),
  ('bbbbbbbb-0002-4000-8000-000000000002', '11111111-1111-4111-8111-111111111111',
   'Mwansa', 'Phiri', 'Active', '+260 97 000 0002', 'DL-1002', NOW(6), NOW(6));

INSERT IGNORE INTO work_orders (id, organization_id, work_order_number, vehicle_id, status, description, mileage, repair_category, issued_at, inserted_at, updated_at)
VALUES
  ('cccccccc-0001-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111',
   1, 'aaaaaaaa-0002-4000-8000-000000000002', 'Open', 'Brake pad replacement and oil change', 91800, 'Scheduled Service', NOW(6), NOW(6), NOW(6));

INSERT IGNORE INTO issues (id, organization_id, issue_number, vehicle_id, title, description, priority, status, reported_at, inserted_at, updated_at)
VALUES
  ('dddddddd-0001-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111',
   1, 'aaaaaaaa-0001-4000-8000-000000000001', 'Rear tyre puncture', 'Left rear tyre loses air overnight', 'High', 'Open', NOW(6), NOW(6), NOW(6));

INSERT IGNORE INTO fuel_entries (id, organization_id, vehicle_id, odometer, quantity, cost, fuel_type, refueled_at, inserted_at, updated_at)
VALUES
  ('eeeeeeee-0001-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111',
   'aaaaaaaa-0001-4000-8000-000000000001', 45200, 65.0000, 95.0000, 'Diesel', NOW(6), NOW(6), NOW(6));

INSERT IGNORE INTO inventory_locations (id, organization_id, name, description, inserted_at, updated_at)
VALUES
  ('ffffffff-0001-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111',
   'Main Store', 'Central spare parts store', NOW(6), NOW(6));

INSERT IGNORE INTO parts (id, organization_id, name, part_number, unit_cost, track_inventory, quantity_threshold, inserted_at, updated_at)
VALUES
  ('ffffffff-0002-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111',
   'Brake Pad Set', 'BP-Isuzu-NPR', 45.0000, 1, 4.0000, NOW(6), NOW(6)),
  ('ffffffff-0002-4000-8000-000000000002', '11111111-1111-4111-8111-111111111111',
   'Engine Oil 15W40 (5L)', 'EO-15W40-5L', 28.0000, 1, 6.0000, NOW(6), NOW(6));

INSERT IGNORE INTO part_stocks (id, organization_id, part_id, inventory_location_id, quantity, inserted_at, updated_at)
VALUES
  ('ffffffff-0003-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111',
   'ffffffff-0002-4000-8000-000000000001', 'ffffffff-0001-4000-8000-000000000001', 2.0000, NOW(6), NOW(6));
