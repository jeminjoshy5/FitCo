/* FITCO — gym location: admin-managed districts & places (safe to re-run).
   Already included in mp_db_full_demo.sql. */
ALTER TABLE `gym` ADD COLUMN IF NOT EXISTS `gym_district` VARCHAR(50)  NULL AFTER `gym_address`;
ALTER TABLE `gym` ADD COLUMN IF NOT EXISTS `gym_place`    VARCHAR(100) NULL AFTER `gym_district`;

CREATE TABLE IF NOT EXISTS `districts` (
  `district_id` INT AUTO_INCREMENT PRIMARY KEY,
  `name`        VARCHAR(50) NOT NULL UNIQUE,
  `created_at`  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `places` (
  `place_id`    INT AUTO_INCREMENT PRIMARY KEY,
  `district_id` INT NOT NULL,
  `name`        VARCHAR(100) NOT NULL,
  `created_at`  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY `uniq_place_in_district` (`district_id`, `name`),
  FOREIGN KEY (`district_id`) REFERENCES `districts`(`district_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

/* Starter list: the 14 Kerala districts and their main towns. Admins can add/remove more from Admin -> Locations. */
INSERT IGNORE INTO `districts` (`name`) VALUES ('Thiruvananthapuram'), ('Kollam'), ('Pathanamthitta'), ('Alappuzha'), ('Kottayam'), ('Idukki'), ('Ernakulam'), ('Thrissur'), ('Palakkad'), ('Malappuram'), ('Kozhikode'), ('Wayanad'), ('Kannur'), ('Kasaragod');
INSERT IGNORE INTO `places` (`district_id`, `name`) SELECT district_id, p.n FROM `districts`, (SELECT 'Thiruvananthapuram City' AS n UNION ALL SELECT 'Attingal' AS n UNION ALL SELECT 'Balaramapuram' AS n UNION ALL SELECT 'Kattakada' AS n UNION ALL SELECT 'Kazhakkoottam' AS n UNION ALL SELECT 'Kilimanoor' AS n UNION ALL SELECT 'Kovalam' AS n UNION ALL SELECT 'Nedumangad' AS n UNION ALL SELECT 'Neyyattinkara' AS n UNION ALL SELECT 'Parassala' AS n UNION ALL SELECT 'Varkala' AS n UNION ALL SELECT 'Vellarada' AS n) p WHERE `districts`.`name` = 'Thiruvananthapuram';
INSERT IGNORE INTO `places` (`district_id`, `name`) SELECT district_id, p.n FROM `districts`, (SELECT 'Kollam City' AS n UNION ALL SELECT 'Anchal' AS n UNION ALL SELECT 'Chadayamangalam' AS n UNION ALL SELECT 'Chathannoor' AS n UNION ALL SELECT 'Karunagappally' AS n UNION ALL SELECT 'Kottarakkara' AS n UNION ALL SELECT 'Kundara' AS n UNION ALL SELECT 'Paravur' AS n UNION ALL SELECT 'Punalur' AS n UNION ALL SELECT 'Sasthamcotta' AS n) p WHERE `districts`.`name` = 'Kollam';
INSERT IGNORE INTO `places` (`district_id`, `name`) SELECT district_id, p.n FROM `districts`, (SELECT 'Pathanamthitta Town' AS n UNION ALL SELECT 'Adoor' AS n UNION ALL SELECT 'Konni' AS n UNION ALL SELECT 'Kozhencherry' AS n UNION ALL SELECT 'Mallappally' AS n UNION ALL SELECT 'Pandalam' AS n UNION ALL SELECT 'Ranni' AS n UNION ALL SELECT 'Thiruvalla' AS n) p WHERE `districts`.`name` = 'Pathanamthitta';
INSERT IGNORE INTO `places` (`district_id`, `name`) SELECT district_id, p.n FROM `districts`, (SELECT 'Alappuzha City' AS n UNION ALL SELECT 'Ambalappuzha' AS n UNION ALL SELECT 'Chengannur' AS n UNION ALL SELECT 'Cherthala' AS n UNION ALL SELECT 'Haripad' AS n UNION ALL SELECT 'Kayamkulam' AS n UNION ALL SELECT 'Mavelikkara' AS n UNION ALL SELECT 'Kuttanad' AS n) p WHERE `districts`.`name` = 'Alappuzha';
INSERT IGNORE INTO `places` (`district_id`, `name`) SELECT district_id, p.n FROM `districts`, (SELECT 'Kottayam City' AS n UNION ALL SELECT 'Changanassery' AS n UNION ALL SELECT 'Erattupetta' AS n UNION ALL SELECT 'Ettumanoor' AS n UNION ALL SELECT 'Kanjirappally' AS n UNION ALL SELECT 'Pala' AS n UNION ALL SELECT 'Pampady' AS n UNION ALL SELECT 'Vaikom' AS n) p WHERE `districts`.`name` = 'Kottayam';
INSERT IGNORE INTO `places` (`district_id`, `name`) SELECT district_id, p.n FROM `districts`, (SELECT 'Thodupuzha' AS n UNION ALL SELECT 'Adimali' AS n UNION ALL SELECT 'Cheruthoni' AS n UNION ALL SELECT 'Kattappana' AS n UNION ALL SELECT 'Kumily' AS n UNION ALL SELECT 'Munnar' AS n UNION ALL SELECT 'Nedumkandam' AS n UNION ALL SELECT 'Peermade' AS n) p WHERE `districts`.`name` = 'Idukki';
INSERT IGNORE INTO `places` (`district_id`, `name`) SELECT district_id, p.n FROM `districts`, (SELECT 'Kochi City' AS n UNION ALL SELECT 'Aluva' AS n UNION ALL SELECT 'Angamaly' AS n UNION ALL SELECT 'Edappally' AS n UNION ALL SELECT 'Kakkanad' AS n UNION ALL SELECT 'Kolenchery' AS n UNION ALL SELECT 'Kothamangalam' AS n UNION ALL SELECT 'Koothattukulam' AS n UNION ALL SELECT 'Muvattupuzha' AS n UNION ALL SELECT 'North Paravur' AS n UNION ALL SELECT 'Perumbavoor' AS n UNION ALL SELECT 'Piravom' AS n UNION ALL SELECT 'Thrippunithura' AS n UNION ALL SELECT 'Vyttila' AS n) p WHERE `districts`.`name` = 'Ernakulam';
INSERT IGNORE INTO `places` (`district_id`, `name`) SELECT district_id, p.n FROM `districts`, (SELECT 'Thrissur City' AS n UNION ALL SELECT 'Chalakudy' AS n UNION ALL SELECT 'Guruvayur' AS n UNION ALL SELECT 'Irinjalakuda' AS n UNION ALL SELECT 'Kodungallur' AS n UNION ALL SELECT 'Kunnamkulam' AS n UNION ALL SELECT 'Thriprayar' AS n UNION ALL SELECT 'Wadakkanchery' AS n) p WHERE `districts`.`name` = 'Thrissur';
INSERT IGNORE INTO `places` (`district_id`, `name`) SELECT district_id, p.n FROM `districts`, (SELECT 'Palakkad Town' AS n UNION ALL SELECT 'Alathur' AS n UNION ALL SELECT 'Chittur' AS n UNION ALL SELECT 'Mannarkkad' AS n UNION ALL SELECT 'Ottapalam' AS n UNION ALL SELECT 'Pattambi' AS n UNION ALL SELECT 'Shoranur' AS n UNION ALL SELECT 'Vadakkencherry' AS n) p WHERE `districts`.`name` = 'Palakkad';
INSERT IGNORE INTO `places` (`district_id`, `name`) SELECT district_id, p.n FROM `districts`, (SELECT 'Malappuram Town' AS n UNION ALL SELECT 'Kondotty' AS n UNION ALL SELECT 'Kottakkal' AS n UNION ALL SELECT 'Manjeri' AS n UNION ALL SELECT 'Nilambur' AS n UNION ALL SELECT 'Perinthalmanna' AS n UNION ALL SELECT 'Ponnani' AS n UNION ALL SELECT 'Tirur' AS n UNION ALL SELECT 'Tirurangadi' AS n) p WHERE `districts`.`name` = 'Malappuram';
INSERT IGNORE INTO `places` (`district_id`, `name`) SELECT district_id, p.n FROM `districts`, (SELECT 'Kozhikode City' AS n UNION ALL SELECT 'Balussery' AS n UNION ALL SELECT 'Feroke' AS n UNION ALL SELECT 'Koduvally' AS n UNION ALL SELECT 'Koyilandy' AS n UNION ALL SELECT 'Mukkam' AS n UNION ALL SELECT 'Ramanattukara' AS n UNION ALL SELECT 'Thamarassery' AS n UNION ALL SELECT 'Vadakara' AS n) p WHERE `districts`.`name` = 'Kozhikode';
INSERT IGNORE INTO `places` (`district_id`, `name`) SELECT district_id, p.n FROM `districts`, (SELECT 'Kalpetta' AS n UNION ALL SELECT 'Mananthavady' AS n UNION ALL SELECT 'Meenangadi' AS n UNION ALL SELECT 'Pulpally' AS n UNION ALL SELECT 'Sulthan Bathery' AS n UNION ALL SELECT 'Vythiri' AS n) p WHERE `districts`.`name` = 'Wayanad';
INSERT IGNORE INTO `places` (`district_id`, `name`) SELECT district_id, p.n FROM `districts`, (SELECT 'Kannur City' AS n UNION ALL SELECT 'Iritty' AS n UNION ALL SELECT 'Kuthuparamba' AS n UNION ALL SELECT 'Mattanur' AS n UNION ALL SELECT 'Payyanur' AS n UNION ALL SELECT 'Taliparamba' AS n UNION ALL SELECT 'Thalassery' AS n) p WHERE `districts`.`name` = 'Kannur';
INSERT IGNORE INTO `places` (`district_id`, `name`) SELECT district_id, p.n FROM `districts`, (SELECT 'Kasaragod Town' AS n UNION ALL SELECT 'Kanhangad' AS n UNION ALL SELECT 'Manjeshwaram' AS n UNION ALL SELECT 'Nileshwaram' AS n UNION ALL SELECT 'Uppala' AS n UNION ALL SELECT 'Vellarikundu' AS n) p WHERE `districts`.`name` = 'Kasaragod';

/* Change-trainer requests were removed from the member module */
DROP TABLE IF EXISTS `trainer_change_requests`;
