CREATE DATABASE F1_Management;
USE F1_Management;

-- Phần 1: Tạo cơ sở dữ liệu và các bảng

-- 1. Bảng Teams (Tạo trước vì các bảng khác lấy khóa ngoại từ đây)
CREATE TABLE Teams (
    team_id VARCHAR(5) PRIMARY KEY,
    team_name VARCHAR(100) NOT NULL UNIQUE,
    engine_supplier VARCHAR(100) NOT NULL,
    base_country VARCHAR(50) NOT NULL,
    budget_cap DECIMAL(15,2) NOT NULL
);

-- 2. Bảng Drivers
CREATE TABLE Drivers (
    driver_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    team_id VARCHAR(5) NOT NULL,
    nationality VARCHAR(50) NOT NULL,
    permanent_number INT NOT NULL UNIQUE,
    FOREIGN KEY (team_id) REFERENCES Teams(team_id)
);

-- 3. Bảng Races
CREATE TABLE Races (
    race_id VARCHAR(5) PRIMARY KEY,
    race_name VARCHAR(100) NOT NULL UNIQUE,
    circuit_name VARCHAR(100) NOT NULL,
    race_date DATE NOT NULL,
    total_laps INT NOT NULL
);

-- 4. Bảng Results
CREATE TABLE Results (
    result_id INT PRIMARY KEY AUTO_INCREMENT,
    race_id VARCHAR(5) NOT NULL,
    driver_id VARCHAR(5) NOT NULL,
    grid_position INT NOT NULL,
    finish_position INT, -- Cho phép NULL nếu DNF
    points INT NOT NULL,
    -- Ràng buộc UNIQUE cho cặp (race_id, driver_id) theo yêu cầu đề bài
    UNIQUE (race_id, driver_id),
    FOREIGN KEY (race_id) REFERENCES Races(race_id),
    FOREIGN KEY (driver_id) REFERENCES Drivers(driver_id)
);


INSERT INTO Teams (team_id, team_name, engine_supplier, base_country, budget_cap) VALUES
('T01', 'Red Bull Racing', 'Honda RBPT', 'Austria', 135000000.00),
('T02', 'Mercedes-AMG PETRONAS', 'Mercedes', 'Germany', 135000000.00),
('T03', 'Scuderia Ferrari', 'Ferrari', 'Italy', 135000000.00),
('T04', 'McLaren Formula 1', 'Mercedes', 'UK', 135000000.00),
('T05', 'Aston Martin Aramco', 'Mercedes', 'UK', 135000000.00);

INSERT INTO Drivers (driver_id, full_name, team_id, nationality, permanent_number) VALUES
('D01', 'Max Verstappen', 'T01', 'Netherlands', 1),
('D02', 'Sergio Perez', 'T01', 'Mexico', 11),
('D03', 'Lewis Hamilton', 'T02', 'UK', 44),
('D04', 'Charles Leclerc', 'T03', 'Monaco', 16),
('D05', 'Lando Norris', 'T04', 'UK', 4);

INSERT INTO Races (race_id, race_name, circuit_name, race_date, total_laps) VALUES
('R01', 'Bahrain Grand Prix', 'Bahrain International Circuit', '2025-03-02', 57),
('R02', 'Saudi Arabian GP', 'Jeddah Corniche Circuit', '2025-03-09', 50),
('R03', 'Australian Grand Prix', 'Albert Park Circuit', '2025-03-23', 58),
('R04', 'Japanese Grand Prix', 'Suzuka International Circuit', '2025-04-06', 53);

INSERT INTO Results (result_id, race_id, driver_id, grid_position, finish_position, points) VALUES
(1, 'R01', 'D01', 1, 1, 25),
(2, 'R01', 'D02', 4, 2, 18),
(3, 'R01', 'D03', 9, 7, 6),
(4, 'R02', 'D01', 1, 1, 25),
(5, 'R02', 'D04', 2, 3, 15),
(6, 'R03', 'D05', 3, 1, 25),
(7, 'R03', 'D01', 1, NULL, 0);


-- Cập nhật points cho D01 ở R01 lên 26
UPDATE Results SET points = 26 WHERE race_id = 'R01' AND driver_id = 'D01';

-- Đội T02 đổi nhà cung cấp động cơ
UPDATE Teams SET engine_supplier = 'Ferrari' WHERE team_id = 'T02';

-- Xóa các kết quả DNF (finish_position IS NULL)
DELETE FROM Results WHERE finish_position IS NULL;

-- Thêm ràng buộc điểm số từ 0 - 26
ALTER TABLE Results ADD CONSTRAINT chk_points CHECK (points >= 0 AND points <= 26);

-- Thiết lập giá trị mặc định cho cột engine_supplier
ALTER TABLE Teams ALTER COLUMN engine_supplier SET DEFAULT 'Unknown';

-- Thêm cột hợp đồng cho bảng Drivers
ALTER TABLE Drivers ADD COLUMN contract_expiry DATE;



-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN 

-- 1. Liệt kê các chặng đua diễn ra trong tháng 3 năm 2025.
SELECT * FROM Races 
WHERE MONTH(race_date) = 3 AND YEAR(race_date) = 2025;

-- 2. Lấy thông tin full_name, nationality của các tay đua thuộc đội đua 'T01'.
SELECT full_name, nationality FROM Drivers 
WHERE team_id = 'T01';

-- 3. Hiển thị danh sách các đội đua sắp xếp theo ngân sách giảm dần.
SELECT team_id, team_name, budget_cap FROM Teams 
ORDER BY budget_cap DESC;

-- 4. Lấy ra 3 tay đua có số xe (permanent_number) lớn nhất.
SELECT * FROM Drivers 
ORDER BY permanent_number DESC 
LIMIT 3;

-- 5. Hiển thị race_name, circuit_name từ bảng Races, bỏ qua chặng đầu tiên và lấy 2 chặng tiếp theo.
SELECT race_name, circuit_name FROM Races 
LIMIT 2 OFFSET 1;

-- 6. Cập nhật points = 0 cho tay đua không hoàn thành (finish_position IS NULL).
UPDATE Results 
SET points = 0 
WHERE finish_position IS NULL;

-- 7. Chuyển đổi toàn bộ nationality trong bảng Drivers thành chữ in hoa.
UPDATE Drivers 
SET nationality = UPPER(nationality);

-- 8. Xóa các chặng đua chưa có bất kỳ kết quả nào.
DELETE FROM Races 
WHERE race_id NOT IN (SELECT DISTINCT race_id FROM Results);


-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO (30 điểm)

-- 1. Hiển thị thông tin tay đua về đích trong Top 3 (Dùng JOIN nối 3 bảng)
SELECT rs.result_id, d.full_name, t.team_name, rs.finish_position 
FROM Results rs
JOIN Drivers d ON rs.driver_id = d.driver_id
JOIN Teams t ON d.team_id = t.team_id
WHERE rs.finish_position <= 3;

-- 2. Liệt kê tổng số lần các tay đua của đội đạt vị trí Pole (grid_position = 1)
SELECT t.team_name, COUNT(rs.result_id) AS total_poles
FROM Teams t
JOIN Drivers d ON t.team_id = d.team_id
JOIN Results rs ON d.driver_id = rs.driver_id
WHERE rs.grid_position = 1
GROUP BY t.team_id, t.team_name;

-- 3. Tính tổng điểm của mỗi tay đua
SELECT d.full_name, SUM(rs.points) AS total_points
FROM Drivers d
JOIN Results rs ON d.driver_id = rs.driver_id
GROUP BY d.driver_id, d.full_name;

-- 4. Thống kê số lượng tay đua mỗi quốc tịch (Chỉ lấy >= 2)
SELECT nationality, COUNT(*) AS total_drivers
FROM Drivers
GROUP BY nationality
HAVING COUNT(*) >= 2;

