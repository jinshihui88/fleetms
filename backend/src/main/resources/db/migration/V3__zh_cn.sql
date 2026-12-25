-- 将演示数据与业务枚举值统一中文化（幂等，可重复执行）
-- 技术标识（id、public_id、email、车牌、VIN、零件号、权限编码、认证状态 active）保持不变

UPDATE organizations
SET name = '卡布韦运输有限公司',
    unit_system = CASE unit_system WHEN 'metric' THEN '公制' WHEN 'imperial' THEN '英制' ELSE unit_system END,
    currency = CASE currency WHEN 'USD' THEN '人民币' ELSE currency END,
    account_type = CASE account_type WHEN 'business' THEN '企业' WHEN 'personal' THEN '个人' ELSE account_type END
WHERE name = 'Kabwe Haulage Ltd' OR unit_system IN ('metric', 'imperial') OR currency = 'USD' OR account_type IN ('business', 'personal');

UPDATE users SET username = CASE username WHEN 'manager' THEN '管理员' WHEN 'admin' THEN '超级管理员' ELSE username END
WHERE username IN ('manager', 'admin');

UPDATE roles
SET name = CASE name WHEN 'Admin' THEN '管理员' WHEN 'Manager' THEN '车队经理' WHEN 'Driver' THEN '司机' ELSE name END,
    description = CASE description
        WHEN 'Full access to the organization' THEN '拥有本组织全部权限'
        WHEN 'Manage fleet operations' THEN '管理车队日常运营'
        WHEN 'Log fuel, inspections and issues' THEN '登记加油、车辆检查与故障'
        ELSE description END
WHERE name IN ('Admin', 'Manager', 'Driver')
   OR description IN ('Full access to the organization', 'Manage fleet operations', 'Log fuel, inspections and issues');

UPDATE permissions
SET label = CASE label
    WHEN 'Create vehicle' THEN '新增车辆'
    WHEN 'View vehicles' THEN '查看车辆'
    WHEN 'Update vehicle' THEN '修改车辆'
    WHEN 'Delete vehicle' THEN '删除车辆'
    WHEN 'Create work order' THEN '新增维修工单'
    WHEN 'View work orders' THEN '查看维修工单'
    WHEN 'Update work order' THEN '修改维修工单'
    WHEN 'Report issue' THEN '上报故障'
    WHEN 'View issues' THEN '查看故障'
    WHEN 'Submit inspection' THEN '提交车辆检查'
    WHEN 'View inspections' THEN '查看检查记录'
    WHEN 'Log fuel' THEN '登记加油'
    WHEN 'View fuel entries' THEN '查看加油记录'
    WHEN 'Manage organization settings' THEN '管理组织设置'
    ELSE label END
WHERE label IN ('Create vehicle', 'View vehicles', 'Update vehicle', 'Delete vehicle',
    'Create work order', 'View work orders', 'Update work order', 'Report issue', 'View issues',
    'Submit inspection', 'View inspections', 'Log fuel', 'View fuel entries', 'Manage organization settings');

UPDATE vehicles
SET name = CASE name
        WHEN 'Isuzu NPR' THEN '五十铃 NPR'
        WHEN 'Hino 500' THEN '日野 500'
        WHEN 'Toyota Hilux' THEN '丰田 Hilux'
        ELSE name END,
    category = CASE category WHEN 'Truck' THEN '货车' WHEN 'Pickup' THEN '皮卡' WHEN 'Van' THEN '厢式车' WHEN 'Bus' THEN '客车' ELSE category END,
    type = CASE type WHEN 'Light Duty' THEN '轻型' WHEN 'Medium Duty' THEN '中型' WHEN 'Heavy Duty' THEN '重型' ELSE type END,
    status = CASE status
        WHEN 'Active' THEN '在用' WHEN 'Maintenance' THEN '维保中' WHEN 'Out-of-Service' THEN '停运'
        WHEN 'Inactive' THEN '闲置' WHEN 'Sold' THEN '已售' ELSE status END,
    notes = CASE notes WHEN 'Demo vehicle' THEN '演示车辆' WHEN 'In for service' THEN '送厂维保中' ELSE notes END
WHERE name IN ('Isuzu NPR', 'Hino 500', 'Toyota Hilux')
   OR category IN ('Truck', 'Pickup', 'Van', 'Bus')
   OR type IN ('Light Duty', 'Medium Duty', 'Heavy Duty')
   OR status IN ('Active', 'Maintenance', 'Out-of-Service', 'Inactive', 'Sold')
   OR notes IN ('Demo vehicle', 'In for service');

UPDATE drivers
SET first_name = CASE first_name WHEN 'Chanda' THEN '张' WHEN 'Mwansa' THEN '李' ELSE first_name END,
    last_name = CASE last_name WHEN 'Banda' THEN '建国' WHEN 'Phiri' THEN '志强' ELSE last_name END,
    status = CASE status WHEN 'Active' THEN '在职' WHEN 'Inactive' THEN '停用' WHEN 'On Leave' THEN '休假' ELSE status END
WHERE first_name IN ('Chanda', 'Mwansa') OR last_name IN ('Banda', 'Phiri')
   OR status IN ('Active', 'Inactive', 'On Leave');

UPDATE work_orders
SET status = CASE status
        WHEN 'Open' THEN '待处理' WHEN 'In Progress' THEN '处理中'
        WHEN 'Completed' THEN '已完成' WHEN 'Cancelled' THEN '已取消' ELSE status END,
    repair_category = CASE repair_category
        WHEN 'Scheduled Service' THEN '定期保养' WHEN 'Breakdown' THEN '故障抢修'
        WHEN 'Preventive' THEN '预防性保养' ELSE repair_category END,
    description = CASE description
        WHEN 'Brake pad replacement and oil change' THEN '更换刹车片并更换机油'
        ELSE description END
WHERE status IN ('Open', 'In Progress', 'Completed', 'Cancelled')
   OR repair_category IN ('Scheduled Service', 'Breakdown', 'Preventive')
   OR description = 'Brake pad replacement and oil change';

UPDATE issues
SET title = CASE title WHEN 'Rear tyre puncture' THEN '后轮轮胎扎钉' ELSE title END,
    description = CASE description
        WHEN 'Left rear tyre loses air overnight' THEN '左后轮隔夜胎压下降'
        ELSE description END,
    priority = CASE priority WHEN 'Low' THEN '低' WHEN 'Medium' THEN '中' WHEN 'High' THEN '高' WHEN 'Critical' THEN '紧急' ELSE priority END,
    status = CASE status
        WHEN 'Open' THEN '待处理' WHEN 'In Progress' THEN '处理中'
        WHEN 'Resolved' THEN '已解决' WHEN 'Closed' THEN '已关闭' ELSE status END
WHERE title = 'Rear tyre puncture'
   OR description = 'Left rear tyre loses air overnight'
   OR priority IN ('Low', 'Medium', 'High', 'Critical')
   OR status IN ('Open', 'In Progress', 'Resolved', 'Closed');

UPDATE fuel_entries
SET fuel_type = CASE fuel_type
    WHEN 'Diesel' THEN '柴油' WHEN 'Petrol' THEN '汽油'
    WHEN 'Electric' THEN '纯电' WHEN 'Hybrid' THEN '混合动力' ELSE fuel_type END
WHERE fuel_type IN ('Diesel', 'Petrol', 'Electric', 'Hybrid');

UPDATE inventory_locations
SET name = CASE name WHEN 'Main Store' THEN '主仓库' ELSE name END,
    description = CASE description WHEN 'Central spare parts store' THEN '中心备件库' ELSE description END
WHERE name = 'Main Store' OR description = 'Central spare parts store';

UPDATE parts
SET name = CASE name
    WHEN 'Brake Pad Set' THEN '刹车片套装'
    WHEN 'Engine Oil 15W40 (5L)' THEN '发动机机油 15W40（5升）'
    ELSE name END
WHERE name IN ('Brake Pad Set', 'Engine Oil 15W40 (5L)');

UPDATE inspection_forms
SET status = CASE status WHEN 'Draft' THEN '草稿' WHEN 'Published' THEN '已发布' WHEN 'Archived' THEN '已归档' ELSE status END
WHERE status IN ('Draft', 'Published', 'Archived');

UPDATE inspections
SET status = CASE status WHEN 'Submitted' THEN '已提交' WHEN 'Completed' THEN '已完成' WHEN 'Failed' THEN '未通过' ELSE status END,
    result = CASE result WHEN 'Pass' THEN '通过' WHEN 'Fail' THEN '未通过' WHEN 'Pass with issues' THEN '带问题通过' ELSE result END
WHERE status IN ('Submitted', 'Completed', 'Failed') OR result IN ('Pass', 'Fail', 'Pass with issues');

UPDATE vehicle_renewals
SET recurrence_unit = CASE recurrence_unit WHEN 'days' THEN '天' WHEN 'weeks' THEN '周' WHEN 'months' THEN '月' WHEN 'years' THEN '年' ELSE recurrence_unit END,
    notify_before_unit = CASE notify_before_unit WHEN 'days' THEN '天' WHEN 'weeks' THEN '周' WHEN 'months' THEN '月' WHEN 'years' THEN '年' ELSE notify_before_unit END
WHERE recurrence_unit IN ('days', 'weeks', 'months', 'years') OR notify_before_unit IN ('days', 'weeks', 'months', 'years');

UPDATE notifications
SET title = CASE title WHEN 'Service reminders due' THEN '保养提醒到期' WHEN 'Renewals due' THEN '证件续期到期' ELSE title END,
    body = CASE
        WHEN body LIKE '%scheduled service(s) coming due.%' THEN REPLACE(body, 'scheduled service(s) coming due.', '项计划保养即将到期。')
        WHEN body LIKE '%vehicle renewal(s) coming due.%' THEN REPLACE(body, 'vehicle renewal(s) coming due.', '项车辆证件即将到期。')
        ELSE body END
WHERE title IN ('Service reminders due', 'Renewals due') OR body LIKE '%coming due.%';
