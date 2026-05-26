drop database if exists cntt8_it202_002;
create database cntt8_it202_002;
use cntt8_it202_002;
-- Tạo bảng
create table customers(
	customer_id char(4) primary key,
    full_name varchar(100) not null,
    phone_number varchar(15) not null unique,
    email varchar(50) not null unique,
    join_date date default(current_date())
);
create table insurance_packages(
	package_id char(5) primary key,
    package_name varchar(100) not null unique,
    max_limit decimal(15,2) check(max_limit > 0),
    base_premium decimal(15,2) check(base_premium > 0)
);
create table policies(
	polici_id char(6) primary key,
    customer_id char(4),
    foreign key (customer_id) references customers(customer_id),
    package_id char(5),
    foreign key (package_id) references insurance_packages(package_id),
    start_date date not null,
    end_date date not null,
    status enum('Active', 'Expired', 'Cancelled')
);
create table claims(
	claim_id char(6) primary key,
    polici_id char(6),
    foreign key (polici_id) references policies(polici_id),
    claim_date date not null,
    claim_amount decimal(15,2),
    status enum('Pending', 'Approved', 'Rejected')
);
create table claim_processing_logs(
	log_id int primary key auto_increment,
    claim_id char(6),
    foreign key (claim_id) references claims(claim_id),
    action_detail varchar(100) not null,
    recorded_at datetime default(current_timestamp()),
    processor varchar(20)
);
insert into customers(customer_id, full_name, phone_number, email, join_date) values
('C001', 'Nguyen Hoang Long', '0901112223', 'long.nk@gmail.com', '2024-01-15'),
('C002', 'Tran Thi Kim Anh', '0908887776', 'anh.tk@yahoo.com', '2024-03-10'),
('C003', 'Le Hoang Nam', '0903334445', 'nam.lh@outlook.com', '2025-05-20'),
('C004', 'Pham Minh Duc', '0355556667', 'duc.pm@gmail.com', '2025-08-12'),
('C005', 'Hoang Thu Thao', '0779998881', 'thao.th@gmail.com', '2025-12-20');
insert into insurance_packages(package_id, package_name, max_limit, base_premium) values
('PKG01', 'Bảo hiểm sức khỏe Gold',500000000, 5000000),
('PKG02', 'Bảo hiểm oto Liberty',1000000000, 15000000),
('PKG03', 'Bảo hiểm nhân thọ An Bình',2000000000, 25000000),
('PKG04', 'Bảo hiểm du lịch quốc tế',100000000, 1000000),
('PKG05', 'Bảo hiểm tai nạn 24/7',200000000, 2500000);
insert into policies(polici_id, customer_id, package_id, start_date, end_date, status) values
('POL101','C001', 'PKG01', '2024-01-15', '2025-01-15','Expired'),
('POL102','C002', 'PKG02', '2024-03-10', '2027-03-10','Active'),
('POL103','C003', 'PKG03', '2025-05-20', '2035-05-20','Active'),
('POL104','C004', 'PKG04', '2025-08-12', '2025-09-12','Expired'),
('POL105','C005', 'PKG01', '2026-01-01', '2027-01-01','Active');
insert into claims(claim_id, polici_id, claim_date, claim_amount, status) values
('CLM901', 'POL102', '2024-06-15', 12000000, 'Approved'),
('CLM902', 'POL103', '2025-10-20', 50000000, 'Pending'),
('CLM903', 'POL101', '2024-11-05', 5500000, 'Approved'),
('CLM904', 'POL105', '2026-01-15', 2000000, 'Rejected'),
('CLM905', 'POL102', '2024-06-15', 120000000, 'Approved');
insert into claim_processing_logs(claim_id, action_detail, recorded_at, processor) values
('CLM901', 'Đã nhận hồ sơ hiện trường', '2024-06-15 09:00:00', 'Admin_01'),
('CLM901', 'Chấp nhận bồi thường xe tai nạn', '2024-06-20 14:30:00', 'Admin_01'),
('CLM902', 'Đang thẩm định hồ sơ bệnh án', '2025-10-21 10:00:00', 'Admin_02'),
('CLM903', 'Payment processed to customer', '2024-11-06 10:00:00', 'SYSTEM'),
('CLM904', 'Từ chối do lỗi cố ý của khách hàng', '2026-01-16 16:00:00', 'Admin_03'),
('CLM905', 'Đã thanh toán qua chuyển khoản', '2025-02-15 08:30:00', 'Accountant_01');
-- Câu 2:
SET SQL_SAFE_UPDATES = 0;
update insurance_packages set base_premium = base_premium * 1.15 where max_limit > 500000000;
-- Câu 3:
delete from claim_processing_logs where recorded_at < '2025-06-17';
-- Truy vấn cơ bản:
-- Câu 1:
select polici_id, customer_id,end_date, status from policies where status = 'Active' and end_date > '2027-01-01' and end_date < '2027-12-31';
-- Cau 2:
select full_name, email from customers where full_name like '%Hoang%' and join_date > '2025-01-01';
-- Cau 3:
select claim_id, polici_id, claim_date, claim_amount, status from claims order by claim_amount desc limit 3 offset 1;
-- Truy vấn nâng cao
-- Câu 1:
select c.full_name, i.package_name, p.start_date, cl.claim_amount
from policies p
left join customers c on p.customer_id = c.customer_id
left join insurance_packages i on p.package_id = i.package_id
left join claims cl on p.polici_id = cl.polici_id;
-- Câu 2:
select p.customer_id, c.full_name, cl.claim_amount from policies p left join claims cl on p.polici_id = cl.polici_id left join customers c on c.customer_id = p.customer_id
where cl.status = 'Approved' and cl.claim_amount > 50000000;
-- Cau 3:

-- Trigger
delimiter //
create trigger trg_after_claim_approved
before update on claims
for each row
begin
	
end //
delimiter ;
