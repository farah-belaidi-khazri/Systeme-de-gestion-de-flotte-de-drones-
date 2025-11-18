SHOW VARIABLES LIKE 'collation%';
SHOW FULL COLUMNS FROM db_paris.drones;

ALTER DATABASE db_paris CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;


ALTER TABLE drones CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;


SET collation_connection = 'utf8mb4_0900_ai_ci';
