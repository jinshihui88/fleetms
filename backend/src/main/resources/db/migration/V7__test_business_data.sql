-- 其余示例业务数据统一替换为测试数据，保留主键、状态/分类枚举与登录凭据。

UPDATE drivers d
JOIN (SELECT id, ROW_NUMBER() OVER (ORDER BY id) rn FROM drivers WHERE id LIKE 'bbbbbbbb-%') x ON x.id = d.id
SET d.first_name = '测试司机', d.last_name = LPAD(x.rn, 2, '0'),
    d.phone = CONCAT('000-0000-', LPAD(1000 + x.rn, 4, '0')),
    d.email = CONCAT('test-driver-', LPAD(x.rn, 2, '0'), '@example.com'),
    d.license_number = CONCAT('TEST-DL-', LPAD(x.rn, 3, '0')),
    d.notes = '测试数据，仅用于演示';

UPDATE contacts c
JOIN (SELECT id, ROW_NUMBER() OVER (ORDER BY id) rn FROM contacts WHERE id LIKE '1e000001-%') x ON x.id = c.id
SET c.name = CONCAT('测试联系人 ', LPAD(x.rn, 2, '0')),
    c.company = CONCAT('测试公司 ', LPAD(x.rn, 2, '0')),
    c.title = '测试职务',
    c.phone = CONCAT('000-0000-', LPAD(1200 + x.rn, 4, '0')),
    c.email = CONCAT('test-contact-', LPAD(x.rn, 2, '0'), '@example.com'),
    c.notes = '测试数据，仅用于演示';

UPDATE vendors v
JOIN (SELECT id, ROW_NUMBER() OVER (ORDER BY id) rn FROM vendors WHERE id LIKE '17000001-%') x ON x.id = v.id
SET v.name = CONCAT('测试供应商 ', LPAD(x.rn, 2, '0')),
    v.contact_name = CONCAT('测试联系人 ', LPAD(x.rn, 2, '0')),
    v.email = CONCAT('test-vendor-', LPAD(x.rn, 2, '0'), '@example.com'),
    v.phone = CONCAT('000-0000-', LPAD(2000 + x.rn, 4, '0')),
    v.website = CONCAT('https://test-vendor-', LPAD(x.rn, 2, '0'), '.example'),
    v.address = CONCAT('测试地址 ', LPAD(x.rn, 2, '0'), ' 号'),
    v.notes = '测试数据，仅用于演示';

UPDATE parts p
JOIN (SELECT id, ROW_NUMBER() OVER (ORDER BY id) rn FROM parts WHERE id LIKE 'ffffffff-0002-%' OR id LIKE 'ffffffff-0021-%') x ON x.id = p.id
SET p.part_number = CONCAT('TEST-PART-', LPAD(x.rn, 3, '0')),
    p.name = CONCAT('测试备件 ', LPAD(x.rn, 2, '0')),
    p.description = '测试数据，仅用于演示',
    p.oem_part_number = CONCAT('TEST-OEM-', LPAD(x.rn, 3, '0')),
    p.unit_cost = 100,
    p.manufacturer = '测试厂商';

UPDATE inventory_locations l
JOIN (SELECT id, ROW_NUMBER() OVER (ORDER BY id) rn FROM inventory_locations WHERE id LIKE 'ffffffff-0001-%' OR id LIKE 'ffffffff-0011-%') x ON x.id = l.id
SET l.name = CONCAT('测试仓库 ', LPAD(x.rn, 2, '0')),
    l.description = '测试数据，仅用于演示';

UPDATE expenses e
JOIN (SELECT id, ROW_NUMBER() OVER (ORDER BY id) rn FROM expenses WHERE id LIKE '1d000001-%') x ON x.id = e.id
SET e.amount = 100 + x.rn * 10,
    e.description = CONCAT('测试费用记录 ', LPAD(x.rn, 2, '0'));

UPDATE expenses e JOIN vehicles v ON e.vehicle_id = v.id
SET e.odometer = v.mileage
WHERE e.id LIKE '1d000001-%';

UPDATE fuel_entries f
JOIN (SELECT id, ROW_NUMBER() OVER (ORDER BY id) rn FROM fuel_entries WHERE id LIKE 'eeeeeeee-%' OR id = 'db9855f1-c921-4411-bacf-62d381da28e9') x ON x.id = f.id
SET f.quantity = 10 * x.rn,
    f.cost = 100 * x.rn,
    f.location = CONCAT('测试加油站 ', LPAD(x.rn, 2, '0')),
    f.notes = '测试数据，仅用于演示';

UPDATE fuel_entries f JOIN vehicles v ON f.vehicle_id = v.id
SET f.odometer = v.mileage;

UPDATE issues i
JOIN (SELECT id, ROW_NUMBER() OVER (ORDER BY id) rn FROM issues WHERE id LIKE 'dddddddd-%') x ON x.id = i.id
SET i.title = CONCAT('测试故障 ', LPAD(x.rn, 2, '0')),
    i.description = CONCAT('测试故障说明 ', LPAD(x.rn, 2, '0'));

UPDATE issues i JOIN vehicles v ON i.vehicle_id = v.id
SET i.mileage = v.mileage
WHERE i.id LIKE 'dddddddd-%';

UPDATE work_orders w
JOIN (SELECT id, ROW_NUMBER() OVER (ORDER BY id) rn FROM work_orders WHERE id LIKE 'cccccccc-%') x ON x.id = w.id
SET w.description = CONCAT('测试工单说明 ', LPAD(x.rn, 2, '0')),
    w.comments = '测试数据，仅用于演示';

UPDATE work_orders w JOIN vehicles v ON w.vehicle_id = v.id
SET w.mileage = v.mileage
WHERE w.id LIKE 'cccccccc-%';

UPDATE vehicle_assignments a
JOIN (SELECT id, ROW_NUMBER() OVER (ORDER BY id) rn FROM vehicle_assignments WHERE id LIKE '13000001-%') x ON x.id = a.id
SET a.comments = CONCAT('测试用车记录 ', LPAD(x.rn, 2, '0'));

UPDATE vehicle_assignments a JOIN vehicles v ON a.vehicle_id = v.id
SET a.start_mileage = v.mileage,
    a.end_mileage = CASE WHEN a.end_mileage IS NULL THEN NULL ELSE v.mileage + 100 END
WHERE a.id LIKE '13000001-%';

UPDATE vehicle_groups g
JOIN (SELECT id, ROW_NUMBER() OVER (ORDER BY id) rn FROM vehicle_groups WHERE id LIKE '10000001-%') x ON x.id = g.id
SET g.name = CONCAT('测试车辆组 ', LPAD(x.rn, 2, '0')),
    g.description = '测试数据，仅用于演示';

UPDATE vehicle_renewals r
JOIN (SELECT id, ROW_NUMBER() OVER (ORDER BY id) rn FROM vehicle_renewals WHERE id LIKE '12000001-%') x ON x.id = r.id
SET r.comments = CONCAT('测试续期记录 ', LPAD(x.rn, 2, '0'));

UPDATE renewal_types t
JOIN (SELECT id, ROW_NUMBER() OVER (ORDER BY id) rn FROM renewal_types WHERE id LIKE '11000001-%') x ON x.id = t.id
SET t.name = CONCAT('测试证件类型 ', LPAD(x.rn, 2, '0')),
    t.description = '测试数据，仅用于演示';

UPDATE service_groups g
JOIN (SELECT id, ROW_NUMBER() OVER (ORDER BY id) rn FROM service_groups WHERE id LIKE '15000001-%') x ON x.id = g.id
SET g.name = CONCAT('测试保养组 ', LPAD(x.rn, 2, '0')),
    g.description = '测试数据，仅用于演示';

UPDATE service_tasks t
JOIN (SELECT id, ROW_NUMBER() OVER (ORDER BY id) rn FROM service_tasks WHERE id LIKE '14000001-%') x ON x.id = t.id
SET t.name = CONCAT('测试保养项目 ', LPAD(x.rn, 2, '0')),
    t.description = '测试数据，仅用于演示';

UPDATE service_reminders s JOIN vehicles v ON s.vehicle_id = v.id
SET s.last_completed_mileage = GREATEST(v.mileage - 100, 0),
    s.next_due_mileage = v.mileage + 100
WHERE s.id LIKE '16000001-%';

UPDATE inspection_forms f
JOIN (SELECT id, ROW_NUMBER() OVER (ORDER BY id) rn FROM inspection_forms WHERE id LIKE '18000001-%') x ON x.id = f.id
SET f.title = CONCAT('测试检查表 ', LPAD(x.rn, 2, '0')),
    f.description = '测试数据，仅用于演示';

UPDATE inspection_schedules s
JOIN (SELECT id, ROW_NUMBER() OVER (ORDER BY id) rn FROM inspection_schedules WHERE id LIKE '1b000001-%') x ON x.id = s.id
SET s.name = CONCAT('测试检查计划 ', LPAD(x.rn, 2, '0'));

UPDATE user_profiles u
JOIN (SELECT id, ROW_NUMBER() OVER (ORDER BY id) rn FROM user_profiles WHERE id LIKE '22000001-%') x ON x.id = u.id
SET u.first_name = '测试', u.last_name = CONCAT('用户 ', x.rn),
    u.phone_number = CONCAT('000-0000-', LPAD(3000 + x.rn, 4, '0')),
    u.address = CONCAT('测试地址 ', x.rn, ' 号'),
    u.city = '测试城市', u.state = '测试地区';

UPDATE notifications
SET title = REPLACE(title, '交强险', '测试证件类型 01'),
    body = REPLACE(REPLACE(REPLACE(body, '液压油缸密封圈', '测试备件 10'), '蓄电池 12V 150Ah', '测试备件 09'), '交强险', '测试证件类型 01')
WHERE id LIKE '1f000001-%';
