/* =====================================================================
   FITCO — mp_db: COMPLETE DATABASE (schema + your data + demo data)
   =====================================================================
   Works on a brand-new system: it creates the mp_db database itself.
   phpMyAdmin: click the server (no database selected) -> Import ->
   choose this file -> Go.
   Command line: mysql -u root < mp_db_full_demo.sql

   If mp_db already exists, this REPLACES every FITCO table. Your own
   records are restored from your 29 Nov 2026 8:12 PM export.

   Demo data dates are relative to the import day — re-import on demo
   morning so "today" / "expiring soon" / "expired" are correct.

   Logins: admin@fitco.com / admin123 · demo owners & users / demo123
   (full list in DEMO_GUIDE.md)
   ===================================================================== */

CREATE DATABASE IF NOT EXISTS `mp_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `mp_db`;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS `trainer_change_requests`;
DROP TABLE IF EXISTS `places`;
DROP TABLE IF EXISTS `districts`;
DROP TABLE IF EXISTS `workout_plans`;
DROP TABLE IF EXISTS `user_splits`;
DROP TABLE IF EXISTS `split_exercises`;
DROP TABLE IF EXISTS `users`;
DROP TABLE IF EXISTS `trainers`;
DROP TABLE IF EXISTS `payments`;
DROP TABLE IF EXISTS `membership_plans`;
DROP TABLE IF EXISTS `memberships`;
DROP TABLE IF EXISTS `members`;
DROP TABLE IF EXISTS `gym`;
DROP TABLE IF EXISTS `bmi_records`;
DROP TABLE IF EXISTS `attendance`;
DROP TABLE IF EXISTS `admins`;
SET FOREIGN_KEY_CHECKS = 1;

/* ---------- PART 1: schema + your existing data ---------- */

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

CREATE TABLE `admins` (
  `admin_id` int(11) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `password` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO `admins` (`admin_id`, `full_name`, `email`, `password`, `created_at`) VALUES
(1, 'Platform Admin', 'admin@fitco.com', 'admin123', '2026-09-12 08:14:22');

CREATE TABLE `attendance` (
  `attendance_id` int(11) NOT NULL,
  `member_id` int(11) NOT NULL,
  `gym_id` int(11) NOT NULL,
  `check_in_date` date NOT NULL,
  `check_in_time` time NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `bmi_records` (
  `bmi_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `height` decimal(5,2) NOT NULL COMMENT 'cm',
  `weight` decimal(5,2) NOT NULL COMMENT 'kg',
  `bmi` decimal(4,1) NOT NULL,
  `category` varchar(30) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO `bmi_records` (`bmi_id`, `user_id`, `height`, `weight`, `bmi`, `category`, `created_at`) VALUES
(14, 6, 171.00, 59.00, 20.2, 'Normal weight', '2026-09-12 12:24:50'),
(15, 6, 174.00, 55.00, 18.2, 'Underweight', '2026-09-28 07:38:03'),
(16, 6, 179.00, 85.00, 26.5, 'Overweight', '2026-09-28 07:52:35');

CREATE TABLE `gym` (
  `gym_id` int(11) NOT NULL,
  `gym_name` varchar(150) NOT NULL,
  `owner_name` varchar(150) NOT NULL,
  `gym_email` varchar(200) NOT NULL,
  `gym_address` varchar(350) NOT NULL,
  `gym_mno` varchar(20) NOT NULL,
  `gym_alt_mno` varchar(20) NOT NULL,
  `gym_license` varchar(150) NOT NULL,
  `gym_pass` varchar(100) NOT NULL,
  `status` enum('pending','approved','rejected','suspended') NOT NULL DEFAULT 'pending',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO `gym` (`gym_id`, `gym_name`, `owner_name`, `gym_email`, `gym_address`, `gym_mno`, `gym_alt_mno`, `gym_license`, `gym_pass`, `status`, `created_at`) VALUES
(8, 'COSMO FITNESS CENTER', 'Ajith', 'jeminjoshypadinjarekuttu@gmail.com', 'Puthupaddy p.o,kothmangalam', '+917994107367', '+917994107533', 'license_fb73ecc45edeb38b.png', 'Jeminjoshy5$', 'approved', '2026-09-12 12:07:42');

CREATE TABLE `members` (
  `member_id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `gym_id` int(11) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `email` varchar(150) DEFAULT NULL,
  `phone` varchar(15) NOT NULL,
  `gender` enum('male','female','other') DEFAULT NULL,
  `dob` date DEFAULT NULL,
  `address` text DEFAULT NULL,
  `trainer_id` int(11) DEFAULT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `joined_date` date NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO `members` (`member_id`, `user_id`, `gym_id`, `full_name`, `email`, `phone`, `gender`, `dob`, `address`, `trainer_id`, `status`, `joined_date`, `created_at`) VALUES
(3, 6, 8, 'Adarsh', 'jeminjoshy04@gmail.com', '+917994107367', 'male', '2000-11-07', 'Pulluvazhi p.o,Perumbavoor', NULL, 'active', '2026-09-12', '2026-09-12 12:19:58');

CREATE TABLE `memberships` (
  `membership_id` int(11) NOT NULL,
  `member_id` int(11) NOT NULL,
  `plan_id` int(11) NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `status` enum('active','expired','cancelled') NOT NULL DEFAULT 'active',
  `is_renewal` tinyint(1) NOT NULL DEFAULT 0,
  `previous_membership_id` int(11) DEFAULT NULL,
  `expiry_reminder_sent_at` date DEFAULT NULL,
  `expired_notice_sent_at` date DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO `memberships` (`membership_id`, `member_id`, `plan_id`, `start_date`, `end_date`, `status`, `is_renewal`, `previous_membership_id`, `expiry_reminder_sent_at`, `expired_notice_sent_at`, `created_at`) VALUES
(2, 3, 2, '2026-09-12', '2026-10-12', 'expired', 0, NULL, NULL, NULL, '2026-09-12 12:34:44'),
(3, 3, 2, '2026-10-13', '2026-11-12', 'expired', 1, 2, NULL, NULL, '2026-09-28 07:37:19'),
(4, 3, 2, '2026-11-13', '2026-12-13', 'active', 1, 3, NULL, NULL, '2026-09-28 07:54:36');

CREATE TABLE `membership_plans` (
  `plan_id` int(11) NOT NULL,
  `gym_id` int(11) NOT NULL,
  `plan_name` varchar(100) NOT NULL,
  `duration_days` int(11) NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `description` text DEFAULT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO `membership_plans` (`plan_id`, `gym_id`, `plan_name`, `duration_days`, `price`, `description`, `status`, `created_at`) VALUES
(2, 8, 'Monthly Budget Plan', 30, 750.00, 'Members can access all the facilities in the gym,No Personal Trainer.', 'active', '2026-09-12 12:30:50');

CREATE TABLE `payments` (
  `payment_id` int(11) NOT NULL,
  `member_id` int(11) NOT NULL,
  `membership_id` int(11) DEFAULT NULL,
  `amount` decimal(10,2) NOT NULL,
  `payment_method` varchar(30) NOT NULL DEFAULT 'cash',
  `status` enum('paid','pending') NOT NULL DEFAULT 'paid',
  `payment_date` date NOT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO `payments` (`payment_id`, `member_id`, `membership_id`, `amount`, `payment_method`, `status`, `payment_date`, `notes`, `created_at`) VALUES
(2, 3, 2, 750.00, 'razorpay', 'paid', '2026-09-12', 'Razorpay payment pay_sim_3712107ead533286 / order order_sim_f784f6dd688a8488', '2026-09-12 12:34:44'),
(3, 3, 3, 750.00, 'razorpay', 'paid', '2026-09-28', 'Razorpay payment pay_sim_728cd0d9744f61e9 / order order_sim_322228a4eb3691c1', '2026-09-28 07:37:19'),
(4, 3, 4, 750.00, 'razorpay', 'paid', '2026-09-28', 'Razorpay payment pay_sim_b39df5bc0e0a0dc8 / order order_sim_71b0ca41f5204626', '2026-09-28 07:54:36');

CREATE TABLE `split_exercises` (
  `id` int(11) NOT NULL,
  `split_id` int(11) NOT NULL,
  `body_part` varchar(40) NOT NULL,
  `exercise_name` varchar(100) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO `split_exercises` (`id`, `split_id`, `body_part`, `exercise_name`, `created_at`) VALUES
(11, 5, 'chest', 'Incline Dumbbell Press', '2026-09-12 12:27:19'),
(12, 5, 'chest', 'Cable Crossover', '2026-09-12 12:27:19'),
(13, 5, 'back', 'Lat Pulldown', '2026-09-12 12:27:19'),
(14, 5, 'back', 'T-Bar Row', '2026-09-12 12:27:19'),
(15, 5, 'biceps', 'Dumbbell Hammer Curl', '2026-09-12 12:27:19');

CREATE TABLE `trainers` (
  `trainer_id` int(11) NOT NULL,
  `gym_id` int(11) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `email` varchar(150) DEFAULT NULL,
  `phone` varchar(15) DEFAULT NULL,
  `specialization` varchar(100) DEFAULT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `users` (
  `user_id` int(11) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `mobile` varchar(15) NOT NULL,
  `address` text DEFAULT NULL,
  `profile_photo` varchar(255) DEFAULT NULL,
  `emergency_contact_name` varchar(100) DEFAULT NULL,
  `emergency_contact_phone` varchar(15) DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `status` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO `users` (`user_id`, `full_name`, `email`, `mobile`, `address`, `profile_photo`, `emergency_contact_name`, `emergency_contact_phone`, `password`, `created_at`, `updated_at`, `status`) VALUES
(6, 'Adarsh', 'jeminjoshy04@gmail.com', '+917994107367', 'Padinjarekuttu(H),Koothattukulam', NULL, 'John Doe', '434324i42343', 'Jeminjoshy5$', '2026-09-12 12:23:14', NULL, '');

CREATE TABLE `user_splits` (
  `split_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `split_type` varchar(30) NOT NULL COMMENT 'ppl | bro | custom',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO `user_splits` (`split_id`, `user_id`, `split_type`, `created_at`) VALUES
(5, 6, 'ppl', '2026-09-12 12:27:19');

CREATE TABLE `workout_plans` (
  `workout_plan_id` int(11) NOT NULL,
  `member_id` int(11) NOT NULL,
  `trainer_id` int(11) DEFAULT NULL,
  `title` varchar(150) NOT NULL,
  `details` text DEFAULT NULL,
  `assigned_date` date NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

ALTER TABLE `admins`
  ADD PRIMARY KEY (`admin_id`),
  ADD UNIQUE KEY `email` (`email`);

ALTER TABLE `attendance`
  ADD PRIMARY KEY (`attendance_id`),
  ADD UNIQUE KEY `uniq_member_day` (`member_id`,`check_in_date`),
  ADD KEY `gym_id` (`gym_id`);

ALTER TABLE `bmi_records`
  ADD PRIMARY KEY (`bmi_id`),
  ADD KEY `user_id` (`user_id`);

ALTER TABLE `gym`
  ADD PRIMARY KEY (`gym_id`);

ALTER TABLE `members`
  ADD PRIMARY KEY (`member_id`),
  ADD UNIQUE KEY `uniq_members_user_id` (`user_id`),
  ADD KEY `gym_id` (`gym_id`),
  ADD KEY `trainer_id` (`trainer_id`);

ALTER TABLE `memberships`
  ADD PRIMARY KEY (`membership_id`),
  ADD KEY `member_id` (`member_id`),
  ADD KEY `plan_id` (`plan_id`),
  ADD KEY `previous_membership_id` (`previous_membership_id`);

ALTER TABLE `membership_plans`
  ADD PRIMARY KEY (`plan_id`),
  ADD KEY `gym_id` (`gym_id`);

ALTER TABLE `payments`
  ADD PRIMARY KEY (`payment_id`),
  ADD KEY `member_id` (`member_id`),
  ADD KEY `membership_id` (`membership_id`);

ALTER TABLE `split_exercises`
  ADD PRIMARY KEY (`id`),
  ADD KEY `split_id` (`split_id`);

ALTER TABLE `trainers`
  ADD PRIMARY KEY (`trainer_id`),
  ADD KEY `gym_id` (`gym_id`);

ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `email` (`email`);

ALTER TABLE `user_splits`
  ADD PRIMARY KEY (`split_id`),
  ADD KEY `user_id` (`user_id`);

ALTER TABLE `workout_plans`
  ADD PRIMARY KEY (`workout_plan_id`),
  ADD KEY `member_id` (`member_id`),
  ADD KEY `trainer_id` (`trainer_id`);

ALTER TABLE `admins`
  MODIFY `admin_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

ALTER TABLE `attendance`
  MODIFY `attendance_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `bmi_records`
  MODIFY `bmi_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

ALTER TABLE `gym`
  MODIFY `gym_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

ALTER TABLE `members`
  MODIFY `member_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

ALTER TABLE `memberships`
  MODIFY `membership_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

ALTER TABLE `membership_plans`
  MODIFY `plan_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

ALTER TABLE `payments`
  MODIFY `payment_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

ALTER TABLE `split_exercises`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

ALTER TABLE `trainers`
  MODIFY `trainer_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

ALTER TABLE `users`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

ALTER TABLE `user_splits`
  MODIFY `split_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

ALTER TABLE `workout_plans`
  MODIFY `workout_plan_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `attendance`
  ADD CONSTRAINT `attendance_ibfk_1` FOREIGN KEY (`member_id`) REFERENCES `members` (`member_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `attendance_ibfk_2` FOREIGN KEY (`gym_id`) REFERENCES `gym` (`gym_id`) ON DELETE CASCADE;

ALTER TABLE `bmi_records`
  ADD CONSTRAINT `bmi_records_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

ALTER TABLE `members`
  ADD CONSTRAINT `fk_members_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE SET NULL,
  ADD CONSTRAINT `members_ibfk_1` FOREIGN KEY (`gym_id`) REFERENCES `gym` (`gym_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `members_ibfk_2` FOREIGN KEY (`trainer_id`) REFERENCES `trainers` (`trainer_id`) ON DELETE SET NULL;

ALTER TABLE `memberships`
  ADD CONSTRAINT `memberships_ibfk_1` FOREIGN KEY (`member_id`) REFERENCES `members` (`member_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `memberships_ibfk_2` FOREIGN KEY (`plan_id`) REFERENCES `membership_plans` (`plan_id`),
  ADD CONSTRAINT `memberships_ibfk_3` FOREIGN KEY (`previous_membership_id`) REFERENCES `memberships` (`membership_id`) ON DELETE SET NULL;

ALTER TABLE `membership_plans`
  ADD CONSTRAINT `membership_plans_ibfk_1` FOREIGN KEY (`gym_id`) REFERENCES `gym` (`gym_id`) ON DELETE CASCADE;

ALTER TABLE `payments`
  ADD CONSTRAINT `payments_ibfk_1` FOREIGN KEY (`member_id`) REFERENCES `members` (`member_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `payments_ibfk_2` FOREIGN KEY (`membership_id`) REFERENCES `memberships` (`membership_id`) ON DELETE SET NULL;

ALTER TABLE `split_exercises`
  ADD CONSTRAINT `split_exercises_ibfk_1` FOREIGN KEY (`split_id`) REFERENCES `user_splits` (`split_id`) ON DELETE CASCADE;

ALTER TABLE `trainers`
  ADD CONSTRAINT `trainers_ibfk_1` FOREIGN KEY (`gym_id`) REFERENCES `gym` (`gym_id`) ON DELETE CASCADE;

ALTER TABLE `user_splits`
  ADD CONSTRAINT `user_splits_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

ALTER TABLE `workout_plans`
  ADD CONSTRAINT `workout_plans_ibfk_1` FOREIGN KEY (`member_id`) REFERENCES `members` (`member_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `workout_plans_ibfk_2` FOREIGN KEY (`trainer_id`) REFERENCES `trainers` (`trainer_id`) ON DELETE SET NULL;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

/* ---------- PART 2: schema updates + demo data ---------- */

SET NAMES utf8mb4;
START TRANSACTION;

/* 0. Fixes to the live schema (safe to re-run) */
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

/* users.status had no default, so signups were saved with a blank status */
/* (and didn't show under the admin's "Active" filter). */
ALTER TABLE `users` MODIFY `status` VARCHAR(50) NOT NULL DEFAULT 'active';
UPDATE `users` SET `status`='active' WHERE `status`='' OR `status` IS NULL;

/* 1. Remove previous demo rows (ID >= 100) so this file is re-runnable */
DELETE FROM attendance       WHERE attendance_id >= 100 OR member_id >= 100;
DELETE FROM workout_plans    WHERE workout_plan_id >= 100 OR member_id >= 100;
DELETE FROM payments         WHERE payment_id >= 100 OR member_id >= 100;
UPDATE memberships SET previous_membership_id = NULL WHERE membership_id >= 100;
DELETE FROM memberships      WHERE membership_id >= 100 OR member_id >= 100;
UPDATE members SET trainer_id = NULL WHERE trainer_id >= 100;
DELETE FROM members          WHERE member_id >= 100;
DELETE FROM membership_plans WHERE plan_id >= 100;
DELETE FROM trainers         WHERE trainer_id >= 100;
DELETE FROM split_exercises  WHERE id >= 100;
DELETE FROM user_splits      WHERE split_id >= 100;
DELETE FROM bmi_records      WHERE bmi_id >= 100;
DELETE FROM users            WHERE user_id >= 100;
DELETE FROM gym              WHERE gym_id >= 100;
DELETE FROM admins           WHERE admin_id >= 100;

/* 2. Gyms — one per approval status so the admin panel has something to review */
INSERT INTO gym (gym_id,gym_name,owner_name,gym_email,gym_address,gym_district,gym_place,gym_mno,gym_alt_mno,gym_license,gym_pass,status,created_at) VALUES
(101,'IRON PARADISE GYM','Suresh Kumar','ironparadise@example.com','MG Road, Ernakulam, Kochi - 682016','Ernakulam','Kochi City','+919847012345','+919847012346','license_fb73ecc45edeb38b.png','demo123','approved',TIMESTAMP((CURDATE() - INTERVAL 240 DAY), '11:15:00')),
(102,'FITZONE HEALTH CLUB','Deepa Varghese','fitzone@example.com','Round North, Thrissur - 680001','Thrissur','Thrissur City','+919895123456','+919895123457','license_5576356730a5c485.png','demo123','approved',TIMESTAMP((CURDATE() - INTERVAL 150 DAY), '11:15:00')),
(103,'MUSCLE FACTORY','Nikhil Raj','musclefactory@example.com','Bank Junction, Aluva - 683101','Ernakulam','Aluva','+919746234567','+919746234568','license_969b51624732afa8.png','demo123','pending',TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '11:15:00')),
(104,'POWERHOUSE FITNESS STUDIO','Fathima Beevi','powerhouse@example.com','Infopark Road, Kakkanad - 682030','Ernakulam','Kakkanad','+919633345678','+919633345679','license_fb73ecc45edeb38b.png','demo123','pending',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '11:15:00')),
(105,'FLEX GYM','Joseph Mathew','flexgym@example.com','Near KSRTC Stand, Muvattupuzha - 686661','Ernakulam','Muvattupuzha','+919562456789','+919562456780','license_5576356730a5c485.png','demo123','rejected',TIMESTAMP((CURDATE() - INTERVAL 40 DAY), '11:15:00')),
(106,'TITAN FITNESS','Manoj Pillai','titanfitness@example.com','KK Road, Kottayam - 686001','Kottayam','Kottayam City','+919447567890','+919447567891','license_969b51624732afa8.png','demo123','suspended',TIMESTAMP((CURDATE() - INTERVAL 200 DAY), '11:15:00'));

/* Your gym COSMO FITNESS CENTER (Puthupaddy, Kothamangalam) */
UPDATE gym SET gym_district='Ernakulam', gym_place='Kothamangalam' WHERE gym_id = 8;

/* 3. Trainers */
INSERT INTO trainers (trainer_id,gym_id,full_name,email,phone,specialization,status,created_at) VALUES
(101,8,'Rahul Menon','rahul.trainer@example.com','+919400111001','Strength & Conditioning','active',TIMESTAMP((CURDATE() - INTERVAL 88 DAY), '10:00:00')),
(102,8,'Anjali Nair','anjali.trainer@example.com','+919400111002','Yoga & Flexibility','active',TIMESTAMP((CURDATE() - INTERVAL 66 DAY), '10:00:00')),
(103,8,'Arjun Das','arjun.trainer@example.com','+919400111003','Weight Loss & Cardio','active',TIMESTAMP((CURDATE() - INTERVAL 130 DAY), '10:00:00')),
(104,8,'Sneha Thomas','sneha.trainer@example.com','+919400111004','CrossFit & HIIT','active',TIMESTAMP((CURDATE() - INTERVAL 122 DAY), '10:00:00')),
(105,8,'Vishnu Prasad','vishnu.trainer@example.com','+919400111005','Bodybuilding','inactive',TIMESTAMP((CURDATE() - INTERVAL 117 DAY), '10:00:00')),
(106,101,'Kiran Joseph','kiran.ip@example.com','+919400222001','Powerlifting','active',TIMESTAMP((CURDATE() - INTERVAL 95 DAY), '10:00:00')),
(107,101,'Meera Krishnan','meera.ip@example.com','+919400222002','Functional Training','active',TIMESTAMP((CURDATE() - INTERVAL 86 DAY), '10:00:00')),
(108,102,'Abhilash George','abhilash.fz@example.com','+919400333001','Strength & Conditioning','active',TIMESTAMP((CURDATE() - INTERVAL 199 DAY), '10:00:00')),
(109,106,'Ramesh Babu','ramesh.tf@example.com','+919400444001','Bodybuilding','active',TIMESTAMP((CURDATE() - INTERVAL 82 DAY), '10:00:00'));

/* 4. Membership plans (COSMO keeps your existing 'Monthly Budget Plan', id 2) */
INSERT INTO membership_plans (plan_id,gym_id,plan_name,duration_days,price,description,status,created_at) VALUES
(101,8,'Monthly Premium (with PT)',30,1500.00,'Full gym access plus a dedicated personal trainer, monthly body-composition check and diet guidance.','active',TIMESTAMP((CURDATE() - INTERVAL 208 DAY), '10:00:00')),
(102,8,'Quarterly Plan',90,2000.00,'3 months of full gym access, locker included. Best value for regulars.','active',TIMESTAMP((CURDATE() - INTERVAL 108 DAY), '10:00:00')),
(103,8,'Half-Yearly Plan',180,3800.00,'6 months full access, 2 free PT sessions per month, locker and towel service.','active',TIMESTAMP((CURDATE() - INTERVAL 107 DAY), '10:00:00')),
(104,8,'Annual Plan',365,7000.00,'12 months full access, monthly PT review, free fitness assessment every quarter.','active',TIMESTAMP((CURDATE() - INTERVAL 123 DAY), '10:00:00')),
(105,8,'Student Monthly',30,600.00,'Discounted monthly plan for college students (ID required). Off-peak hours only.','inactive',TIMESTAMP((CURDATE() - INTERVAL 155 DAY), '10:00:00')),
(106,101,'Monthly',30,1200.00,'Full gym access.','active',TIMESTAMP((CURDATE() - INTERVAL 159 DAY), '10:00:00')),
(107,101,'Quarterly',90,3200.00,'3 months full access.','active',TIMESTAMP((CURDATE() - INTERVAL 229 DAY), '10:00:00')),
(108,102,'Monthly',30,1000.00,'Full gym access.','active',TIMESTAMP((CURDATE() - INTERVAL 106 DAY), '10:00:00')),
(109,102,'Annual',365,9000.00,'12 months full access with PT.','active',TIMESTAMP((CURDATE() - INTERVAL 150 DAY), '10:00:00')),
(110,106,'Monthly',30,900.00,'Full gym access.','active',TIMESTAMP((CURDATE() - INTERVAL 207 DAY), '10:00:00'));

/* 5. App users (member self-service accounts) — password demo123 */
INSERT INTO users (user_id,full_name,email,mobile,address,profile_photo,emergency_contact_name,emergency_contact_phone,password,created_at,status) VALUES
(101,'Sruthi Thomas','sruthi.thomas@example.com','+919810872248','House No. 184, Kolenchery',NULL,'Nandu Paul','+919449682169','demo123',TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '09:30:00'),'active'),
(102,'Libin Nair','libin.nair@example.com','+919822448136','Flat 10B, Kothamangalam',NULL,'Reshma Menon','+919435748341','demo123',TIMESTAMP((CURDATE() - INTERVAL 94 DAY), '09:30:00'),'active'),
(103,'Rohit Nair','rohit.nair@example.com','+919860806024','Flat 10B, Piravom',NULL,'Lekshmi Abraham','+919460888017','demo123',TIMESTAMP((CURDATE() - INTERVAL 119 DAY), '09:30:00'),'active'),
(104,'Bincy Joseph','bincy.joseph@example.com','+919898753260','Flat 2B, Aluva',NULL,'Faizal Krishnan','+919486384014','demo123',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '09:30:00'),'active'),
(105,'Midhun Menon','midhun.menon@example.com','+919859684848','House No. 146, Piravom',NULL,'Haritha Kurian','+919483542887','demo123',TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '09:30:00'),'active'),
(106,'Rohit Paul','rohit.paul@example.com','+919842857966','House No. 148, Angamaly',NULL,'Aiswarya Thomas','+919448508907','demo123',TIMESTAMP((CURDATE() - INTERVAL 84 DAY), '09:30:00'),'active'),
(107,'Basil Varghese','basil.varghese@example.com','+919814308421','Flat 4B, Kolenchery',NULL,'Gopika Kurian','+919487844239','demo123',TIMESTAMP((CURDATE() - INTERVAL 59 DAY), '09:30:00'),'active'),
(108,'Nandu Sebastian','nandu.sebastian@example.com','+919896282117','Flat 4B, Piravom',NULL,'Sruthi Abraham','+919453251559','demo123',TIMESTAMP((CURDATE() - INTERVAL 39 DAY), '09:30:00'),'active'),
(109,'Sanjay Kurian','sanjay.kurian@example.com','+919858586340','House No. 262, Perumbavoor',NULL,'Neethu Mathew','+919469345683','demo123',TIMESTAMP((CURDATE() - INTERVAL 99 DAY), '09:30:00'),'inactive'),
(110,'Devika Raj','devika.raj@example.com','+919866661351','Flat 10B, Edappally',NULL,'Gokul George','+919473509974','demo123',TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '09:30:00'),'active'),
(111,'Rohit Antony','rohit.antony@example.com','+919811980765','House No. 53, Aluva',NULL,'Divya Menon','+919479182797','demo123',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '09:30:00'),'active'),
(112,'Ajay Pillai','ajay.pillai@example.com','+919741523529','House No. 354, Aluva',NULL,'Bincy Antony','+919440150759','demo123',TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '09:30:00'),'active'),
(113,'Aiswarya Joseph','aiswarya.joseph@example.com','+919792043803','House No. 47, Kakkanad',NULL,'Hari Mathew','+919465625330','demo123',TIMESTAMP((CURDATE() - INTERVAL 30 DAY), '09:30:00'),'active'),
(114,'Gokul Paul','gokul.paul@example.com','+919776354180','House No. 214, Kolenchery',NULL,'Divya Kurian','+919429806690','demo123',TIMESTAMP((CURDATE() - INTERVAL 22 DAY), '09:30:00'),'active'),
(115,'Dinesh Raj','dinesh.raj@example.com','+919733607110','House No. 366, Edappally',NULL,'Lekshmi Varghese','+919472350830','demo123',TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '09:30:00'),'active');

/* 6. Gym members (the owner's roster). user_id links a roster row to an app account. */
INSERT INTO members (member_id,user_id,gym_id,full_name,email,phone,gender,dob,address,trainer_id,status,joined_date,created_at) VALUES
(101,101,8,'Sruthi Thomas','sruthi.thomas@example.com','+919810872248','female','1990-12-14','House No. 184, Kolenchery',101,'active',(CURDATE() - INTERVAL 20 DAY),TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '10:05:00')),
(102,102,8,'Libin Nair','libin.nair@example.com','+919822448136','male','1997-02-12','Flat 10B, Kothamangalam',102,'active',(CURDATE() - INTERVAL 95 DAY),TIMESTAMP((CURDATE() - INTERVAL 95 DAY), '10:05:00')),
(103,103,8,'Rohit Nair','rohit.nair@example.com','+919860806024','male','1987-09-10','Flat 10B, Piravom',103,'active',(CURDATE() - INTERVAL 120 DAY),TIMESTAMP((CURDATE() - INTERVAL 120 DAY), '10:05:00')),
(104,104,8,'Bincy Joseph','bincy.joseph@example.com','+919898753260','female','1992-05-03','Flat 2B, Aluva',101,'active',(CURDATE() - INTERVAL 27 DAY),TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '10:05:00')),
(105,105,8,'Midhun Menon','midhun.menon@example.com','+919859684848','male','1996-04-22','House No. 146, Piravom',104,'active',(CURDATE() - INTERVAL 28 DAY),TIMESTAMP((CURDATE() - INTERVAL 28 DAY), '10:05:00')),
(106,106,8,'Rohit Paul','rohit.paul@example.com','+919842857966','male','1990-08-13','House No. 148, Angamaly',NULL,'active',(CURDATE() - INTERVAL 85 DAY),TIMESTAMP((CURDATE() - INTERVAL 85 DAY), '10:05:00')),
(107,107,8,'Basil Varghese','basil.varghese@example.com','+919814308421','male','1995-07-09','Flat 4B, Kolenchery',103,'active',(CURDATE() - INTERVAL 60 DAY),TIMESTAMP((CURDATE() - INTERVAL 60 DAY), '10:05:00')),
(108,108,8,'Nandu Sebastian','nandu.sebastian@example.com','+919896282117','male','1999-03-09','Flat 4B, Piravom',102,'active',(CURDATE() - INTERVAL 40 DAY),TIMESTAMP((CURDATE() - INTERVAL 40 DAY), '10:05:00')),
(109,109,8,'Sanjay Kurian','sanjay.kurian@example.com','+919858586340','male','1992-03-17','House No. 262, Perumbavoor',101,'active',(CURDATE() - INTERVAL 100 DAY),TIMESTAMP((CURDATE() - INTERVAL 100 DAY), '10:05:00')),
(110,110,8,'Devika Raj','devika.raj@example.com','+919866661351','female','2004-02-13','Flat 10B, Edappally',104,'active',(CURDATE() - INTERVAL 5 DAY),TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '10:05:00')),
(111,NULL,8,'Reshma Antony','reshma.antony@example.com','+919811540956','female','1988-11-18','Flat 5B, Perumbavoor',101,'active',(CURDATE() - INTERVAL 150 DAY),TIMESTAMP((CURDATE() - INTERVAL 150 DAY), '10:05:00')),
(112,NULL,8,'Devika Mathew','devika.mathew@example.com','+919810435578','female','1993-09-25','House No. 101, Aluva',103,'active',(CURDATE() - INTERVAL 10 DAY),TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '10:05:00')),
(113,NULL,8,'Akhil Krishnan','akhil.krishnan@example.com','+919836697396','male','1989-06-25','House No. 92, Piravom',NULL,'active',(CURDATE() - INTERVAL 33 DAY),TIMESTAMP((CURDATE() - INTERVAL 33 DAY), '10:05:00')),
(114,NULL,8,'Aiswarya Nair','aiswarya.nair@example.com','+919858718453','female','1994-04-02','House No. 133, Perumbavoor',102,'active',(CURDATE() - INTERVAL 55 DAY),TIMESTAMP((CURDATE() - INTERVAL 55 DAY), '10:05:00')),
(115,NULL,8,'Christo Raj','christo.raj@example.com','+919881498611','male','1989-03-22','House No. 253, Aluva',104,'active',(CURDATE() - INTERVAL 200 DAY),TIMESTAMP((CURDATE() - INTERVAL 200 DAY), '10:05:00')),
(116,NULL,8,'Ajay Kurian','ajay.kurian@example.com','+919838427073','male','2002-12-23','Flat 12B, Thodupuzha',NULL,'active',CURDATE(),TIMESTAMP(CURDATE(), '10:05:00')),
(117,NULL,8,'Midhun Mathew','midhun.mathew@example.com','+919879467853','male','1999-02-08','Flat 2B, Kothamangalam',101,'active',CURDATE(),TIMESTAMP(CURDATE(), '10:05:00')),
(118,NULL,8,'Hari Krishnan','hari.krishnan@example.com','+919839557077','male','1985-02-23','House No. 333, Perumbavoor',103,'active',(CURDATE() - INTERVAL 45 DAY),TIMESTAMP((CURDATE() - INTERVAL 45 DAY), '10:05:00')),
(119,NULL,8,'Akhil Varghese','akhil.varghese@example.com','+919847376585','male','2000-04-18','Flat 12B, Kolenchery',NULL,'active',(CURDATE() - INTERVAL 24 DAY),TIMESTAMP((CURDATE() - INTERVAL 24 DAY), '10:05:00')),
(120,NULL,8,'Sreejith Varghese','sreejith.varghese@example.com','+919822660194','male','1988-11-14','Flat 7B, Kakkanad',102,'active',(CURDATE() - INTERVAL 70 DAY),TIMESTAMP((CURDATE() - INTERVAL 70 DAY), '10:05:00')),
(121,NULL,8,'Basil Abraham','basil.abraham@example.com','+919897705310','male','2005-02-02','Flat 12B, Perumbavoor',NULL,'inactive',(CURDATE() - INTERVAL 90 DAY),TIMESTAMP((CURDATE() - INTERVAL 90 DAY), '10:05:00')),
(122,NULL,8,'Gopika George','gopika.george@example.com','+919870211891','female','1989-07-06','House No. 152, Perumbavoor',NULL,'active',(CURDATE() - INTERVAL 1 DAY),TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '10:05:00')),
(123,NULL,8,'Rohit Antony','rohit.antony@example.com','+919811980765','male','1987-04-06','Flat 8B, Kolenchery',NULL,'active',(CURDATE() - INTERVAL 12 DAY),TIMESTAMP((CURDATE() - INTERVAL 12 DAY), '10:05:00')),
(124,NULL,8,'Basil Menon','basil.menon@example.com','+919860864911','male','1985-07-09','Flat 5B, Edappally',101,'active',(CURDATE() - INTERVAL 300 DAY),TIMESTAMP((CURDATE() - INTERVAL 300 DAY), '10:05:00')),
(125,NULL,8,'Vivek Menon','vivek.menon@example.com','+919835487660','male','1994-04-02','House No. 306, Angamaly',104,'active',(CURDATE() - INTERVAL 15 DAY),TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '10:05:00')),
(126,NULL,101,'Neethu George','neethu.george@example.com','+919881286543','female','1990-01-17','House No. 51, Piravom',106,'active',(CURDATE() - INTERVAL 20 DAY),TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '10:05:00')),
(127,NULL,101,'Hari Kurian','hari.kurian@example.com','+919826090908','male','2003-04-19','House No. 314, Thodupuzha',106,'active',(CURDATE() - INTERVAL 50 DAY),TIMESTAMP((CURDATE() - INTERVAL 50 DAY), '10:05:00')),
(128,NULL,101,'Akhil Pillai','akhil.pillai@example.com','+919844999379','male','1991-11-23','Flat 4B, Thodupuzha',NULL,'active',(CURDATE() - INTERVAL 80 DAY),TIMESTAMP((CURDATE() - INTERVAL 80 DAY), '10:05:00')),
(129,NULL,101,'Kevin Mathew','kevin.mathew@example.com','+919852436584','male','1987-01-15','House No. 328, Perumbavoor',106,'active',(CURDATE() - INTERVAL 27 DAY),TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '10:05:00')),
(130,NULL,101,'Haritha Menon','haritha.menon@example.com','+919856843172','female','1987-04-12','Flat 3B, Edappally',NULL,'active',(CURDATE() - INTERVAL 40 DAY),TIMESTAMP((CURDATE() - INTERVAL 40 DAY), '10:05:00')),
(131,NULL,101,'Anu George','anu.george@example.com','+919811049999','female','2002-05-22','Flat 3B, Perumbavoor',NULL,'active',(CURDATE() - INTERVAL 3 DAY),TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '10:05:00')),
(132,NULL,101,'Eldho Thomas','eldho.thomas@example.com','+919847816686','male','2004-04-23','Flat 4B, Edappally',106,'active',(CURDATE() - INTERVAL 1 DAY),TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '10:05:00')),
(133,NULL,101,'Anu Kurian','anu.kurian@example.com','+919847135391','female','1986-01-11','Flat 11B, Muvattupuzha',107,'active',CURDATE(),TIMESTAMP(CURDATE(), '10:05:00')),
(134,NULL,102,'Sreejith George','sreejith.george@example.com','+919811297845','male','1988-02-23','House No. 86, Angamaly',NULL,'active',(CURDATE() - INTERVAL 10 DAY),TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '10:05:00')),
(135,NULL,102,'Basil Thomas','basil.thomas@example.com','+919858942697','male','1986-06-07','House No. 359, Angamaly',108,'active',(CURDATE() - INTERVAL 60 DAY),TIMESTAMP((CURDATE() - INTERVAL 60 DAY), '10:05:00')),
(136,NULL,102,'Eldho Sebastian','eldho.sebastian@example.com','+919841774346','male','1990-03-14','Flat 3B, Thodupuzha',NULL,'active',(CURDATE() - INTERVAL 26 DAY),TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '10:05:00')),
(137,NULL,102,'Divya Nair','divya.nair@example.com','+919861343880','female','1986-08-08','Flat 8B, Aluva',108,'active',(CURDATE() - INTERVAL 45 DAY),TIMESTAMP((CURDATE() - INTERVAL 45 DAY), '10:05:00')),
(138,NULL,102,'Anu Varghese','anu.varghese@example.com','+919863481198','female','1995-05-28','Flat 5B, Edappally',108,'active',(CURDATE() - INTERVAL 2 DAY),TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '10:05:00')),
(139,NULL,102,'Rohit Pillai','rohit.pillai@example.com','+919813704481','male','1988-05-06','House No. 307, Perumbavoor',NULL,'active',(CURDATE() - INTERVAL 150 DAY),TIMESTAMP((CURDATE() - INTERVAL 150 DAY), '10:05:00')),
(140,NULL,106,'Midhun Paul','midhun.paul@example.com','+919852101056','male','1998-10-17','House No. 69, Aluva',109,'active',(CURDATE() - INTERVAL 70 DAY),TIMESTAMP((CURDATE() - INTERVAL 70 DAY), '10:05:00')),
(141,NULL,106,'Lekshmi Joseph','lekshmi.joseph@example.com','+919879782527','female','2002-11-24','House No. 389, Angamaly',109,'active',(CURDATE() - INTERVAL 45 DAY),TIMESTAMP((CURDATE() - INTERVAL 45 DAY), '10:05:00')),
(142,NULL,106,'Libin Krishnan','libin.krishnan@example.com','+919852133044','male','1988-12-10','Flat 5B, Angamaly',109,'active',(CURDATE() - INTERVAL 20 DAY),TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '10:05:00'));

/* Your existing member Adarsh (member 3) gets a trainer */
UPDATE members SET trainer_id = 101 WHERE member_id = 3;

/* 7. Memberships — active, expiring this week, expired, renewal chains (is_renewal + previous_membership_id) */
INSERT INTO memberships (membership_id,member_id,plan_id,start_date,end_date,status,is_renewal,previous_membership_id,expiry_reminder_sent_at,expired_notice_sent_at,created_at) VALUES
(101,101,101,(CURDATE() - INTERVAL 20 DAY),(CURDATE() + INTERVAL 10 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '10:20:00')),
(102,102,2,(CURDATE() - INTERVAL 95 DAY),(CURDATE() - INTERVAL 65 DAY),'expired',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 95 DAY), '10:20:00')),
(103,102,102,(CURDATE() - INTERVAL 65 DAY),(CURDATE() + INTERVAL 25 DAY),'active',1,102,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 65 DAY), '10:20:00')),
(104,103,104,(CURDATE() - INTERVAL 120 DAY),(CURDATE() + INTERVAL 245 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 120 DAY), '10:20:00')),
(105,104,2,(CURDATE() - INTERVAL 27 DAY),(CURDATE() + INTERVAL 3 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '10:20:00')),
(106,105,2,(CURDATE() - INTERVAL 28 DAY),(CURDATE() + INTERVAL 2 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 28 DAY), '10:20:00')),
(107,106,102,(CURDATE() - INTERVAL 85 DAY),(CURDATE() + INTERVAL 5 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 85 DAY), '10:20:00')),
(108,107,2,(CURDATE() - INTERVAL 60 DAY),(CURDATE() - INTERVAL 30 DAY),'expired',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 60 DAY), '10:20:00')),
(109,107,2,(CURDATE() - INTERVAL 29 DAY),(CURDATE() + INTERVAL 1 DAY),'active',1,108,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 29 DAY), '10:20:00')),
(110,108,2,(CURDATE() - INTERVAL 40 DAY),(CURDATE() - INTERVAL 10 DAY),'expired',0,NULL,NULL,(CURDATE() - INTERVAL 9 DAY),TIMESTAMP((CURDATE() - INTERVAL 40 DAY), '10:20:00')),
(111,109,103,(CURDATE() - INTERVAL 100 DAY),(CURDATE() + INTERVAL 80 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 100 DAY), '10:20:00')),
(112,110,101,(CURDATE() - INTERVAL 5 DAY),(CURDATE() + INTERVAL 25 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '10:20:00')),
(113,111,2,(CURDATE() - INTERVAL 150 DAY),(CURDATE() - INTERVAL 120 DAY),'expired',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 150 DAY), '10:20:00')),
(114,111,102,(CURDATE() - INTERVAL 120 DAY),(CURDATE() - INTERVAL 30 DAY),'expired',1,113,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 120 DAY), '10:20:00')),
(115,111,103,(CURDATE() - INTERVAL 30 DAY),(CURDATE() + INTERVAL 150 DAY),'active',1,114,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 30 DAY), '10:20:00')),
(116,112,102,(CURDATE() - INTERVAL 10 DAY),(CURDATE() + INTERVAL 80 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '10:20:00')),
(117,113,2,(CURDATE() - INTERVAL 33 DAY),(CURDATE() - INTERVAL 3 DAY),'expired',0,NULL,NULL,(CURDATE() - INTERVAL 2 DAY),TIMESTAMP((CURDATE() - INTERVAL 33 DAY), '10:20:00')),
(118,114,2,(CURDATE() - INTERVAL 55 DAY),(CURDATE() - INTERVAL 25 DAY),'expired',0,NULL,NULL,(CURDATE() - INTERVAL 24 DAY),TIMESTAMP((CURDATE() - INTERVAL 55 DAY), '10:20:00')),
(119,115,104,(CURDATE() - INTERVAL 200 DAY),(CURDATE() + INTERVAL 165 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 200 DAY), '10:20:00')),
(120,116,2,CURDATE(),(CURDATE() + INTERVAL 30 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP(CURDATE(), '10:20:00')),
(121,117,101,CURDATE(),(CURDATE() + INTERVAL 30 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP(CURDATE(), '10:20:00')),
(122,118,102,(CURDATE() - INTERVAL 45 DAY),(CURDATE() + INTERVAL 45 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 45 DAY), '10:20:00')),
(123,119,2,(CURDATE() - INTERVAL 24 DAY),(CURDATE() + INTERVAL 6 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 24 DAY), '10:20:00')),
(124,120,103,(CURDATE() - INTERVAL 70 DAY),(CURDATE() + INTERVAL 110 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 70 DAY), '10:20:00')),
(125,121,2,(CURDATE() - INTERVAL 90 DAY),(CURDATE() - INTERVAL 60 DAY),'expired',0,NULL,NULL,(CURDATE() - INTERVAL 59 DAY),TIMESTAMP((CURDATE() - INTERVAL 90 DAY), '10:20:00')),
(126,123,2,(CURDATE() - INTERVAL 12 DAY),(CURDATE() + INTERVAL 18 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 12 DAY), '10:20:00')),
(127,124,104,(CURDATE() - INTERVAL 300 DAY),(CURDATE() + INTERVAL 65 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 300 DAY), '10:20:00')),
(128,125,102,(CURDATE() - INTERVAL 15 DAY),(CURDATE() + INTERVAL 75 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '10:20:00')),
(129,126,106,(CURDATE() - INTERVAL 20 DAY),(CURDATE() + INTERVAL 10 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '10:20:00')),
(130,127,106,(CURDATE() - INTERVAL 50 DAY),(CURDATE() - INTERVAL 20 DAY),'expired',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 50 DAY), '10:20:00')),
(131,127,107,(CURDATE() - INTERVAL 20 DAY),(CURDATE() + INTERVAL 70 DAY),'active',1,130,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '10:20:00')),
(132,128,107,(CURDATE() - INTERVAL 80 DAY),(CURDATE() + INTERVAL 10 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 80 DAY), '10:20:00')),
(133,129,106,(CURDATE() - INTERVAL 27 DAY),(CURDATE() + INTERVAL 3 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '10:20:00')),
(134,130,106,(CURDATE() - INTERVAL 40 DAY),(CURDATE() - INTERVAL 10 DAY),'expired',0,NULL,NULL,(CURDATE() - INTERVAL 9 DAY),TIMESTAMP((CURDATE() - INTERVAL 40 DAY), '10:20:00')),
(135,131,106,(CURDATE() - INTERVAL 3 DAY),(CURDATE() + INTERVAL 27 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '10:20:00')),
(136,132,107,(CURDATE() - INTERVAL 1 DAY),(CURDATE() + INTERVAL 89 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '10:20:00')),
(137,133,106,CURDATE(),(CURDATE() + INTERVAL 30 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP(CURDATE(), '10:20:00')),
(138,134,108,(CURDATE() - INTERVAL 10 DAY),(CURDATE() + INTERVAL 20 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '10:20:00')),
(139,135,109,(CURDATE() - INTERVAL 60 DAY),(CURDATE() + INTERVAL 305 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 60 DAY), '10:20:00')),
(140,136,108,(CURDATE() - INTERVAL 26 DAY),(CURDATE() + INTERVAL 4 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '10:20:00')),
(141,137,108,(CURDATE() - INTERVAL 45 DAY),(CURDATE() - INTERVAL 15 DAY),'expired',0,NULL,NULL,(CURDATE() - INTERVAL 14 DAY),TIMESTAMP((CURDATE() - INTERVAL 45 DAY), '10:20:00')),
(142,138,108,(CURDATE() - INTERVAL 2 DAY),(CURDATE() + INTERVAL 28 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '10:20:00')),
(143,139,109,(CURDATE() - INTERVAL 150 DAY),(CURDATE() + INTERVAL 215 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 150 DAY), '10:20:00')),
(144,140,110,(CURDATE() - INTERVAL 70 DAY),(CURDATE() - INTERVAL 40 DAY),'expired',0,NULL,NULL,(CURDATE() - INTERVAL 39 DAY),TIMESTAMP((CURDATE() - INTERVAL 70 DAY), '10:20:00')),
(145,141,110,(CURDATE() - INTERVAL 45 DAY),(CURDATE() - INTERVAL 15 DAY),'expired',0,NULL,NULL,(CURDATE() - INTERVAL 14 DAY),TIMESTAMP((CURDATE() - INTERVAL 45 DAY), '10:20:00')),
(146,142,110,(CURDATE() - INTERVAL 20 DAY),(CURDATE() + INTERVAL 10 DAY),'active',0,NULL,NULL,NULL,TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '10:20:00'));

/* 8. Payments — one per membership period; mix of cash / UPI / card / bank transfer / Razorpay (simulated), some pending */
INSERT INTO payments (payment_id,member_id,membership_id,amount,payment_method,status,payment_date,notes,created_at) VALUES
(101,101,101,1500.00,'upi','paid',(CURDATE() - INTERVAL 20 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '10:21:00')),
(102,102,102,750.00,'cash','paid',(CURDATE() - INTERVAL 95 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 95 DAY), '10:21:00')),
(103,102,103,2000.00,'upi','paid',(CURDATE() - INTERVAL 65 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 65 DAY), '10:21:00')),
(104,103,104,7000.00,'bank_transfer','paid',(CURDATE() - INTERVAL 120 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 120 DAY), '10:21:00')),
(105,104,105,750.00,'razorpay','paid',(CURDATE() - INTERVAL 27 DAY),'Razorpay payment pay_sim_3fcb75468eb22579 / order order_sim_d92c9227eadf5085',TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '10:21:00')),
(106,105,106,750.00,'cash','paid',(CURDATE() - INTERVAL 28 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 28 DAY), '10:21:00')),
(107,106,107,2000.00,'upi','paid',(CURDATE() - INTERVAL 85 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 85 DAY), '10:21:00')),
(108,107,108,750.00,'cash','paid',(CURDATE() - INTERVAL 60 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 60 DAY), '10:21:00')),
(109,107,109,750.00,'cash','paid',(CURDATE() - INTERVAL 29 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 29 DAY), '10:21:00')),
(110,108,110,750.00,'upi','paid',(CURDATE() - INTERVAL 40 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 40 DAY), '10:21:00')),
(111,109,111,3800.00,'card','paid',(CURDATE() - INTERVAL 100 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 100 DAY), '10:21:00')),
(112,110,112,1500.00,'razorpay','paid',(CURDATE() - INTERVAL 5 DAY),'Razorpay payment pay_sim_74daaebf1f115b76 / order order_sim_cd29a36f222282e1',TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '10:21:00')),
(113,111,113,750.00,'cash','paid',(CURDATE() - INTERVAL 150 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 150 DAY), '10:21:00')),
(114,111,114,2000.00,'cash','paid',(CURDATE() - INTERVAL 120 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 120 DAY), '10:21:00')),
(115,111,115,3800.00,'upi','paid',(CURDATE() - INTERVAL 30 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 30 DAY), '10:21:00')),
(116,112,116,2000.00,'upi','pending',(CURDATE() - INTERVAL 10 DAY),'Member will pay at the front desk',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '10:21:00')),
(117,113,117,750.00,'cash','paid',(CURDATE() - INTERVAL 33 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 33 DAY), '10:21:00')),
(118,114,118,750.00,'cash','paid',(CURDATE() - INTERVAL 55 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 55 DAY), '10:21:00')),
(119,115,119,7000.00,'bank_transfer','paid',(CURDATE() - INTERVAL 200 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 200 DAY), '10:21:00')),
(120,116,120,750.00,'cash','paid',CURDATE(),NULL,TIMESTAMP(CURDATE(), '10:21:00')),
(121,117,121,1500.00,'upi','paid',CURDATE(),NULL,TIMESTAMP(CURDATE(), '10:21:00')),
(122,118,122,2000.00,'card','paid',(CURDATE() - INTERVAL 45 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 45 DAY), '10:21:00')),
(123,119,123,750.00,'cash','pending',(CURDATE() - INTERVAL 24 DAY),'Member will pay at the front desk',TIMESTAMP((CURDATE() - INTERVAL 24 DAY), '10:21:00')),
(124,120,124,3800.00,'upi','paid',(CURDATE() - INTERVAL 70 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 70 DAY), '10:21:00')),
(125,121,125,750.00,'cash','paid',(CURDATE() - INTERVAL 90 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 90 DAY), '10:21:00')),
(126,123,126,750.00,'cash','paid',(CURDATE() - INTERVAL 12 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 12 DAY), '10:21:00')),
(127,124,127,7000.00,'bank_transfer','paid',(CURDATE() - INTERVAL 300 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 300 DAY), '10:21:00')),
(128,125,128,2000.00,'upi','paid',(CURDATE() - INTERVAL 15 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '10:21:00')),
(129,126,129,1200.00,'upi','paid',(CURDATE() - INTERVAL 20 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '10:21:00')),
(130,127,130,1200.00,'cash','paid',(CURDATE() - INTERVAL 50 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 50 DAY), '10:21:00')),
(131,127,131,3200.00,'upi','paid',(CURDATE() - INTERVAL 20 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '10:21:00')),
(132,128,132,3200.00,'card','paid',(CURDATE() - INTERVAL 80 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 80 DAY), '10:21:00')),
(133,129,133,1200.00,'cash','paid',(CURDATE() - INTERVAL 27 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '10:21:00')),
(134,130,134,1200.00,'cash','paid',(CURDATE() - INTERVAL 40 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 40 DAY), '10:21:00')),
(135,131,135,1200.00,'upi','paid',(CURDATE() - INTERVAL 3 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '10:21:00')),
(136,132,136,3200.00,'card','paid',(CURDATE() - INTERVAL 1 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '10:21:00')),
(137,133,137,1200.00,'cash','paid',CURDATE(),NULL,TIMESTAMP(CURDATE(), '10:21:00')),
(138,134,138,1000.00,'upi','paid',(CURDATE() - INTERVAL 10 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '10:21:00')),
(139,135,139,9000.00,'bank_transfer','paid',(CURDATE() - INTERVAL 60 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 60 DAY), '10:21:00')),
(140,136,140,1000.00,'cash','paid',(CURDATE() - INTERVAL 26 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '10:21:00')),
(141,137,141,1000.00,'cash','paid',(CURDATE() - INTERVAL 45 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 45 DAY), '10:21:00')),
(142,138,142,1000.00,'upi','pending',(CURDATE() - INTERVAL 2 DAY),'Member will pay at the front desk',TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '10:21:00')),
(143,139,143,9000.00,'card','paid',(CURDATE() - INTERVAL 150 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 150 DAY), '10:21:00')),
(144,140,144,900.00,'cash','paid',(CURDATE() - INTERVAL 70 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 70 DAY), '10:21:00')),
(145,141,145,900.00,'upi','paid',(CURDATE() - INTERVAL 45 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 45 DAY), '10:21:00')),
(146,142,146,900.00,'cash','paid',(CURDATE() - INTERVAL 20 DAY),NULL,TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '10:21:00'));

/* 9. Attendance — 943 check-ins over the last ~3 months, plus today's log */
INSERT INTO attendance (attendance_id,member_id,gym_id,check_in_date,check_in_time,created_at) VALUES
(101,3,8,(CURDATE() - INTERVAL 75 DAY),'07:35:38',TIMESTAMP((CURDATE() - INTERVAL 75 DAY), '07:00:00')),
(102,3,8,(CURDATE() - INTERVAL 74 DAY),'07:39:52',TIMESTAMP((CURDATE() - INTERVAL 74 DAY), '07:00:00')),
(103,3,8,(CURDATE() - INTERVAL 72 DAY),'07:28:57',TIMESTAMP((CURDATE() - INTERVAL 72 DAY), '07:00:00')),
(104,3,8,(CURDATE() - INTERVAL 71 DAY),'07:28:16',TIMESTAMP((CURDATE() - INTERVAL 71 DAY), '07:00:00')),
(105,3,8,(CURDATE() - INTERVAL 68 DAY),'07:31:40',TIMESTAMP((CURDATE() - INTERVAL 68 DAY), '07:00:00')),
(106,3,8,(CURDATE() - INTERVAL 67 DAY),'07:04:45',TIMESTAMP((CURDATE() - INTERVAL 67 DAY), '07:00:00')),
(107,3,8,(CURDATE() - INTERVAL 66 DAY),'06:21:20',TIMESTAMP((CURDATE() - INTERVAL 66 DAY), '06:00:00')),
(108,3,8,(CURDATE() - INTERVAL 64 DAY),'06:14:24',TIMESTAMP((CURDATE() - INTERVAL 64 DAY), '06:00:00')),
(109,3,8,(CURDATE() - INTERVAL 63 DAY),'08:13:04',TIMESTAMP((CURDATE() - INTERVAL 63 DAY), '08:00:00')),
(110,3,8,(CURDATE() - INTERVAL 62 DAY),'06:34:29',TIMESTAMP((CURDATE() - INTERVAL 62 DAY), '06:00:00')),
(111,3,8,(CURDATE() - INTERVAL 61 DAY),'06:53:26',TIMESTAMP((CURDATE() - INTERVAL 61 DAY), '06:00:00')),
(112,3,8,(CURDATE() - INTERVAL 60 DAY),'07:44:01',TIMESTAMP((CURDATE() - INTERVAL 60 DAY), '07:00:00')),
(113,3,8,(CURDATE() - INTERVAL 57 DAY),'05:22:19',TIMESTAMP((CURDATE() - INTERVAL 57 DAY), '05:00:00')),
(114,3,8,(CURDATE() - INTERVAL 53 DAY),'08:47:34',TIMESTAMP((CURDATE() - INTERVAL 53 DAY), '08:00:00')),
(115,3,8,(CURDATE() - INTERVAL 50 DAY),'06:27:31',TIMESTAMP((CURDATE() - INTERVAL 50 DAY), '06:00:00')),
(116,3,8,(CURDATE() - INTERVAL 49 DAY),'06:42:43',TIMESTAMP((CURDATE() - INTERVAL 49 DAY), '06:00:00')),
(117,3,8,(CURDATE() - INTERVAL 43 DAY),'07:37:36',TIMESTAMP((CURDATE() - INTERVAL 43 DAY), '07:00:00')),
(118,3,8,(CURDATE() - INTERVAL 42 DAY),'05:41:27',TIMESTAMP((CURDATE() - INTERVAL 42 DAY), '05:00:00')),
(119,3,8,(CURDATE() - INTERVAL 41 DAY),'07:11:03',TIMESTAMP((CURDATE() - INTERVAL 41 DAY), '07:00:00')),
(120,3,8,(CURDATE() - INTERVAL 40 DAY),'06:13:29',TIMESTAMP((CURDATE() - INTERVAL 40 DAY), '06:00:00')),
(121,3,8,(CURDATE() - INTERVAL 39 DAY),'07:17:48',TIMESTAMP((CURDATE() - INTERVAL 39 DAY), '07:00:00')),
(122,3,8,(CURDATE() - INTERVAL 37 DAY),'05:30:01',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '05:00:00')),
(123,3,8,(CURDATE() - INTERVAL 35 DAY),'06:14:41',TIMESTAMP((CURDATE() - INTERVAL 35 DAY), '06:00:00')),
(124,3,8,(CURDATE() - INTERVAL 34 DAY),'08:02:48',TIMESTAMP((CURDATE() - INTERVAL 34 DAY), '08:00:00')),
(125,3,8,(CURDATE() - INTERVAL 33 DAY),'06:12:53',TIMESTAMP((CURDATE() - INTERVAL 33 DAY), '06:00:00')),
(126,3,8,(CURDATE() - INTERVAL 32 DAY),'06:15:08',TIMESTAMP((CURDATE() - INTERVAL 32 DAY), '06:00:00')),
(127,3,8,(CURDATE() - INTERVAL 31 DAY),'05:36:13',TIMESTAMP((CURDATE() - INTERVAL 31 DAY), '05:00:00')),
(128,3,8,(CURDATE() - INTERVAL 30 DAY),'06:49:23',TIMESTAMP((CURDATE() - INTERVAL 30 DAY), '06:00:00')),
(129,3,8,(CURDATE() - INTERVAL 29 DAY),'07:47:45',TIMESTAMP((CURDATE() - INTERVAL 29 DAY), '07:00:00')),
(130,3,8,(CURDATE() - INTERVAL 28 DAY),'06:19:06',TIMESTAMP((CURDATE() - INTERVAL 28 DAY), '06:00:00')),
(131,3,8,(CURDATE() - INTERVAL 27 DAY),'06:36:43',TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '06:00:00')),
(132,3,8,(CURDATE() - INTERVAL 25 DAY),'08:12:04',TIMESTAMP((CURDATE() - INTERVAL 25 DAY), '08:00:00')),
(133,3,8,(CURDATE() - INTERVAL 24 DAY),'08:15:06',TIMESTAMP((CURDATE() - INTERVAL 24 DAY), '08:00:00')),
(134,3,8,(CURDATE() - INTERVAL 23 DAY),'06:54:43',TIMESTAMP((CURDATE() - INTERVAL 23 DAY), '06:00:00')),
(135,3,8,(CURDATE() - INTERVAL 22 DAY),'05:50:36',TIMESTAMP((CURDATE() - INTERVAL 22 DAY), '05:00:00')),
(136,3,8,(CURDATE() - INTERVAL 20 DAY),'07:42:23',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '07:00:00')),
(137,3,8,(CURDATE() - INTERVAL 19 DAY),'08:21:00',TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '08:00:00')),
(138,3,8,(CURDATE() - INTERVAL 16 DAY),'06:40:57',TIMESTAMP((CURDATE() - INTERVAL 16 DAY), '06:00:00')),
(139,3,8,(CURDATE() - INTERVAL 13 DAY),'08:33:41',TIMESTAMP((CURDATE() - INTERVAL 13 DAY), '08:00:00')),
(140,3,8,(CURDATE() - INTERVAL 12 DAY),'07:49:30',TIMESTAMP((CURDATE() - INTERVAL 12 DAY), '07:00:00')),
(141,3,8,(CURDATE() - INTERVAL 11 DAY),'08:37:17',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '08:00:00')),
(142,3,8,(CURDATE() - INTERVAL 10 DAY),'06:53:59',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '06:00:00')),
(143,3,8,(CURDATE() - INTERVAL 9 DAY),'07:15:48',TIMESTAMP((CURDATE() - INTERVAL 9 DAY), '07:00:00')),
(144,3,8,(CURDATE() - INTERVAL 8 DAY),'07:42:24',TIMESTAMP((CURDATE() - INTERVAL 8 DAY), '07:00:00')),
(145,3,8,(CURDATE() - INTERVAL 7 DAY),'07:54:20',TIMESTAMP((CURDATE() - INTERVAL 7 DAY), '07:00:00')),
(146,3,8,(CURDATE() - INTERVAL 6 DAY),'06:22:51',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '06:00:00')),
(147,3,8,(CURDATE() - INTERVAL 5 DAY),'06:56:38',TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '06:00:00')),
(148,3,8,(CURDATE() - INTERVAL 3 DAY),'05:33:12',TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '05:00:00')),
(149,3,8,(CURDATE() - INTERVAL 2 DAY),'08:26:31',TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '08:00:00')),
(150,3,8,(CURDATE() - INTERVAL 1 DAY),'06:44:30',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '06:00:00')),
(151,3,8,CURDATE(),'06:42:10',TIMESTAMP(CURDATE(), '06:42:00')),
(152,101,8,(CURDATE() - INTERVAL 20 DAY),'06:14:25',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '06:00:00')),
(153,101,8,(CURDATE() - INTERVAL 19 DAY),'06:42:37',TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '06:00:00')),
(154,101,8,(CURDATE() - INTERVAL 18 DAY),'07:33:22',TIMESTAMP((CURDATE() - INTERVAL 18 DAY), '07:00:00')),
(155,101,8,(CURDATE() - INTERVAL 17 DAY),'08:35:21',TIMESTAMP((CURDATE() - INTERVAL 17 DAY), '08:00:00')),
(156,101,8,(CURDATE() - INTERVAL 16 DAY),'07:17:19',TIMESTAMP((CURDATE() - INTERVAL 16 DAY), '07:00:00')),
(157,101,8,(CURDATE() - INTERVAL 15 DAY),'05:46:12',TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '05:00:00')),
(158,101,8,(CURDATE() - INTERVAL 14 DAY),'08:34:48',TIMESTAMP((CURDATE() - INTERVAL 14 DAY), '08:00:00')),
(159,101,8,(CURDATE() - INTERVAL 13 DAY),'06:13:47',TIMESTAMP((CURDATE() - INTERVAL 13 DAY), '06:00:00')),
(160,101,8,(CURDATE() - INTERVAL 12 DAY),'08:37:48',TIMESTAMP((CURDATE() - INTERVAL 12 DAY), '08:00:00')),
(161,101,8,(CURDATE() - INTERVAL 11 DAY),'06:06:53',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '06:00:00')),
(162,101,8,(CURDATE() - INTERVAL 10 DAY),'06:23:11',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '06:00:00')),
(163,101,8,(CURDATE() - INTERVAL 9 DAY),'08:34:08',TIMESTAMP((CURDATE() - INTERVAL 9 DAY), '08:00:00')),
(164,101,8,(CURDATE() - INTERVAL 8 DAY),'05:35:18',TIMESTAMP((CURDATE() - INTERVAL 8 DAY), '05:00:00')),
(165,101,8,(CURDATE() - INTERVAL 7 DAY),'06:40:55',TIMESTAMP((CURDATE() - INTERVAL 7 DAY), '06:00:00')),
(166,101,8,(CURDATE() - INTERVAL 5 DAY),'05:36:18',TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '05:00:00')),
(167,101,8,(CURDATE() - INTERVAL 4 DAY),'07:21:11',TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '07:00:00')),
(168,101,8,(CURDATE() - INTERVAL 2 DAY),'07:07:52',TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '07:00:00')),
(169,101,8,(CURDATE() - INTERVAL 1 DAY),'07:04:36',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '07:00:00')),
(170,102,8,(CURDATE() - INTERVAL 88 DAY),'06:07:35',TIMESTAMP((CURDATE() - INTERVAL 88 DAY), '06:00:00')),
(171,102,8,(CURDATE() - INTERVAL 84 DAY),'07:24:28',TIMESTAMP((CURDATE() - INTERVAL 84 DAY), '07:00:00')),
(172,102,8,(CURDATE() - INTERVAL 82 DAY),'07:27:19',TIMESTAMP((CURDATE() - INTERVAL 82 DAY), '07:00:00')),
(173,102,8,(CURDATE() - INTERVAL 80 DAY),'08:06:48',TIMESTAMP((CURDATE() - INTERVAL 80 DAY), '08:00:00')),
(174,102,8,(CURDATE() - INTERVAL 79 DAY),'06:16:42',TIMESTAMP((CURDATE() - INTERVAL 79 DAY), '06:00:00')),
(175,102,8,(CURDATE() - INTERVAL 78 DAY),'06:11:35',TIMESTAMP((CURDATE() - INTERVAL 78 DAY), '06:00:00')),
(176,102,8,(CURDATE() - INTERVAL 77 DAY),'05:26:28',TIMESTAMP((CURDATE() - INTERVAL 77 DAY), '05:00:00')),
(177,102,8,(CURDATE() - INTERVAL 74 DAY),'06:45:18',TIMESTAMP((CURDATE() - INTERVAL 74 DAY), '06:00:00')),
(178,102,8,(CURDATE() - INTERVAL 60 DAY),'06:50:19',TIMESTAMP((CURDATE() - INTERVAL 60 DAY), '06:00:00')),
(179,102,8,(CURDATE() - INTERVAL 54 DAY),'07:17:32',TIMESTAMP((CURDATE() - INTERVAL 54 DAY), '07:00:00')),
(180,102,8,(CURDATE() - INTERVAL 47 DAY),'06:43:53',TIMESTAMP((CURDATE() - INTERVAL 47 DAY), '06:00:00')),
(181,102,8,(CURDATE() - INTERVAL 44 DAY),'08:52:17',TIMESTAMP((CURDATE() - INTERVAL 44 DAY), '08:00:00')),
(182,102,8,(CURDATE() - INTERVAL 41 DAY),'07:41:28',TIMESTAMP((CURDATE() - INTERVAL 41 DAY), '07:00:00')),
(183,102,8,(CURDATE() - INTERVAL 39 DAY),'07:27:40',TIMESTAMP((CURDATE() - INTERVAL 39 DAY), '07:00:00')),
(184,102,8,(CURDATE() - INTERVAL 34 DAY),'05:54:10',TIMESTAMP((CURDATE() - INTERVAL 34 DAY), '05:00:00')),
(185,102,8,(CURDATE() - INTERVAL 33 DAY),'08:31:18',TIMESTAMP((CURDATE() - INTERVAL 33 DAY), '08:00:00')),
(186,102,8,(CURDATE() - INTERVAL 29 DAY),'05:20:16',TIMESTAMP((CURDATE() - INTERVAL 29 DAY), '05:00:00')),
(187,102,8,(CURDATE() - INTERVAL 28 DAY),'07:55:32',TIMESTAMP((CURDATE() - INTERVAL 28 DAY), '07:00:00')),
(188,102,8,(CURDATE() - INTERVAL 26 DAY),'07:29:26',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '07:00:00')),
(189,102,8,(CURDATE() - INTERVAL 25 DAY),'07:23:39',TIMESTAMP((CURDATE() - INTERVAL 25 DAY), '07:00:00')),
(190,102,8,(CURDATE() - INTERVAL 21 DAY),'07:08:59',TIMESTAMP((CURDATE() - INTERVAL 21 DAY), '07:00:00')),
(191,102,8,(CURDATE() - INTERVAL 20 DAY),'08:31:07',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '08:00:00')),
(192,102,8,(CURDATE() - INTERVAL 19 DAY),'08:38:51',TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '08:00:00')),
(193,102,8,(CURDATE() - INTERVAL 18 DAY),'06:19:35',TIMESTAMP((CURDATE() - INTERVAL 18 DAY), '06:00:00')),
(194,102,8,(CURDATE() - INTERVAL 17 DAY),'07:05:14',TIMESTAMP((CURDATE() - INTERVAL 17 DAY), '07:00:00')),
(195,102,8,(CURDATE() - INTERVAL 13 DAY),'06:31:59',TIMESTAMP((CURDATE() - INTERVAL 13 DAY), '06:00:00')),
(196,102,8,(CURDATE() - INTERVAL 10 DAY),'07:30:15',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '07:00:00')),
(197,102,8,(CURDATE() - INTERVAL 8 DAY),'06:58:38',TIMESTAMP((CURDATE() - INTERVAL 8 DAY), '06:00:00')),
(198,102,8,(CURDATE() - INTERVAL 4 DAY),'07:21:59',TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '07:00:00')),
(199,102,8,(CURDATE() - INTERVAL 2 DAY),'05:18:46',TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '05:00:00')),
(200,102,8,(CURDATE() - INTERVAL 1 DAY),'07:37:42',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '07:00:00')),
(201,102,8,CURDATE(),'07:28:00',TIMESTAMP(CURDATE(), '07:00:00')),
(202,103,8,(CURDATE() - INTERVAL 90 DAY),'07:24:29',TIMESTAMP((CURDATE() - INTERVAL 90 DAY), '07:00:00')),
(203,103,8,(CURDATE() - INTERVAL 86 DAY),'07:14:54',TIMESTAMP((CURDATE() - INTERVAL 86 DAY), '07:00:00')),
(204,103,8,(CURDATE() - INTERVAL 84 DAY),'08:30:45',TIMESTAMP((CURDATE() - INTERVAL 84 DAY), '08:00:00')),
(205,103,8,(CURDATE() - INTERVAL 82 DAY),'08:50:52',TIMESTAMP((CURDATE() - INTERVAL 82 DAY), '08:00:00')),
(206,103,8,(CURDATE() - INTERVAL 81 DAY),'06:31:02',TIMESTAMP((CURDATE() - INTERVAL 81 DAY), '06:00:00')),
(207,103,8,(CURDATE() - INTERVAL 80 DAY),'07:21:55',TIMESTAMP((CURDATE() - INTERVAL 80 DAY), '07:00:00')),
(208,103,8,(CURDATE() - INTERVAL 79 DAY),'07:06:33',TIMESTAMP((CURDATE() - INTERVAL 79 DAY), '07:00:00')),
(209,103,8,(CURDATE() - INTERVAL 77 DAY),'06:26:55',TIMESTAMP((CURDATE() - INTERVAL 77 DAY), '06:00:00')),
(210,103,8,(CURDATE() - INTERVAL 76 DAY),'06:04:30',TIMESTAMP((CURDATE() - INTERVAL 76 DAY), '06:00:00')),
(211,103,8,(CURDATE() - INTERVAL 74 DAY),'07:44:25',TIMESTAMP((CURDATE() - INTERVAL 74 DAY), '07:00:00')),
(212,103,8,(CURDATE() - INTERVAL 73 DAY),'06:54:43',TIMESTAMP((CURDATE() - INTERVAL 73 DAY), '06:00:00')),
(213,103,8,(CURDATE() - INTERVAL 71 DAY),'06:40:45',TIMESTAMP((CURDATE() - INTERVAL 71 DAY), '06:00:00')),
(214,103,8,(CURDATE() - INTERVAL 69 DAY),'07:02:39',TIMESTAMP((CURDATE() - INTERVAL 69 DAY), '07:00:00')),
(215,103,8,(CURDATE() - INTERVAL 68 DAY),'08:43:58',TIMESTAMP((CURDATE() - INTERVAL 68 DAY), '08:00:00')),
(216,103,8,(CURDATE() - INTERVAL 67 DAY),'06:47:05',TIMESTAMP((CURDATE() - INTERVAL 67 DAY), '06:00:00')),
(217,103,8,(CURDATE() - INTERVAL 66 DAY),'05:48:40',TIMESTAMP((CURDATE() - INTERVAL 66 DAY), '05:00:00')),
(218,103,8,(CURDATE() - INTERVAL 65 DAY),'05:28:10',TIMESTAMP((CURDATE() - INTERVAL 65 DAY), '05:00:00')),
(219,103,8,(CURDATE() - INTERVAL 64 DAY),'05:02:20',TIMESTAMP((CURDATE() - INTERVAL 64 DAY), '05:00:00')),
(220,103,8,(CURDATE() - INTERVAL 62 DAY),'06:27:09',TIMESTAMP((CURDATE() - INTERVAL 62 DAY), '06:00:00')),
(221,103,8,(CURDATE() - INTERVAL 61 DAY),'07:36:43',TIMESTAMP((CURDATE() - INTERVAL 61 DAY), '07:00:00')),
(222,103,8,(CURDATE() - INTERVAL 59 DAY),'05:39:55',TIMESTAMP((CURDATE() - INTERVAL 59 DAY), '05:00:00')),
(223,103,8,(CURDATE() - INTERVAL 58 DAY),'08:15:31',TIMESTAMP((CURDATE() - INTERVAL 58 DAY), '08:00:00')),
(224,103,8,(CURDATE() - INTERVAL 56 DAY),'07:40:16',TIMESTAMP((CURDATE() - INTERVAL 56 DAY), '07:00:00')),
(225,103,8,(CURDATE() - INTERVAL 55 DAY),'08:00:57',TIMESTAMP((CURDATE() - INTERVAL 55 DAY), '08:00:00')),
(226,103,8,(CURDATE() - INTERVAL 52 DAY),'06:04:28',TIMESTAMP((CURDATE() - INTERVAL 52 DAY), '06:00:00')),
(227,103,8,(CURDATE() - INTERVAL 49 DAY),'07:44:16',TIMESTAMP((CURDATE() - INTERVAL 49 DAY), '07:00:00')),
(228,103,8,(CURDATE() - INTERVAL 48 DAY),'06:12:24',TIMESTAMP((CURDATE() - INTERVAL 48 DAY), '06:00:00')),
(229,103,8,(CURDATE() - INTERVAL 46 DAY),'07:36:22',TIMESTAMP((CURDATE() - INTERVAL 46 DAY), '07:00:00')),
(230,103,8,(CURDATE() - INTERVAL 45 DAY),'08:18:01',TIMESTAMP((CURDATE() - INTERVAL 45 DAY), '08:00:00')),
(231,103,8,(CURDATE() - INTERVAL 43 DAY),'06:00:36',TIMESTAMP((CURDATE() - INTERVAL 43 DAY), '06:00:00')),
(232,103,8,(CURDATE() - INTERVAL 38 DAY),'06:49:51',TIMESTAMP((CURDATE() - INTERVAL 38 DAY), '06:00:00')),
(233,103,8,(CURDATE() - INTERVAL 37 DAY),'06:14:40',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '06:00:00')),
(234,103,8,(CURDATE() - INTERVAL 36 DAY),'06:43:48',TIMESTAMP((CURDATE() - INTERVAL 36 DAY), '06:00:00')),
(235,103,8,(CURDATE() - INTERVAL 35 DAY),'08:43:53',TIMESTAMP((CURDATE() - INTERVAL 35 DAY), '08:00:00')),
(236,103,8,(CURDATE() - INTERVAL 34 DAY),'05:57:40',TIMESTAMP((CURDATE() - INTERVAL 34 DAY), '05:00:00')),
(237,103,8,(CURDATE() - INTERVAL 33 DAY),'06:50:28',TIMESTAMP((CURDATE() - INTERVAL 33 DAY), '06:00:00')),
(238,103,8,(CURDATE() - INTERVAL 32 DAY),'06:46:08',TIMESTAMP((CURDATE() - INTERVAL 32 DAY), '06:00:00')),
(239,103,8,(CURDATE() - INTERVAL 31 DAY),'06:20:47',TIMESTAMP((CURDATE() - INTERVAL 31 DAY), '06:00:00')),
(240,103,8,(CURDATE() - INTERVAL 30 DAY),'06:08:50',TIMESTAMP((CURDATE() - INTERVAL 30 DAY), '06:00:00')),
(241,103,8,(CURDATE() - INTERVAL 29 DAY),'06:33:32',TIMESTAMP((CURDATE() - INTERVAL 29 DAY), '06:00:00')),
(242,103,8,(CURDATE() - INTERVAL 26 DAY),'07:51:18',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '07:00:00')),
(243,103,8,(CURDATE() - INTERVAL 25 DAY),'06:51:07',TIMESTAMP((CURDATE() - INTERVAL 25 DAY), '06:00:00')),
(244,103,8,(CURDATE() - INTERVAL 24 DAY),'05:09:48',TIMESTAMP((CURDATE() - INTERVAL 24 DAY), '05:00:00')),
(245,103,8,(CURDATE() - INTERVAL 21 DAY),'07:54:51',TIMESTAMP((CURDATE() - INTERVAL 21 DAY), '07:00:00')),
(246,103,8,(CURDATE() - INTERVAL 20 DAY),'05:50:25',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '05:00:00')),
(247,103,8,(CURDATE() - INTERVAL 19 DAY),'07:07:29',TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '07:00:00')),
(248,103,8,(CURDATE() - INTERVAL 18 DAY),'08:43:16',TIMESTAMP((CURDATE() - INTERVAL 18 DAY), '08:00:00')),
(249,103,8,(CURDATE() - INTERVAL 17 DAY),'08:23:06',TIMESTAMP((CURDATE() - INTERVAL 17 DAY), '08:00:00')),
(250,103,8,(CURDATE() - INTERVAL 16 DAY),'07:01:39',TIMESTAMP((CURDATE() - INTERVAL 16 DAY), '07:00:00')),
(251,103,8,(CURDATE() - INTERVAL 14 DAY),'07:14:41',TIMESTAMP((CURDATE() - INTERVAL 14 DAY), '07:00:00')),
(252,103,8,(CURDATE() - INTERVAL 13 DAY),'07:58:44',TIMESTAMP((CURDATE() - INTERVAL 13 DAY), '07:00:00')),
(253,103,8,(CURDATE() - INTERVAL 12 DAY),'07:07:08',TIMESTAMP((CURDATE() - INTERVAL 12 DAY), '07:00:00')),
(254,103,8,(CURDATE() - INTERVAL 11 DAY),'05:19:31',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '05:00:00')),
(255,103,8,(CURDATE() - INTERVAL 10 DAY),'06:56:34',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '06:00:00')),
(256,103,8,(CURDATE() - INTERVAL 9 DAY),'07:23:42',TIMESTAMP((CURDATE() - INTERVAL 9 DAY), '07:00:00')),
(257,103,8,(CURDATE() - INTERVAL 7 DAY),'07:26:37',TIMESTAMP((CURDATE() - INTERVAL 7 DAY), '07:00:00')),
(258,103,8,(CURDATE() - INTERVAL 6 DAY),'06:56:26',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '06:00:00')),
(259,103,8,(CURDATE() - INTERVAL 5 DAY),'07:39:26',TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '07:00:00')),
(260,103,8,(CURDATE() - INTERVAL 3 DAY),'08:23:13',TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '08:00:00')),
(261,103,8,(CURDATE() - INTERVAL 2 DAY),'06:54:23',TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '06:00:00')),
(262,103,8,(CURDATE() - INTERVAL 1 DAY),'08:23:34',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '08:00:00')),
(263,104,8,(CURDATE() - INTERVAL 27 DAY),'05:54:52',TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '05:00:00')),
(264,104,8,(CURDATE() - INTERVAL 26 DAY),'08:13:41',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '08:00:00')),
(265,104,8,(CURDATE() - INTERVAL 23 DAY),'06:15:08',TIMESTAMP((CURDATE() - INTERVAL 23 DAY), '06:00:00')),
(266,104,8,(CURDATE() - INTERVAL 21 DAY),'07:13:37',TIMESTAMP((CURDATE() - INTERVAL 21 DAY), '07:00:00')),
(267,104,8,(CURDATE() - INTERVAL 20 DAY),'06:21:49',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '06:00:00')),
(268,104,8,(CURDATE() - INTERVAL 19 DAY),'07:00:17',TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '07:00:00')),
(269,104,8,(CURDATE() - INTERVAL 17 DAY),'06:34:16',TIMESTAMP((CURDATE() - INTERVAL 17 DAY), '06:00:00')),
(270,104,8,(CURDATE() - INTERVAL 15 DAY),'05:08:00',TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '05:00:00')),
(271,104,8,(CURDATE() - INTERVAL 14 DAY),'06:37:20',TIMESTAMP((CURDATE() - INTERVAL 14 DAY), '06:00:00')),
(272,104,8,(CURDATE() - INTERVAL 13 DAY),'06:03:08',TIMESTAMP((CURDATE() - INTERVAL 13 DAY), '06:00:00')),
(273,104,8,(CURDATE() - INTERVAL 11 DAY),'08:04:30',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '08:00:00')),
(274,104,8,(CURDATE() - INTERVAL 10 DAY),'06:32:37',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '06:00:00')),
(275,104,8,(CURDATE() - INTERVAL 9 DAY),'07:14:39',TIMESTAMP((CURDATE() - INTERVAL 9 DAY), '07:00:00')),
(276,104,8,(CURDATE() - INTERVAL 8 DAY),'08:33:19',TIMESTAMP((CURDATE() - INTERVAL 8 DAY), '08:00:00')),
(277,104,8,(CURDATE() - INTERVAL 7 DAY),'05:03:30',TIMESTAMP((CURDATE() - INTERVAL 7 DAY), '05:00:00')),
(278,104,8,(CURDATE() - INTERVAL 5 DAY),'05:31:45',TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '05:00:00')),
(279,104,8,(CURDATE() - INTERVAL 3 DAY),'05:20:38',TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '05:00:00')),
(280,104,8,(CURDATE() - INTERVAL 2 DAY),'06:17:39',TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '06:00:00')),
(281,104,8,CURDATE(),'08:24:00',TIMESTAMP(CURDATE(), '08:00:00')),
(282,105,8,(CURDATE() - INTERVAL 27 DAY),'08:07:54',TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '08:00:00')),
(283,105,8,(CURDATE() - INTERVAL 24 DAY),'06:27:28',TIMESTAMP((CURDATE() - INTERVAL 24 DAY), '06:00:00')),
(284,105,8,(CURDATE() - INTERVAL 22 DAY),'07:25:26',TIMESTAMP((CURDATE() - INTERVAL 22 DAY), '07:00:00')),
(285,105,8,(CURDATE() - INTERVAL 20 DAY),'06:42:16',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '06:00:00')),
(286,105,8,(CURDATE() - INTERVAL 19 DAY),'06:43:59',TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '06:00:00')),
(287,105,8,(CURDATE() - INTERVAL 18 DAY),'05:53:05',TIMESTAMP((CURDATE() - INTERVAL 18 DAY), '05:00:00')),
(288,105,8,(CURDATE() - INTERVAL 17 DAY),'05:47:47',TIMESTAMP((CURDATE() - INTERVAL 17 DAY), '05:00:00')),
(289,105,8,(CURDATE() - INTERVAL 16 DAY),'06:35:03',TIMESTAMP((CURDATE() - INTERVAL 16 DAY), '06:00:00')),
(290,105,8,(CURDATE() - INTERVAL 15 DAY),'07:35:21',TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '07:00:00')),
(291,105,8,(CURDATE() - INTERVAL 13 DAY),'08:48:27',TIMESTAMP((CURDATE() - INTERVAL 13 DAY), '08:00:00')),
(292,105,8,(CURDATE() - INTERVAL 8 DAY),'07:32:13',TIMESTAMP((CURDATE() - INTERVAL 8 DAY), '07:00:00')),
(293,105,8,(CURDATE() - INTERVAL 7 DAY),'07:14:54',TIMESTAMP((CURDATE() - INTERVAL 7 DAY), '07:00:00')),
(294,105,8,(CURDATE() - INTERVAL 6 DAY),'07:23:07',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '07:00:00')),
(295,105,8,(CURDATE() - INTERVAL 4 DAY),'07:54:35',TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '07:00:00')),
(296,106,8,(CURDATE() - INTERVAL 83 DAY),'18:44:48',TIMESTAMP((CURDATE() - INTERVAL 83 DAY), '18:00:00')),
(297,106,8,(CURDATE() - INTERVAL 82 DAY),'18:22:00',TIMESTAMP((CURDATE() - INTERVAL 82 DAY), '18:00:00')),
(298,106,8,(CURDATE() - INTERVAL 81 DAY),'17:36:42',TIMESTAMP((CURDATE() - INTERVAL 81 DAY), '17:00:00')),
(299,106,8,(CURDATE() - INTERVAL 79 DAY),'20:01:05',TIMESTAMP((CURDATE() - INTERVAL 79 DAY), '20:00:00')),
(300,106,8,(CURDATE() - INTERVAL 77 DAY),'18:29:21',TIMESTAMP((CURDATE() - INTERVAL 77 DAY), '18:00:00'));
INSERT INTO attendance (attendance_id,member_id,gym_id,check_in_date,check_in_time,created_at) VALUES
(301,106,8,(CURDATE() - INTERVAL 76 DAY),'18:46:20',TIMESTAMP((CURDATE() - INTERVAL 76 DAY), '18:00:00')),
(302,106,8,(CURDATE() - INTERVAL 73 DAY),'16:09:10',TIMESTAMP((CURDATE() - INTERVAL 73 DAY), '16:00:00')),
(303,106,8,(CURDATE() - INTERVAL 71 DAY),'16:17:28',TIMESTAMP((CURDATE() - INTERVAL 71 DAY), '16:00:00')),
(304,106,8,(CURDATE() - INTERVAL 67 DAY),'19:07:22',TIMESTAMP((CURDATE() - INTERVAL 67 DAY), '19:00:00')),
(305,106,8,(CURDATE() - INTERVAL 65 DAY),'20:37:31',TIMESTAMP((CURDATE() - INTERVAL 65 DAY), '20:00:00')),
(306,106,8,(CURDATE() - INTERVAL 63 DAY),'17:25:38',TIMESTAMP((CURDATE() - INTERVAL 63 DAY), '17:00:00')),
(307,106,8,(CURDATE() - INTERVAL 62 DAY),'17:19:13',TIMESTAMP((CURDATE() - INTERVAL 62 DAY), '17:00:00')),
(308,106,8,(CURDATE() - INTERVAL 59 DAY),'16:00:31',TIMESTAMP((CURDATE() - INTERVAL 59 DAY), '16:00:00')),
(309,106,8,(CURDATE() - INTERVAL 57 DAY),'18:34:45',TIMESTAMP((CURDATE() - INTERVAL 57 DAY), '18:00:00')),
(310,106,8,(CURDATE() - INTERVAL 56 DAY),'19:53:42',TIMESTAMP((CURDATE() - INTERVAL 56 DAY), '19:00:00')),
(311,106,8,(CURDATE() - INTERVAL 54 DAY),'20:02:27',TIMESTAMP((CURDATE() - INTERVAL 54 DAY), '20:00:00')),
(312,106,8,(CURDATE() - INTERVAL 53 DAY),'16:55:20',TIMESTAMP((CURDATE() - INTERVAL 53 DAY), '16:00:00')),
(313,106,8,(CURDATE() - INTERVAL 48 DAY),'16:20:10',TIMESTAMP((CURDATE() - INTERVAL 48 DAY), '16:00:00')),
(314,106,8,(CURDATE() - INTERVAL 43 DAY),'16:15:27',TIMESTAMP((CURDATE() - INTERVAL 43 DAY), '16:00:00')),
(315,106,8,(CURDATE() - INTERVAL 39 DAY),'18:14:21',TIMESTAMP((CURDATE() - INTERVAL 39 DAY), '18:00:00')),
(316,106,8,(CURDATE() - INTERVAL 37 DAY),'20:07:33',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '20:00:00')),
(317,106,8,(CURDATE() - INTERVAL 34 DAY),'20:52:41',TIMESTAMP((CURDATE() - INTERVAL 34 DAY), '20:00:00')),
(318,106,8,(CURDATE() - INTERVAL 32 DAY),'17:16:12',TIMESTAMP((CURDATE() - INTERVAL 32 DAY), '17:00:00')),
(319,106,8,(CURDATE() - INTERVAL 31 DAY),'17:48:48',TIMESTAMP((CURDATE() - INTERVAL 31 DAY), '17:00:00')),
(320,106,8,(CURDATE() - INTERVAL 29 DAY),'20:31:29',TIMESTAMP((CURDATE() - INTERVAL 29 DAY), '20:00:00')),
(321,106,8,(CURDATE() - INTERVAL 19 DAY),'16:30:28',TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '16:00:00')),
(322,106,8,(CURDATE() - INTERVAL 14 DAY),'18:28:02',TIMESTAMP((CURDATE() - INTERVAL 14 DAY), '18:00:00')),
(323,106,8,(CURDATE() - INTERVAL 13 DAY),'18:04:41',TIMESTAMP((CURDATE() - INTERVAL 13 DAY), '18:00:00')),
(324,106,8,(CURDATE() - INTERVAL 1 DAY),'18:32:09',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '18:00:00')),
(325,107,8,(CURDATE() - INTERVAL 59 DAY),'08:05:32',TIMESTAMP((CURDATE() - INTERVAL 59 DAY), '08:00:00')),
(326,107,8,(CURDATE() - INTERVAL 58 DAY),'05:15:45',TIMESTAMP((CURDATE() - INTERVAL 58 DAY), '05:00:00')),
(327,107,8,(CURDATE() - INTERVAL 57 DAY),'07:33:33',TIMESTAMP((CURDATE() - INTERVAL 57 DAY), '07:00:00')),
(328,107,8,(CURDATE() - INTERVAL 56 DAY),'06:23:58',TIMESTAMP((CURDATE() - INTERVAL 56 DAY), '06:00:00')),
(329,107,8,(CURDATE() - INTERVAL 55 DAY),'07:49:21',TIMESTAMP((CURDATE() - INTERVAL 55 DAY), '07:00:00')),
(330,107,8,(CURDATE() - INTERVAL 54 DAY),'05:50:40',TIMESTAMP((CURDATE() - INTERVAL 54 DAY), '05:00:00')),
(331,107,8,(CURDATE() - INTERVAL 53 DAY),'05:21:06',TIMESTAMP((CURDATE() - INTERVAL 53 DAY), '05:00:00')),
(332,107,8,(CURDATE() - INTERVAL 52 DAY),'07:18:16',TIMESTAMP((CURDATE() - INTERVAL 52 DAY), '07:00:00')),
(333,107,8,(CURDATE() - INTERVAL 51 DAY),'08:58:38',TIMESTAMP((CURDATE() - INTERVAL 51 DAY), '08:00:00')),
(334,107,8,(CURDATE() - INTERVAL 49 DAY),'07:42:09',TIMESTAMP((CURDATE() - INTERVAL 49 DAY), '07:00:00')),
(335,107,8,(CURDATE() - INTERVAL 47 DAY),'08:44:42',TIMESTAMP((CURDATE() - INTERVAL 47 DAY), '08:00:00')),
(336,107,8,(CURDATE() - INTERVAL 46 DAY),'07:45:05',TIMESTAMP((CURDATE() - INTERVAL 46 DAY), '07:00:00')),
(337,107,8,(CURDATE() - INTERVAL 45 DAY),'07:41:50',TIMESTAMP((CURDATE() - INTERVAL 45 DAY), '07:00:00')),
(338,107,8,(CURDATE() - INTERVAL 44 DAY),'06:42:44',TIMESTAMP((CURDATE() - INTERVAL 44 DAY), '06:00:00')),
(339,107,8,(CURDATE() - INTERVAL 42 DAY),'08:58:33',TIMESTAMP((CURDATE() - INTERVAL 42 DAY), '08:00:00')),
(340,107,8,(CURDATE() - INTERVAL 41 DAY),'08:27:32',TIMESTAMP((CURDATE() - INTERVAL 41 DAY), '08:00:00')),
(341,107,8,(CURDATE() - INTERVAL 40 DAY),'06:19:11',TIMESTAMP((CURDATE() - INTERVAL 40 DAY), '06:00:00')),
(342,107,8,(CURDATE() - INTERVAL 38 DAY),'07:12:14',TIMESTAMP((CURDATE() - INTERVAL 38 DAY), '07:00:00')),
(343,107,8,(CURDATE() - INTERVAL 36 DAY),'06:54:50',TIMESTAMP((CURDATE() - INTERVAL 36 DAY), '06:00:00')),
(344,107,8,(CURDATE() - INTERVAL 35 DAY),'07:53:47',TIMESTAMP((CURDATE() - INTERVAL 35 DAY), '07:00:00')),
(345,107,8,(CURDATE() - INTERVAL 33 DAY),'06:56:49',TIMESTAMP((CURDATE() - INTERVAL 33 DAY), '06:00:00')),
(346,107,8,(CURDATE() - INTERVAL 32 DAY),'07:24:09',TIMESTAMP((CURDATE() - INTERVAL 32 DAY), '07:00:00')),
(347,107,8,(CURDATE() - INTERVAL 31 DAY),'08:49:39',TIMESTAMP((CURDATE() - INTERVAL 31 DAY), '08:00:00')),
(348,107,8,(CURDATE() - INTERVAL 29 DAY),'07:02:26',TIMESTAMP((CURDATE() - INTERVAL 29 DAY), '07:00:00')),
(349,107,8,(CURDATE() - INTERVAL 28 DAY),'08:15:28',TIMESTAMP((CURDATE() - INTERVAL 28 DAY), '08:00:00')),
(350,107,8,(CURDATE() - INTERVAL 27 DAY),'08:50:28',TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '08:00:00')),
(351,107,8,(CURDATE() - INTERVAL 26 DAY),'06:19:51',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '06:00:00')),
(352,107,8,(CURDATE() - INTERVAL 23 DAY),'08:36:28',TIMESTAMP((CURDATE() - INTERVAL 23 DAY), '08:00:00')),
(353,107,8,(CURDATE() - INTERVAL 22 DAY),'06:49:24',TIMESTAMP((CURDATE() - INTERVAL 22 DAY), '06:00:00')),
(354,107,8,(CURDATE() - INTERVAL 21 DAY),'07:10:52',TIMESTAMP((CURDATE() - INTERVAL 21 DAY), '07:00:00')),
(355,107,8,(CURDATE() - INTERVAL 20 DAY),'07:08:55',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '07:00:00')),
(356,107,8,(CURDATE() - INTERVAL 19 DAY),'08:30:55',TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '08:00:00')),
(357,107,8,(CURDATE() - INTERVAL 18 DAY),'05:45:54',TIMESTAMP((CURDATE() - INTERVAL 18 DAY), '05:00:00')),
(358,107,8,(CURDATE() - INTERVAL 17 DAY),'05:18:05',TIMESTAMP((CURDATE() - INTERVAL 17 DAY), '05:00:00')),
(359,107,8,(CURDATE() - INTERVAL 15 DAY),'07:09:53',TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '07:00:00')),
(360,107,8,(CURDATE() - INTERVAL 14 DAY),'06:52:28',TIMESTAMP((CURDATE() - INTERVAL 14 DAY), '06:00:00')),
(361,107,8,(CURDATE() - INTERVAL 11 DAY),'07:32:23',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '07:00:00')),
(362,107,8,(CURDATE() - INTERVAL 10 DAY),'05:23:14',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '05:00:00')),
(363,107,8,(CURDATE() - INTERVAL 9 DAY),'05:53:45',TIMESTAMP((CURDATE() - INTERVAL 9 DAY), '05:00:00')),
(364,107,8,(CURDATE() - INTERVAL 8 DAY),'06:08:02',TIMESTAMP((CURDATE() - INTERVAL 8 DAY), '06:00:00')),
(365,107,8,(CURDATE() - INTERVAL 7 DAY),'07:44:53',TIMESTAMP((CURDATE() - INTERVAL 7 DAY), '07:00:00')),
(366,107,8,(CURDATE() - INTERVAL 6 DAY),'08:30:28',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '08:00:00')),
(367,107,8,(CURDATE() - INTERVAL 5 DAY),'05:01:16',TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '05:00:00')),
(368,107,8,(CURDATE() - INTERVAL 4 DAY),'06:35:46',TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '06:00:00')),
(369,107,8,(CURDATE() - INTERVAL 3 DAY),'07:07:49',TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '07:00:00')),
(370,107,8,(CURDATE() - INTERVAL 2 DAY),'06:07:03',TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '06:00:00')),
(371,107,8,(CURDATE() - INTERVAL 1 DAY),'08:50:39',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '08:00:00')),
(372,107,8,CURDATE(),'06:53:00',TIMESTAMP(CURDATE(), '06:00:00')),
(373,108,8,(CURDATE() - INTERVAL 40 DAY),'19:36:15',TIMESTAMP((CURDATE() - INTERVAL 40 DAY), '19:00:00')),
(374,108,8,(CURDATE() - INTERVAL 39 DAY),'18:27:00',TIMESTAMP((CURDATE() - INTERVAL 39 DAY), '18:00:00')),
(375,108,8,(CURDATE() - INTERVAL 38 DAY),'17:36:26',TIMESTAMP((CURDATE() - INTERVAL 38 DAY), '17:00:00')),
(376,108,8,(CURDATE() - INTERVAL 37 DAY),'20:05:33',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '20:00:00')),
(377,108,8,(CURDATE() - INTERVAL 35 DAY),'19:34:32',TIMESTAMP((CURDATE() - INTERVAL 35 DAY), '19:00:00')),
(378,108,8,(CURDATE() - INTERVAL 33 DAY),'16:24:55',TIMESTAMP((CURDATE() - INTERVAL 33 DAY), '16:00:00')),
(379,108,8,(CURDATE() - INTERVAL 32 DAY),'20:24:23',TIMESTAMP((CURDATE() - INTERVAL 32 DAY), '20:00:00')),
(380,108,8,(CURDATE() - INTERVAL 31 DAY),'16:22:50',TIMESTAMP((CURDATE() - INTERVAL 31 DAY), '16:00:00')),
(381,108,8,(CURDATE() - INTERVAL 30 DAY),'17:46:42',TIMESTAMP((CURDATE() - INTERVAL 30 DAY), '17:00:00')),
(382,108,8,(CURDATE() - INTERVAL 29 DAY),'19:47:48',TIMESTAMP((CURDATE() - INTERVAL 29 DAY), '19:00:00')),
(383,108,8,(CURDATE() - INTERVAL 28 DAY),'16:22:34',TIMESTAMP((CURDATE() - INTERVAL 28 DAY), '16:00:00')),
(384,108,8,(CURDATE() - INTERVAL 27 DAY),'20:11:53',TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '20:00:00')),
(385,108,8,(CURDATE() - INTERVAL 25 DAY),'20:30:40',TIMESTAMP((CURDATE() - INTERVAL 25 DAY), '20:00:00')),
(386,108,8,(CURDATE() - INTERVAL 24 DAY),'17:04:45',TIMESTAMP((CURDATE() - INTERVAL 24 DAY), '17:00:00')),
(387,108,8,(CURDATE() - INTERVAL 22 DAY),'18:12:02',TIMESTAMP((CURDATE() - INTERVAL 22 DAY), '18:00:00')),
(388,108,8,(CURDATE() - INTERVAL 19 DAY),'18:32:25',TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '18:00:00')),
(389,108,8,(CURDATE() - INTERVAL 17 DAY),'18:02:48',TIMESTAMP((CURDATE() - INTERVAL 17 DAY), '18:00:00')),
(390,108,8,(CURDATE() - INTERVAL 16 DAY),'18:22:55',TIMESTAMP((CURDATE() - INTERVAL 16 DAY), '18:00:00')),
(391,108,8,(CURDATE() - INTERVAL 13 DAY),'16:51:23',TIMESTAMP((CURDATE() - INTERVAL 13 DAY), '16:00:00')),
(392,108,8,(CURDATE() - INTERVAL 12 DAY),'18:47:28',TIMESTAMP((CURDATE() - INTERVAL 12 DAY), '18:00:00')),
(393,108,8,(CURDATE() - INTERVAL 10 DAY),'17:31:44',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '17:00:00')),
(394,109,8,(CURDATE() - INTERVAL 89 DAY),'05:46:27',TIMESTAMP((CURDATE() - INTERVAL 89 DAY), '05:00:00')),
(395,109,8,(CURDATE() - INTERVAL 88 DAY),'07:52:11',TIMESTAMP((CURDATE() - INTERVAL 88 DAY), '07:00:00')),
(396,109,8,(CURDATE() - INTERVAL 87 DAY),'06:06:05',TIMESTAMP((CURDATE() - INTERVAL 87 DAY), '06:00:00')),
(397,109,8,(CURDATE() - INTERVAL 86 DAY),'06:19:28',TIMESTAMP((CURDATE() - INTERVAL 86 DAY), '06:00:00')),
(398,109,8,(CURDATE() - INTERVAL 85 DAY),'07:10:44',TIMESTAMP((CURDATE() - INTERVAL 85 DAY), '07:00:00')),
(399,109,8,(CURDATE() - INTERVAL 84 DAY),'07:02:46',TIMESTAMP((CURDATE() - INTERVAL 84 DAY), '07:00:00')),
(400,109,8,(CURDATE() - INTERVAL 82 DAY),'07:17:40',TIMESTAMP((CURDATE() - INTERVAL 82 DAY), '07:00:00')),
(401,109,8,(CURDATE() - INTERVAL 79 DAY),'08:25:23',TIMESTAMP((CURDATE() - INTERVAL 79 DAY), '08:00:00')),
(402,109,8,(CURDATE() - INTERVAL 78 DAY),'08:43:10',TIMESTAMP((CURDATE() - INTERVAL 78 DAY), '08:00:00')),
(403,109,8,(CURDATE() - INTERVAL 76 DAY),'07:43:50',TIMESTAMP((CURDATE() - INTERVAL 76 DAY), '07:00:00')),
(404,109,8,(CURDATE() - INTERVAL 75 DAY),'06:04:15',TIMESTAMP((CURDATE() - INTERVAL 75 DAY), '06:00:00')),
(405,109,8,(CURDATE() - INTERVAL 73 DAY),'07:36:02',TIMESTAMP((CURDATE() - INTERVAL 73 DAY), '07:00:00')),
(406,109,8,(CURDATE() - INTERVAL 72 DAY),'08:28:23',TIMESTAMP((CURDATE() - INTERVAL 72 DAY), '08:00:00')),
(407,109,8,(CURDATE() - INTERVAL 71 DAY),'05:36:08',TIMESTAMP((CURDATE() - INTERVAL 71 DAY), '05:00:00')),
(408,109,8,(CURDATE() - INTERVAL 70 DAY),'07:20:41',TIMESTAMP((CURDATE() - INTERVAL 70 DAY), '07:00:00')),
(409,109,8,(CURDATE() - INTERVAL 69 DAY),'05:01:47',TIMESTAMP((CURDATE() - INTERVAL 69 DAY), '05:00:00')),
(410,109,8,(CURDATE() - INTERVAL 68 DAY),'07:24:58',TIMESTAMP((CURDATE() - INTERVAL 68 DAY), '07:00:00')),
(411,109,8,(CURDATE() - INTERVAL 67 DAY),'06:49:16',TIMESTAMP((CURDATE() - INTERVAL 67 DAY), '06:00:00')),
(412,109,8,(CURDATE() - INTERVAL 66 DAY),'06:39:18',TIMESTAMP((CURDATE() - INTERVAL 66 DAY), '06:00:00')),
(413,109,8,(CURDATE() - INTERVAL 65 DAY),'07:12:07',TIMESTAMP((CURDATE() - INTERVAL 65 DAY), '07:00:00')),
(414,109,8,(CURDATE() - INTERVAL 64 DAY),'05:28:11',TIMESTAMP((CURDATE() - INTERVAL 64 DAY), '05:00:00')),
(415,109,8,(CURDATE() - INTERVAL 62 DAY),'05:51:43',TIMESTAMP((CURDATE() - INTERVAL 62 DAY), '05:00:00')),
(416,109,8,(CURDATE() - INTERVAL 59 DAY),'08:04:35',TIMESTAMP((CURDATE() - INTERVAL 59 DAY), '08:00:00')),
(417,109,8,(CURDATE() - INTERVAL 58 DAY),'06:54:10',TIMESTAMP((CURDATE() - INTERVAL 58 DAY), '06:00:00')),
(418,109,8,(CURDATE() - INTERVAL 57 DAY),'08:40:11',TIMESTAMP((CURDATE() - INTERVAL 57 DAY), '08:00:00')),
(419,109,8,(CURDATE() - INTERVAL 55 DAY),'05:12:50',TIMESTAMP((CURDATE() - INTERVAL 55 DAY), '05:00:00')),
(420,109,8,(CURDATE() - INTERVAL 54 DAY),'07:01:23',TIMESTAMP((CURDATE() - INTERVAL 54 DAY), '07:00:00')),
(421,109,8,(CURDATE() - INTERVAL 53 DAY),'06:29:51',TIMESTAMP((CURDATE() - INTERVAL 53 DAY), '06:00:00')),
(422,109,8,(CURDATE() - INTERVAL 51 DAY),'05:04:19',TIMESTAMP((CURDATE() - INTERVAL 51 DAY), '05:00:00')),
(423,109,8,(CURDATE() - INTERVAL 50 DAY),'08:46:30',TIMESTAMP((CURDATE() - INTERVAL 50 DAY), '08:00:00')),
(424,109,8,(CURDATE() - INTERVAL 49 DAY),'07:52:36',TIMESTAMP((CURDATE() - INTERVAL 49 DAY), '07:00:00')),
(425,109,8,(CURDATE() - INTERVAL 48 DAY),'06:41:04',TIMESTAMP((CURDATE() - INTERVAL 48 DAY), '06:00:00')),
(426,109,8,(CURDATE() - INTERVAL 47 DAY),'08:33:22',TIMESTAMP((CURDATE() - INTERVAL 47 DAY), '08:00:00')),
(427,109,8,(CURDATE() - INTERVAL 46 DAY),'07:40:37',TIMESTAMP((CURDATE() - INTERVAL 46 DAY), '07:00:00')),
(428,109,8,(CURDATE() - INTERVAL 45 DAY),'06:27:32',TIMESTAMP((CURDATE() - INTERVAL 45 DAY), '06:00:00')),
(429,109,8,(CURDATE() - INTERVAL 43 DAY),'05:33:09',TIMESTAMP((CURDATE() - INTERVAL 43 DAY), '05:00:00')),
(430,109,8,(CURDATE() - INTERVAL 42 DAY),'06:20:59',TIMESTAMP((CURDATE() - INTERVAL 42 DAY), '06:00:00')),
(431,109,8,(CURDATE() - INTERVAL 41 DAY),'06:33:57',TIMESTAMP((CURDATE() - INTERVAL 41 DAY), '06:00:00')),
(432,109,8,(CURDATE() - INTERVAL 40 DAY),'05:16:12',TIMESTAMP((CURDATE() - INTERVAL 40 DAY), '05:00:00')),
(433,109,8,(CURDATE() - INTERVAL 39 DAY),'07:17:08',TIMESTAMP((CURDATE() - INTERVAL 39 DAY), '07:00:00')),
(434,109,8,(CURDATE() - INTERVAL 38 DAY),'07:34:05',TIMESTAMP((CURDATE() - INTERVAL 38 DAY), '07:00:00')),
(435,109,8,(CURDATE() - INTERVAL 37 DAY),'06:37:37',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '06:00:00')),
(436,109,8,(CURDATE() - INTERVAL 36 DAY),'08:39:46',TIMESTAMP((CURDATE() - INTERVAL 36 DAY), '08:00:00')),
(437,109,8,(CURDATE() - INTERVAL 34 DAY),'07:02:52',TIMESTAMP((CURDATE() - INTERVAL 34 DAY), '07:00:00')),
(438,109,8,(CURDATE() - INTERVAL 32 DAY),'08:49:36',TIMESTAMP((CURDATE() - INTERVAL 32 DAY), '08:00:00')),
(439,109,8,(CURDATE() - INTERVAL 31 DAY),'06:49:36',TIMESTAMP((CURDATE() - INTERVAL 31 DAY), '06:00:00')),
(440,109,8,(CURDATE() - INTERVAL 30 DAY),'08:01:31',TIMESTAMP((CURDATE() - INTERVAL 30 DAY), '08:00:00')),
(441,109,8,(CURDATE() - INTERVAL 28 DAY),'08:19:30',TIMESTAMP((CURDATE() - INTERVAL 28 DAY), '08:00:00')),
(442,109,8,(CURDATE() - INTERVAL 27 DAY),'08:25:19',TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '08:00:00')),
(443,109,8,(CURDATE() - INTERVAL 26 DAY),'08:03:10',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '08:00:00')),
(444,109,8,(CURDATE() - INTERVAL 25 DAY),'07:29:13',TIMESTAMP((CURDATE() - INTERVAL 25 DAY), '07:00:00')),
(445,109,8,(CURDATE() - INTERVAL 24 DAY),'06:20:55',TIMESTAMP((CURDATE() - INTERVAL 24 DAY), '06:00:00')),
(446,109,8,(CURDATE() - INTERVAL 23 DAY),'08:55:22',TIMESTAMP((CURDATE() - INTERVAL 23 DAY), '08:00:00')),
(447,109,8,(CURDATE() - INTERVAL 21 DAY),'06:32:35',TIMESTAMP((CURDATE() - INTERVAL 21 DAY), '06:00:00')),
(448,109,8,(CURDATE() - INTERVAL 20 DAY),'06:29:07',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '06:00:00')),
(449,109,8,(CURDATE() - INTERVAL 19 DAY),'06:09:06',TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '06:00:00')),
(450,109,8,(CURDATE() - INTERVAL 18 DAY),'07:55:39',TIMESTAMP((CURDATE() - INTERVAL 18 DAY), '07:00:00')),
(451,109,8,(CURDATE() - INTERVAL 17 DAY),'06:52:20',TIMESTAMP((CURDATE() - INTERVAL 17 DAY), '06:00:00')),
(452,109,8,(CURDATE() - INTERVAL 15 DAY),'06:48:10',TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '06:00:00')),
(453,109,8,(CURDATE() - INTERVAL 14 DAY),'07:29:31',TIMESTAMP((CURDATE() - INTERVAL 14 DAY), '07:00:00')),
(454,109,8,(CURDATE() - INTERVAL 12 DAY),'05:25:32',TIMESTAMP((CURDATE() - INTERVAL 12 DAY), '05:00:00')),
(455,109,8,(CURDATE() - INTERVAL 11 DAY),'06:13:37',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '06:00:00')),
(456,109,8,(CURDATE() - INTERVAL 10 DAY),'05:18:31',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '05:00:00')),
(457,109,8,(CURDATE() - INTERVAL 9 DAY),'08:43:30',TIMESTAMP((CURDATE() - INTERVAL 9 DAY), '08:00:00')),
(458,109,8,(CURDATE() - INTERVAL 8 DAY),'05:54:06',TIMESTAMP((CURDATE() - INTERVAL 8 DAY), '05:00:00')),
(459,109,8,(CURDATE() - INTERVAL 7 DAY),'06:46:23',TIMESTAMP((CURDATE() - INTERVAL 7 DAY), '06:00:00')),
(460,109,8,(CURDATE() - INTERVAL 5 DAY),'07:03:36',TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '07:00:00')),
(461,109,8,(CURDATE() - INTERVAL 4 DAY),'06:35:18',TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '06:00:00')),
(462,109,8,(CURDATE() - INTERVAL 3 DAY),'07:28:48',TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '07:00:00')),
(463,109,8,(CURDATE() - INTERVAL 2 DAY),'07:43:39',TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '07:00:00')),
(464,109,8,(CURDATE() - INTERVAL 1 DAY),'05:25:23',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '05:00:00')),
(465,110,8,(CURDATE() - INTERVAL 5 DAY),'17:12:38',TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '17:00:00')),
(466,110,8,(CURDATE() - INTERVAL 4 DAY),'19:02:02',TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '19:00:00')),
(467,110,8,(CURDATE() - INTERVAL 3 DAY),'20:21:51',TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '20:00:00')),
(468,110,8,(CURDATE() - INTERVAL 2 DAY),'18:09:38',TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '18:00:00')),
(469,110,8,CURDATE(),'18:20:00',TIMESTAMP(CURDATE(), '18:00:00')),
(470,111,8,(CURDATE() - INTERVAL 85 DAY),'07:19:30',TIMESTAMP((CURDATE() - INTERVAL 85 DAY), '07:00:00')),
(471,111,8,(CURDATE() - INTERVAL 83 DAY),'08:07:26',TIMESTAMP((CURDATE() - INTERVAL 83 DAY), '08:00:00')),
(472,111,8,(CURDATE() - INTERVAL 78 DAY),'07:16:41',TIMESTAMP((CURDATE() - INTERVAL 78 DAY), '07:00:00')),
(473,111,8,(CURDATE() - INTERVAL 72 DAY),'08:46:39',TIMESTAMP((CURDATE() - INTERVAL 72 DAY), '08:00:00')),
(474,111,8,(CURDATE() - INTERVAL 70 DAY),'08:15:02',TIMESTAMP((CURDATE() - INTERVAL 70 DAY), '08:00:00')),
(475,111,8,(CURDATE() - INTERVAL 67 DAY),'07:20:26',TIMESTAMP((CURDATE() - INTERVAL 67 DAY), '07:00:00')),
(476,111,8,(CURDATE() - INTERVAL 66 DAY),'08:13:26',TIMESTAMP((CURDATE() - INTERVAL 66 DAY), '08:00:00')),
(477,111,8,(CURDATE() - INTERVAL 63 DAY),'08:46:03',TIMESTAMP((CURDATE() - INTERVAL 63 DAY), '08:00:00')),
(478,111,8,(CURDATE() - INTERVAL 58 DAY),'07:20:11',TIMESTAMP((CURDATE() - INTERVAL 58 DAY), '07:00:00')),
(479,111,8,(CURDATE() - INTERVAL 57 DAY),'07:21:34',TIMESTAMP((CURDATE() - INTERVAL 57 DAY), '07:00:00')),
(480,111,8,(CURDATE() - INTERVAL 56 DAY),'08:43:41',TIMESTAMP((CURDATE() - INTERVAL 56 DAY), '08:00:00')),
(481,111,8,(CURDATE() - INTERVAL 54 DAY),'07:12:15',TIMESTAMP((CURDATE() - INTERVAL 54 DAY), '07:00:00')),
(482,111,8,(CURDATE() - INTERVAL 53 DAY),'06:14:19',TIMESTAMP((CURDATE() - INTERVAL 53 DAY), '06:00:00')),
(483,111,8,(CURDATE() - INTERVAL 49 DAY),'07:22:35',TIMESTAMP((CURDATE() - INTERVAL 49 DAY), '07:00:00')),
(484,111,8,(CURDATE() - INTERVAL 46 DAY),'05:36:43',TIMESTAMP((CURDATE() - INTERVAL 46 DAY), '05:00:00')),
(485,111,8,(CURDATE() - INTERVAL 43 DAY),'06:49:51',TIMESTAMP((CURDATE() - INTERVAL 43 DAY), '06:00:00')),
(486,111,8,(CURDATE() - INTERVAL 42 DAY),'05:18:45',TIMESTAMP((CURDATE() - INTERVAL 42 DAY), '05:00:00')),
(487,111,8,(CURDATE() - INTERVAL 41 DAY),'07:41:16',TIMESTAMP((CURDATE() - INTERVAL 41 DAY), '07:00:00')),
(488,111,8,(CURDATE() - INTERVAL 39 DAY),'07:17:59',TIMESTAMP((CURDATE() - INTERVAL 39 DAY), '07:00:00')),
(489,111,8,(CURDATE() - INTERVAL 37 DAY),'05:39:47',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '05:00:00')),
(490,111,8,(CURDATE() - INTERVAL 35 DAY),'08:57:33',TIMESTAMP((CURDATE() - INTERVAL 35 DAY), '08:00:00')),
(491,111,8,(CURDATE() - INTERVAL 34 DAY),'06:03:06',TIMESTAMP((CURDATE() - INTERVAL 34 DAY), '06:00:00')),
(492,111,8,(CURDATE() - INTERVAL 33 DAY),'08:30:06',TIMESTAMP((CURDATE() - INTERVAL 33 DAY), '08:00:00')),
(493,111,8,(CURDATE() - INTERVAL 31 DAY),'07:59:10',TIMESTAMP((CURDATE() - INTERVAL 31 DAY), '07:00:00')),
(494,111,8,(CURDATE() - INTERVAL 30 DAY),'07:30:41',TIMESTAMP((CURDATE() - INTERVAL 30 DAY), '07:00:00')),
(495,111,8,(CURDATE() - INTERVAL 29 DAY),'06:20:18',TIMESTAMP((CURDATE() - INTERVAL 29 DAY), '06:00:00')),
(496,111,8,(CURDATE() - INTERVAL 26 DAY),'07:14:34',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '07:00:00')),
(497,111,8,(CURDATE() - INTERVAL 23 DAY),'06:26:56',TIMESTAMP((CURDATE() - INTERVAL 23 DAY), '06:00:00')),
(498,111,8,(CURDATE() - INTERVAL 20 DAY),'07:50:31',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '07:00:00')),
(499,111,8,(CURDATE() - INTERVAL 19 DAY),'08:55:59',TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '08:00:00')),
(500,111,8,(CURDATE() - INTERVAL 18 DAY),'05:00:19',TIMESTAMP((CURDATE() - INTERVAL 18 DAY), '05:00:00'));
INSERT INTO attendance (attendance_id,member_id,gym_id,check_in_date,check_in_time,created_at) VALUES
(501,111,8,(CURDATE() - INTERVAL 16 DAY),'06:18:29',TIMESTAMP((CURDATE() - INTERVAL 16 DAY), '06:00:00')),
(502,111,8,(CURDATE() - INTERVAL 13 DAY),'06:54:32',TIMESTAMP((CURDATE() - INTERVAL 13 DAY), '06:00:00')),
(503,111,8,(CURDATE() - INTERVAL 12 DAY),'06:51:07',TIMESTAMP((CURDATE() - INTERVAL 12 DAY), '06:00:00')),
(504,111,8,(CURDATE() - INTERVAL 11 DAY),'08:29:41',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '08:00:00')),
(505,111,8,(CURDATE() - INTERVAL 10 DAY),'06:00:47',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '06:00:00')),
(506,111,8,(CURDATE() - INTERVAL 9 DAY),'06:36:43',TIMESTAMP((CURDATE() - INTERVAL 9 DAY), '06:00:00')),
(507,111,8,(CURDATE() - INTERVAL 7 DAY),'08:57:25',TIMESTAMP((CURDATE() - INTERVAL 7 DAY), '08:00:00')),
(508,111,8,(CURDATE() - INTERVAL 4 DAY),'08:06:11',TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '08:00:00')),
(509,111,8,(CURDATE() - INTERVAL 2 DAY),'06:00:16',TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '06:00:00')),
(510,111,8,(CURDATE() - INTERVAL 1 DAY),'07:48:17',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '07:00:00')),
(511,112,8,(CURDATE() - INTERVAL 10 DAY),'18:41:23',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '18:00:00')),
(512,112,8,(CURDATE() - INTERVAL 8 DAY),'16:29:19',TIMESTAMP((CURDATE() - INTERVAL 8 DAY), '16:00:00')),
(513,112,8,(CURDATE() - INTERVAL 7 DAY),'20:32:59',TIMESTAMP((CURDATE() - INTERVAL 7 DAY), '20:00:00')),
(514,112,8,(CURDATE() - INTERVAL 4 DAY),'16:40:58',TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '16:00:00')),
(515,112,8,(CURDATE() - INTERVAL 2 DAY),'17:14:08',TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '17:00:00')),
(516,112,8,(CURDATE() - INTERVAL 1 DAY),'18:47:38',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '18:00:00')),
(517,112,8,CURDATE(),'19:35:00',TIMESTAMP(CURDATE(), '19:00:00')),
(518,113,8,(CURDATE() - INTERVAL 30 DAY),'19:55:50',TIMESTAMP((CURDATE() - INTERVAL 30 DAY), '19:00:00')),
(519,113,8,(CURDATE() - INTERVAL 29 DAY),'18:33:45',TIMESTAMP((CURDATE() - INTERVAL 29 DAY), '18:00:00')),
(520,113,8,(CURDATE() - INTERVAL 28 DAY),'19:07:03',TIMESTAMP((CURDATE() - INTERVAL 28 DAY), '19:00:00')),
(521,113,8,(CURDATE() - INTERVAL 25 DAY),'19:09:10',TIMESTAMP((CURDATE() - INTERVAL 25 DAY), '19:00:00')),
(522,113,8,(CURDATE() - INTERVAL 24 DAY),'19:28:07',TIMESTAMP((CURDATE() - INTERVAL 24 DAY), '19:00:00')),
(523,113,8,(CURDATE() - INTERVAL 23 DAY),'20:37:31',TIMESTAMP((CURDATE() - INTERVAL 23 DAY), '20:00:00')),
(524,113,8,(CURDATE() - INTERVAL 22 DAY),'19:28:51',TIMESTAMP((CURDATE() - INTERVAL 22 DAY), '19:00:00')),
(525,113,8,(CURDATE() - INTERVAL 21 DAY),'17:32:26',TIMESTAMP((CURDATE() - INTERVAL 21 DAY), '17:00:00')),
(526,113,8,(CURDATE() - INTERVAL 20 DAY),'16:35:29',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '16:00:00')),
(527,113,8,(CURDATE() - INTERVAL 19 DAY),'18:46:01',TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '18:00:00')),
(528,113,8,(CURDATE() - INTERVAL 18 DAY),'16:47:13',TIMESTAMP((CURDATE() - INTERVAL 18 DAY), '16:00:00')),
(529,113,8,(CURDATE() - INTERVAL 17 DAY),'16:27:22',TIMESTAMP((CURDATE() - INTERVAL 17 DAY), '16:00:00')),
(530,113,8,(CURDATE() - INTERVAL 16 DAY),'19:03:59',TIMESTAMP((CURDATE() - INTERVAL 16 DAY), '19:00:00')),
(531,113,8,(CURDATE() - INTERVAL 13 DAY),'18:26:11',TIMESTAMP((CURDATE() - INTERVAL 13 DAY), '18:00:00')),
(532,113,8,(CURDATE() - INTERVAL 9 DAY),'18:23:57',TIMESTAMP((CURDATE() - INTERVAL 9 DAY), '18:00:00')),
(533,113,8,(CURDATE() - INTERVAL 8 DAY),'18:24:05',TIMESTAMP((CURDATE() - INTERVAL 8 DAY), '18:00:00')),
(534,113,8,(CURDATE() - INTERVAL 7 DAY),'20:55:34',TIMESTAMP((CURDATE() - INTERVAL 7 DAY), '20:00:00')),
(535,113,8,(CURDATE() - INTERVAL 6 DAY),'18:07:11',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '18:00:00')),
(536,113,8,(CURDATE() - INTERVAL 4 DAY),'17:46:14',TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '17:00:00')),
(537,114,8,(CURDATE() - INTERVAL 51 DAY),'18:22:09',TIMESTAMP((CURDATE() - INTERVAL 51 DAY), '18:00:00')),
(538,114,8,(CURDATE() - INTERVAL 50 DAY),'20:48:07',TIMESTAMP((CURDATE() - INTERVAL 50 DAY), '20:00:00')),
(539,114,8,(CURDATE() - INTERVAL 49 DAY),'20:26:39',TIMESTAMP((CURDATE() - INTERVAL 49 DAY), '20:00:00')),
(540,114,8,(CURDATE() - INTERVAL 46 DAY),'17:04:06',TIMESTAMP((CURDATE() - INTERVAL 46 DAY), '17:00:00')),
(541,114,8,(CURDATE() - INTERVAL 41 DAY),'16:25:28',TIMESTAMP((CURDATE() - INTERVAL 41 DAY), '16:00:00')),
(542,114,8,(CURDATE() - INTERVAL 40 DAY),'17:48:55',TIMESTAMP((CURDATE() - INTERVAL 40 DAY), '17:00:00')),
(543,114,8,(CURDATE() - INTERVAL 38 DAY),'18:14:52',TIMESTAMP((CURDATE() - INTERVAL 38 DAY), '18:00:00')),
(544,114,8,(CURDATE() - INTERVAL 32 DAY),'17:42:33',TIMESTAMP((CURDATE() - INTERVAL 32 DAY), '17:00:00')),
(545,114,8,(CURDATE() - INTERVAL 31 DAY),'18:17:03',TIMESTAMP((CURDATE() - INTERVAL 31 DAY), '18:00:00')),
(546,114,8,(CURDATE() - INTERVAL 27 DAY),'20:27:35',TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '20:00:00')),
(547,115,8,(CURDATE() - INTERVAL 90 DAY),'18:26:09',TIMESTAMP((CURDATE() - INTERVAL 90 DAY), '18:00:00')),
(548,115,8,(CURDATE() - INTERVAL 89 DAY),'17:48:34',TIMESTAMP((CURDATE() - INTERVAL 89 DAY), '17:00:00')),
(549,115,8,(CURDATE() - INTERVAL 88 DAY),'17:19:54',TIMESTAMP((CURDATE() - INTERVAL 88 DAY), '17:00:00')),
(550,115,8,(CURDATE() - INTERVAL 87 DAY),'18:58:03',TIMESTAMP((CURDATE() - INTERVAL 87 DAY), '18:00:00')),
(551,115,8,(CURDATE() - INTERVAL 86 DAY),'18:35:33',TIMESTAMP((CURDATE() - INTERVAL 86 DAY), '18:00:00')),
(552,115,8,(CURDATE() - INTERVAL 85 DAY),'17:16:13',TIMESTAMP((CURDATE() - INTERVAL 85 DAY), '17:00:00')),
(553,115,8,(CURDATE() - INTERVAL 84 DAY),'16:59:28',TIMESTAMP((CURDATE() - INTERVAL 84 DAY), '16:00:00')),
(554,115,8,(CURDATE() - INTERVAL 82 DAY),'20:53:12',TIMESTAMP((CURDATE() - INTERVAL 82 DAY), '20:00:00')),
(555,115,8,(CURDATE() - INTERVAL 81 DAY),'18:43:38',TIMESTAMP((CURDATE() - INTERVAL 81 DAY), '18:00:00')),
(556,115,8,(CURDATE() - INTERVAL 80 DAY),'16:12:51',TIMESTAMP((CURDATE() - INTERVAL 80 DAY), '16:00:00')),
(557,115,8,(CURDATE() - INTERVAL 78 DAY),'19:13:30',TIMESTAMP((CURDATE() - INTERVAL 78 DAY), '19:00:00')),
(558,115,8,(CURDATE() - INTERVAL 77 DAY),'18:19:58',TIMESTAMP((CURDATE() - INTERVAL 77 DAY), '18:00:00')),
(559,115,8,(CURDATE() - INTERVAL 76 DAY),'17:47:07',TIMESTAMP((CURDATE() - INTERVAL 76 DAY), '17:00:00')),
(560,115,8,(CURDATE() - INTERVAL 75 DAY),'18:58:15',TIMESTAMP((CURDATE() - INTERVAL 75 DAY), '18:00:00')),
(561,115,8,(CURDATE() - INTERVAL 74 DAY),'20:13:25',TIMESTAMP((CURDATE() - INTERVAL 74 DAY), '20:00:00')),
(562,115,8,(CURDATE() - INTERVAL 72 DAY),'18:24:29',TIMESTAMP((CURDATE() - INTERVAL 72 DAY), '18:00:00')),
(563,115,8,(CURDATE() - INTERVAL 71 DAY),'18:19:16',TIMESTAMP((CURDATE() - INTERVAL 71 DAY), '18:00:00')),
(564,115,8,(CURDATE() - INTERVAL 70 DAY),'18:29:06',TIMESTAMP((CURDATE() - INTERVAL 70 DAY), '18:00:00')),
(565,115,8,(CURDATE() - INTERVAL 68 DAY),'18:58:13',TIMESTAMP((CURDATE() - INTERVAL 68 DAY), '18:00:00')),
(566,115,8,(CURDATE() - INTERVAL 67 DAY),'18:02:36',TIMESTAMP((CURDATE() - INTERVAL 67 DAY), '18:00:00')),
(567,115,8,(CURDATE() - INTERVAL 65 DAY),'16:16:35',TIMESTAMP((CURDATE() - INTERVAL 65 DAY), '16:00:00')),
(568,115,8,(CURDATE() - INTERVAL 63 DAY),'18:18:09',TIMESTAMP((CURDATE() - INTERVAL 63 DAY), '18:00:00')),
(569,115,8,(CURDATE() - INTERVAL 62 DAY),'17:24:36',TIMESTAMP((CURDATE() - INTERVAL 62 DAY), '17:00:00')),
(570,115,8,(CURDATE() - INTERVAL 60 DAY),'20:43:21',TIMESTAMP((CURDATE() - INTERVAL 60 DAY), '20:00:00')),
(571,115,8,(CURDATE() - INTERVAL 59 DAY),'18:46:41',TIMESTAMP((CURDATE() - INTERVAL 59 DAY), '18:00:00')),
(572,115,8,(CURDATE() - INTERVAL 58 DAY),'18:10:46',TIMESTAMP((CURDATE() - INTERVAL 58 DAY), '18:00:00')),
(573,115,8,(CURDATE() - INTERVAL 56 DAY),'20:34:31',TIMESTAMP((CURDATE() - INTERVAL 56 DAY), '20:00:00')),
(574,115,8,(CURDATE() - INTERVAL 55 DAY),'19:41:03',TIMESTAMP((CURDATE() - INTERVAL 55 DAY), '19:00:00')),
(575,115,8,(CURDATE() - INTERVAL 54 DAY),'16:52:42',TIMESTAMP((CURDATE() - INTERVAL 54 DAY), '16:00:00')),
(576,115,8,(CURDATE() - INTERVAL 53 DAY),'16:26:08',TIMESTAMP((CURDATE() - INTERVAL 53 DAY), '16:00:00')),
(577,115,8,(CURDATE() - INTERVAL 51 DAY),'20:09:00',TIMESTAMP((CURDATE() - INTERVAL 51 DAY), '20:00:00')),
(578,115,8,(CURDATE() - INTERVAL 50 DAY),'18:23:03',TIMESTAMP((CURDATE() - INTERVAL 50 DAY), '18:00:00')),
(579,115,8,(CURDATE() - INTERVAL 49 DAY),'20:59:39',TIMESTAMP((CURDATE() - INTERVAL 49 DAY), '20:00:00')),
(580,115,8,(CURDATE() - INTERVAL 47 DAY),'16:00:34',TIMESTAMP((CURDATE() - INTERVAL 47 DAY), '16:00:00')),
(581,115,8,(CURDATE() - INTERVAL 46 DAY),'16:01:33',TIMESTAMP((CURDATE() - INTERVAL 46 DAY), '16:00:00')),
(582,115,8,(CURDATE() - INTERVAL 45 DAY),'19:18:01',TIMESTAMP((CURDATE() - INTERVAL 45 DAY), '19:00:00')),
(583,115,8,(CURDATE() - INTERVAL 44 DAY),'20:43:27',TIMESTAMP((CURDATE() - INTERVAL 44 DAY), '20:00:00')),
(584,115,8,(CURDATE() - INTERVAL 41 DAY),'16:33:09',TIMESTAMP((CURDATE() - INTERVAL 41 DAY), '16:00:00')),
(585,115,8,(CURDATE() - INTERVAL 40 DAY),'19:33:16',TIMESTAMP((CURDATE() - INTERVAL 40 DAY), '19:00:00')),
(586,115,8,(CURDATE() - INTERVAL 38 DAY),'18:05:23',TIMESTAMP((CURDATE() - INTERVAL 38 DAY), '18:00:00')),
(587,115,8,(CURDATE() - INTERVAL 36 DAY),'17:44:14',TIMESTAMP((CURDATE() - INTERVAL 36 DAY), '17:00:00')),
(588,115,8,(CURDATE() - INTERVAL 35 DAY),'16:41:54',TIMESTAMP((CURDATE() - INTERVAL 35 DAY), '16:00:00')),
(589,115,8,(CURDATE() - INTERVAL 34 DAY),'16:05:25',TIMESTAMP((CURDATE() - INTERVAL 34 DAY), '16:00:00')),
(590,115,8,(CURDATE() - INTERVAL 33 DAY),'19:30:03',TIMESTAMP((CURDATE() - INTERVAL 33 DAY), '19:00:00')),
(591,115,8,(CURDATE() - INTERVAL 32 DAY),'20:10:05',TIMESTAMP((CURDATE() - INTERVAL 32 DAY), '20:00:00')),
(592,115,8,(CURDATE() - INTERVAL 31 DAY),'18:41:50',TIMESTAMP((CURDATE() - INTERVAL 31 DAY), '18:00:00')),
(593,115,8,(CURDATE() - INTERVAL 30 DAY),'16:57:33',TIMESTAMP((CURDATE() - INTERVAL 30 DAY), '16:00:00')),
(594,115,8,(CURDATE() - INTERVAL 28 DAY),'20:56:36',TIMESTAMP((CURDATE() - INTERVAL 28 DAY), '20:00:00')),
(595,115,8,(CURDATE() - INTERVAL 27 DAY),'16:59:04',TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '16:00:00')),
(596,115,8,(CURDATE() - INTERVAL 26 DAY),'18:57:34',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '18:00:00')),
(597,115,8,(CURDATE() - INTERVAL 25 DAY),'16:11:59',TIMESTAMP((CURDATE() - INTERVAL 25 DAY), '16:00:00')),
(598,115,8,(CURDATE() - INTERVAL 23 DAY),'17:37:09',TIMESTAMP((CURDATE() - INTERVAL 23 DAY), '17:00:00')),
(599,115,8,(CURDATE() - INTERVAL 21 DAY),'18:59:04',TIMESTAMP((CURDATE() - INTERVAL 21 DAY), '18:00:00')),
(600,115,8,(CURDATE() - INTERVAL 20 DAY),'19:15:36',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '19:00:00')),
(601,115,8,(CURDATE() - INTERVAL 18 DAY),'19:21:24',TIMESTAMP((CURDATE() - INTERVAL 18 DAY), '19:00:00')),
(602,115,8,(CURDATE() - INTERVAL 16 DAY),'20:46:05',TIMESTAMP((CURDATE() - INTERVAL 16 DAY), '20:00:00')),
(603,115,8,(CURDATE() - INTERVAL 15 DAY),'18:03:06',TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '18:00:00')),
(604,115,8,(CURDATE() - INTERVAL 14 DAY),'16:21:38',TIMESTAMP((CURDATE() - INTERVAL 14 DAY), '16:00:00')),
(605,115,8,(CURDATE() - INTERVAL 11 DAY),'18:01:40',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '18:00:00')),
(606,115,8,(CURDATE() - INTERVAL 10 DAY),'18:31:14',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '18:00:00')),
(607,115,8,(CURDATE() - INTERVAL 9 DAY),'18:27:11',TIMESTAMP((CURDATE() - INTERVAL 9 DAY), '18:00:00')),
(608,115,8,(CURDATE() - INTERVAL 8 DAY),'20:24:05',TIMESTAMP((CURDATE() - INTERVAL 8 DAY), '20:00:00')),
(609,115,8,(CURDATE() - INTERVAL 6 DAY),'17:45:04',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '17:00:00')),
(610,115,8,(CURDATE() - INTERVAL 5 DAY),'17:24:45',TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '17:00:00')),
(611,115,8,(CURDATE() - INTERVAL 3 DAY),'18:20:23',TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '18:00:00')),
(612,115,8,(CURDATE() - INTERVAL 2 DAY),'16:19:28',TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '16:00:00')),
(613,115,8,(CURDATE() - INTERVAL 1 DAY),'18:06:08',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '18:00:00')),
(614,115,8,CURDATE(),'17:28:00',TIMESTAMP(CURDATE(), '17:00:00')),
(615,116,8,CURDATE(),'18:05:00',TIMESTAMP(CURDATE(), '18:00:00')),
(616,117,8,CURDATE(),'17:24:00',TIMESTAMP(CURDATE(), '17:00:00')),
(617,118,8,(CURDATE() - INTERVAL 43 DAY),'19:10:43',TIMESTAMP((CURDATE() - INTERVAL 43 DAY), '19:00:00')),
(618,118,8,(CURDATE() - INTERVAL 41 DAY),'18:17:31',TIMESTAMP((CURDATE() - INTERVAL 41 DAY), '18:00:00')),
(619,118,8,(CURDATE() - INTERVAL 40 DAY),'17:27:17',TIMESTAMP((CURDATE() - INTERVAL 40 DAY), '17:00:00')),
(620,118,8,(CURDATE() - INTERVAL 37 DAY),'18:15:46',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '18:00:00')),
(621,118,8,(CURDATE() - INTERVAL 34 DAY),'16:08:19',TIMESTAMP((CURDATE() - INTERVAL 34 DAY), '16:00:00')),
(622,118,8,(CURDATE() - INTERVAL 33 DAY),'18:21:53',TIMESTAMP((CURDATE() - INTERVAL 33 DAY), '18:00:00')),
(623,118,8,(CURDATE() - INTERVAL 30 DAY),'18:27:52',TIMESTAMP((CURDATE() - INTERVAL 30 DAY), '18:00:00')),
(624,118,8,(CURDATE() - INTERVAL 26 DAY),'19:44:12',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '19:00:00')),
(625,118,8,(CURDATE() - INTERVAL 24 DAY),'18:20:18',TIMESTAMP((CURDATE() - INTERVAL 24 DAY), '18:00:00')),
(626,118,8,(CURDATE() - INTERVAL 19 DAY),'18:52:50',TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '18:00:00')),
(627,118,8,(CURDATE() - INTERVAL 17 DAY),'19:12:37',TIMESTAMP((CURDATE() - INTERVAL 17 DAY), '19:00:00')),
(628,118,8,(CURDATE() - INTERVAL 15 DAY),'19:01:46',TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '19:00:00')),
(629,118,8,(CURDATE() - INTERVAL 11 DAY),'20:04:52',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '20:00:00')),
(630,118,8,(CURDATE() - INTERVAL 7 DAY),'18:15:16',TIMESTAMP((CURDATE() - INTERVAL 7 DAY), '18:00:00')),
(631,118,8,(CURDATE() - INTERVAL 3 DAY),'19:30:37',TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '19:00:00')),
(632,119,8,(CURDATE() - INTERVAL 23 DAY),'07:38:40',TIMESTAMP((CURDATE() - INTERVAL 23 DAY), '07:00:00')),
(633,119,8,(CURDATE() - INTERVAL 21 DAY),'06:42:42',TIMESTAMP((CURDATE() - INTERVAL 21 DAY), '06:00:00')),
(634,119,8,(CURDATE() - INTERVAL 20 DAY),'08:39:02',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '08:00:00')),
(635,119,8,(CURDATE() - INTERVAL 19 DAY),'08:43:41',TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '08:00:00')),
(636,119,8,(CURDATE() - INTERVAL 18 DAY),'06:50:27',TIMESTAMP((CURDATE() - INTERVAL 18 DAY), '06:00:00')),
(637,119,8,(CURDATE() - INTERVAL 17 DAY),'05:16:14',TIMESTAMP((CURDATE() - INTERVAL 17 DAY), '05:00:00')),
(638,119,8,(CURDATE() - INTERVAL 16 DAY),'07:35:37',TIMESTAMP((CURDATE() - INTERVAL 16 DAY), '07:00:00')),
(639,119,8,(CURDATE() - INTERVAL 15 DAY),'06:28:23',TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '06:00:00')),
(640,119,8,(CURDATE() - INTERVAL 14 DAY),'08:37:44',TIMESTAMP((CURDATE() - INTERVAL 14 DAY), '08:00:00')),
(641,119,8,(CURDATE() - INTERVAL 13 DAY),'06:01:30',TIMESTAMP((CURDATE() - INTERVAL 13 DAY), '06:00:00')),
(642,119,8,(CURDATE() - INTERVAL 12 DAY),'07:58:05',TIMESTAMP((CURDATE() - INTERVAL 12 DAY), '07:00:00')),
(643,119,8,(CURDATE() - INTERVAL 11 DAY),'08:09:22',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '08:00:00')),
(644,119,8,(CURDATE() - INTERVAL 10 DAY),'07:50:13',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '07:00:00')),
(645,119,8,(CURDATE() - INTERVAL 9 DAY),'06:30:06',TIMESTAMP((CURDATE() - INTERVAL 9 DAY), '06:00:00')),
(646,119,8,(CURDATE() - INTERVAL 8 DAY),'08:28:20',TIMESTAMP((CURDATE() - INTERVAL 8 DAY), '08:00:00')),
(647,119,8,(CURDATE() - INTERVAL 7 DAY),'05:51:45',TIMESTAMP((CURDATE() - INTERVAL 7 DAY), '05:00:00')),
(648,119,8,(CURDATE() - INTERVAL 6 DAY),'06:41:06',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '06:00:00')),
(649,119,8,(CURDATE() - INTERVAL 5 DAY),'06:59:47',TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '06:00:00')),
(650,119,8,(CURDATE() - INTERVAL 4 DAY),'06:35:10',TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '06:00:00')),
(651,119,8,(CURDATE() - INTERVAL 3 DAY),'07:29:14',TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '07:00:00')),
(652,119,8,(CURDATE() - INTERVAL 1 DAY),'06:40:42',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '06:00:00')),
(653,119,8,CURDATE(),'06:47:00',TIMESTAMP(CURDATE(), '06:00:00')),
(654,120,8,(CURDATE() - INTERVAL 70 DAY),'05:45:13',TIMESTAMP((CURDATE() - INTERVAL 70 DAY), '05:00:00')),
(655,120,8,(CURDATE() - INTERVAL 69 DAY),'08:51:50',TIMESTAMP((CURDATE() - INTERVAL 69 DAY), '08:00:00')),
(656,120,8,(CURDATE() - INTERVAL 68 DAY),'05:51:55',TIMESTAMP((CURDATE() - INTERVAL 68 DAY), '05:00:00')),
(657,120,8,(CURDATE() - INTERVAL 66 DAY),'06:29:07',TIMESTAMP((CURDATE() - INTERVAL 66 DAY), '06:00:00')),
(658,120,8,(CURDATE() - INTERVAL 65 DAY),'07:33:40',TIMESTAMP((CURDATE() - INTERVAL 65 DAY), '07:00:00')),
(659,120,8,(CURDATE() - INTERVAL 64 DAY),'07:39:25',TIMESTAMP((CURDATE() - INTERVAL 64 DAY), '07:00:00')),
(660,120,8,(CURDATE() - INTERVAL 62 DAY),'07:39:11',TIMESTAMP((CURDATE() - INTERVAL 62 DAY), '07:00:00')),
(661,120,8,(CURDATE() - INTERVAL 59 DAY),'07:37:05',TIMESTAMP((CURDATE() - INTERVAL 59 DAY), '07:00:00')),
(662,120,8,(CURDATE() - INTERVAL 57 DAY),'06:19:07',TIMESTAMP((CURDATE() - INTERVAL 57 DAY), '06:00:00')),
(663,120,8,(CURDATE() - INTERVAL 56 DAY),'08:09:32',TIMESTAMP((CURDATE() - INTERVAL 56 DAY), '08:00:00')),
(664,120,8,(CURDATE() - INTERVAL 55 DAY),'07:08:36',TIMESTAMP((CURDATE() - INTERVAL 55 DAY), '07:00:00')),
(665,120,8,(CURDATE() - INTERVAL 54 DAY),'06:31:40',TIMESTAMP((CURDATE() - INTERVAL 54 DAY), '06:00:00')),
(666,120,8,(CURDATE() - INTERVAL 50 DAY),'06:31:18',TIMESTAMP((CURDATE() - INTERVAL 50 DAY), '06:00:00')),
(667,120,8,(CURDATE() - INTERVAL 49 DAY),'06:53:28',TIMESTAMP((CURDATE() - INTERVAL 49 DAY), '06:00:00')),
(668,120,8,(CURDATE() - INTERVAL 45 DAY),'06:52:24',TIMESTAMP((CURDATE() - INTERVAL 45 DAY), '06:00:00')),
(669,120,8,(CURDATE() - INTERVAL 42 DAY),'08:31:26',TIMESTAMP((CURDATE() - INTERVAL 42 DAY), '08:00:00')),
(670,120,8,(CURDATE() - INTERVAL 40 DAY),'06:05:36',TIMESTAMP((CURDATE() - INTERVAL 40 DAY), '06:00:00')),
(671,120,8,(CURDATE() - INTERVAL 39 DAY),'06:18:02',TIMESTAMP((CURDATE() - INTERVAL 39 DAY), '06:00:00')),
(672,120,8,(CURDATE() - INTERVAL 38 DAY),'07:18:10',TIMESTAMP((CURDATE() - INTERVAL 38 DAY), '07:00:00')),
(673,120,8,(CURDATE() - INTERVAL 34 DAY),'07:07:36',TIMESTAMP((CURDATE() - INTERVAL 34 DAY), '07:00:00')),
(674,120,8,(CURDATE() - INTERVAL 33 DAY),'07:52:23',TIMESTAMP((CURDATE() - INTERVAL 33 DAY), '07:00:00')),
(675,120,8,(CURDATE() - INTERVAL 29 DAY),'06:27:06',TIMESTAMP((CURDATE() - INTERVAL 29 DAY), '06:00:00')),
(676,120,8,(CURDATE() - INTERVAL 26 DAY),'05:28:16',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '05:00:00')),
(677,120,8,(CURDATE() - INTERVAL 25 DAY),'05:28:55',TIMESTAMP((CURDATE() - INTERVAL 25 DAY), '05:00:00')),
(678,120,8,(CURDATE() - INTERVAL 22 DAY),'08:37:44',TIMESTAMP((CURDATE() - INTERVAL 22 DAY), '08:00:00')),
(679,120,8,(CURDATE() - INTERVAL 21 DAY),'08:39:40',TIMESTAMP((CURDATE() - INTERVAL 21 DAY), '08:00:00')),
(680,120,8,(CURDATE() - INTERVAL 20 DAY),'07:08:50',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '07:00:00')),
(681,120,8,(CURDATE() - INTERVAL 19 DAY),'06:51:03',TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '06:00:00')),
(682,120,8,(CURDATE() - INTERVAL 15 DAY),'08:18:18',TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '08:00:00')),
(683,120,8,(CURDATE() - INTERVAL 9 DAY),'07:58:03',TIMESTAMP((CURDATE() - INTERVAL 9 DAY), '07:00:00')),
(684,120,8,(CURDATE() - INTERVAL 6 DAY),'06:15:09',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '06:00:00')),
(685,120,8,(CURDATE() - INTERVAL 1 DAY),'07:40:17',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '07:00:00')),
(686,121,8,(CURDATE() - INTERVAL 90 DAY),'05:25:32',TIMESTAMP((CURDATE() - INTERVAL 90 DAY), '05:00:00')),
(687,121,8,(CURDATE() - INTERVAL 89 DAY),'08:59:56',TIMESTAMP((CURDATE() - INTERVAL 89 DAY), '08:00:00')),
(688,121,8,(CURDATE() - INTERVAL 88 DAY),'07:20:37',TIMESTAMP((CURDATE() - INTERVAL 88 DAY), '07:00:00')),
(689,121,8,(CURDATE() - INTERVAL 87 DAY),'08:05:46',TIMESTAMP((CURDATE() - INTERVAL 87 DAY), '08:00:00')),
(690,121,8,(CURDATE() - INTERVAL 85 DAY),'08:22:54',TIMESTAMP((CURDATE() - INTERVAL 85 DAY), '08:00:00')),
(691,121,8,(CURDATE() - INTERVAL 84 DAY),'07:25:13',TIMESTAMP((CURDATE() - INTERVAL 84 DAY), '07:00:00')),
(692,121,8,(CURDATE() - INTERVAL 81 DAY),'06:53:18',TIMESTAMP((CURDATE() - INTERVAL 81 DAY), '06:00:00')),
(693,121,8,(CURDATE() - INTERVAL 80 DAY),'07:08:36',TIMESTAMP((CURDATE() - INTERVAL 80 DAY), '07:00:00')),
(694,121,8,(CURDATE() - INTERVAL 75 DAY),'08:50:53',TIMESTAMP((CURDATE() - INTERVAL 75 DAY), '08:00:00')),
(695,121,8,(CURDATE() - INTERVAL 74 DAY),'05:59:54',TIMESTAMP((CURDATE() - INTERVAL 74 DAY), '05:00:00')),
(696,121,8,(CURDATE() - INTERVAL 73 DAY),'07:00:27',TIMESTAMP((CURDATE() - INTERVAL 73 DAY), '07:00:00')),
(697,121,8,(CURDATE() - INTERVAL 72 DAY),'08:58:08',TIMESTAMP((CURDATE() - INTERVAL 72 DAY), '08:00:00')),
(698,121,8,(CURDATE() - INTERVAL 70 DAY),'06:05:41',TIMESTAMP((CURDATE() - INTERVAL 70 DAY), '06:00:00')),
(699,121,8,(CURDATE() - INTERVAL 69 DAY),'05:23:42',TIMESTAMP((CURDATE() - INTERVAL 69 DAY), '05:00:00')),
(700,121,8,(CURDATE() - INTERVAL 67 DAY),'07:40:19',TIMESTAMP((CURDATE() - INTERVAL 67 DAY), '07:00:00'));
INSERT INTO attendance (attendance_id,member_id,gym_id,check_in_date,check_in_time,created_at) VALUES
(701,121,8,(CURDATE() - INTERVAL 66 DAY),'06:27:41',TIMESTAMP((CURDATE() - INTERVAL 66 DAY), '06:00:00')),
(702,121,8,(CURDATE() - INTERVAL 65 DAY),'05:00:13',TIMESTAMP((CURDATE() - INTERVAL 65 DAY), '05:00:00')),
(703,121,8,(CURDATE() - INTERVAL 64 DAY),'06:37:14',TIMESTAMP((CURDATE() - INTERVAL 64 DAY), '06:00:00')),
(704,121,8,(CURDATE() - INTERVAL 63 DAY),'07:00:00',TIMESTAMP((CURDATE() - INTERVAL 63 DAY), '07:00:00')),
(705,121,8,(CURDATE() - INTERVAL 62 DAY),'05:55:27',TIMESTAMP((CURDATE() - INTERVAL 62 DAY), '05:00:00')),
(706,121,8,(CURDATE() - INTERVAL 61 DAY),'07:04:14',TIMESTAMP((CURDATE() - INTERVAL 61 DAY), '07:00:00')),
(707,121,8,(CURDATE() - INTERVAL 60 DAY),'08:51:06',TIMESTAMP((CURDATE() - INTERVAL 60 DAY), '08:00:00')),
(708,123,8,(CURDATE() - INTERVAL 11 DAY),'06:41:43',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '06:00:00')),
(709,123,8,(CURDATE() - INTERVAL 10 DAY),'07:36:00',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '07:00:00')),
(710,123,8,(CURDATE() - INTERVAL 8 DAY),'06:46:13',TIMESTAMP((CURDATE() - INTERVAL 8 DAY), '06:00:00')),
(711,123,8,(CURDATE() - INTERVAL 6 DAY),'07:39:43',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '07:00:00')),
(712,123,8,(CURDATE() - INTERVAL 4 DAY),'05:08:48',TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '05:00:00')),
(713,123,8,(CURDATE() - INTERVAL 3 DAY),'08:24:22',TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '08:00:00')),
(714,123,8,(CURDATE() - INTERVAL 1 DAY),'06:15:17',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '06:00:00')),
(715,124,8,(CURDATE() - INTERVAL 84 DAY),'19:38:32',TIMESTAMP((CURDATE() - INTERVAL 84 DAY), '19:00:00')),
(716,124,8,(CURDATE() - INTERVAL 83 DAY),'18:18:41',TIMESTAMP((CURDATE() - INTERVAL 83 DAY), '18:00:00')),
(717,124,8,(CURDATE() - INTERVAL 82 DAY),'17:31:24',TIMESTAMP((CURDATE() - INTERVAL 82 DAY), '17:00:00')),
(718,124,8,(CURDATE() - INTERVAL 81 DAY),'18:40:38',TIMESTAMP((CURDATE() - INTERVAL 81 DAY), '18:00:00')),
(719,124,8,(CURDATE() - INTERVAL 80 DAY),'16:23:59',TIMESTAMP((CURDATE() - INTERVAL 80 DAY), '16:00:00')),
(720,124,8,(CURDATE() - INTERVAL 79 DAY),'18:55:53',TIMESTAMP((CURDATE() - INTERVAL 79 DAY), '18:00:00')),
(721,124,8,(CURDATE() - INTERVAL 77 DAY),'20:11:48',TIMESTAMP((CURDATE() - INTERVAL 77 DAY), '20:00:00')),
(722,124,8,(CURDATE() - INTERVAL 76 DAY),'16:01:37',TIMESTAMP((CURDATE() - INTERVAL 76 DAY), '16:00:00')),
(723,124,8,(CURDATE() - INTERVAL 75 DAY),'18:13:02',TIMESTAMP((CURDATE() - INTERVAL 75 DAY), '18:00:00')),
(724,124,8,(CURDATE() - INTERVAL 72 DAY),'18:40:45',TIMESTAMP((CURDATE() - INTERVAL 72 DAY), '18:00:00')),
(725,124,8,(CURDATE() - INTERVAL 70 DAY),'20:25:05',TIMESTAMP((CURDATE() - INTERVAL 70 DAY), '20:00:00')),
(726,124,8,(CURDATE() - INTERVAL 67 DAY),'16:19:05',TIMESTAMP((CURDATE() - INTERVAL 67 DAY), '16:00:00')),
(727,124,8,(CURDATE() - INTERVAL 65 DAY),'17:34:20',TIMESTAMP((CURDATE() - INTERVAL 65 DAY), '17:00:00')),
(728,124,8,(CURDATE() - INTERVAL 64 DAY),'20:48:53',TIMESTAMP((CURDATE() - INTERVAL 64 DAY), '20:00:00')),
(729,124,8,(CURDATE() - INTERVAL 61 DAY),'18:46:54',TIMESTAMP((CURDATE() - INTERVAL 61 DAY), '18:00:00')),
(730,124,8,(CURDATE() - INTERVAL 60 DAY),'17:05:59',TIMESTAMP((CURDATE() - INTERVAL 60 DAY), '17:00:00')),
(731,124,8,(CURDATE() - INTERVAL 59 DAY),'18:39:38',TIMESTAMP((CURDATE() - INTERVAL 59 DAY), '18:00:00')),
(732,124,8,(CURDATE() - INTERVAL 58 DAY),'20:47:42',TIMESTAMP((CURDATE() - INTERVAL 58 DAY), '20:00:00')),
(733,124,8,(CURDATE() - INTERVAL 56 DAY),'20:08:44',TIMESTAMP((CURDATE() - INTERVAL 56 DAY), '20:00:00')),
(734,124,8,(CURDATE() - INTERVAL 55 DAY),'18:22:33',TIMESTAMP((CURDATE() - INTERVAL 55 DAY), '18:00:00')),
(735,124,8,(CURDATE() - INTERVAL 52 DAY),'18:08:47',TIMESTAMP((CURDATE() - INTERVAL 52 DAY), '18:00:00')),
(736,124,8,(CURDATE() - INTERVAL 50 DAY),'16:49:57',TIMESTAMP((CURDATE() - INTERVAL 50 DAY), '16:00:00')),
(737,124,8,(CURDATE() - INTERVAL 49 DAY),'18:17:33',TIMESTAMP((CURDATE() - INTERVAL 49 DAY), '18:00:00')),
(738,124,8,(CURDATE() - INTERVAL 48 DAY),'20:36:40',TIMESTAMP((CURDATE() - INTERVAL 48 DAY), '20:00:00')),
(739,124,8,(CURDATE() - INTERVAL 47 DAY),'18:32:23',TIMESTAMP((CURDATE() - INTERVAL 47 DAY), '18:00:00')),
(740,124,8,(CURDATE() - INTERVAL 46 DAY),'19:10:23',TIMESTAMP((CURDATE() - INTERVAL 46 DAY), '19:00:00')),
(741,124,8,(CURDATE() - INTERVAL 45 DAY),'16:57:36',TIMESTAMP((CURDATE() - INTERVAL 45 DAY), '16:00:00')),
(742,124,8,(CURDATE() - INTERVAL 43 DAY),'20:32:00',TIMESTAMP((CURDATE() - INTERVAL 43 DAY), '20:00:00')),
(743,124,8,(CURDATE() - INTERVAL 42 DAY),'16:15:02',TIMESTAMP((CURDATE() - INTERVAL 42 DAY), '16:00:00')),
(744,124,8,(CURDATE() - INTERVAL 41 DAY),'18:58:09',TIMESTAMP((CURDATE() - INTERVAL 41 DAY), '18:00:00')),
(745,124,8,(CURDATE() - INTERVAL 40 DAY),'16:35:51',TIMESTAMP((CURDATE() - INTERVAL 40 DAY), '16:00:00')),
(746,124,8,(CURDATE() - INTERVAL 37 DAY),'18:15:26',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '18:00:00')),
(747,124,8,(CURDATE() - INTERVAL 35 DAY),'16:36:23',TIMESTAMP((CURDATE() - INTERVAL 35 DAY), '16:00:00')),
(748,124,8,(CURDATE() - INTERVAL 34 DAY),'20:57:03',TIMESTAMP((CURDATE() - INTERVAL 34 DAY), '20:00:00')),
(749,124,8,(CURDATE() - INTERVAL 33 DAY),'19:02:25',TIMESTAMP((CURDATE() - INTERVAL 33 DAY), '19:00:00')),
(750,124,8,(CURDATE() - INTERVAL 32 DAY),'18:55:18',TIMESTAMP((CURDATE() - INTERVAL 32 DAY), '18:00:00')),
(751,124,8,(CURDATE() - INTERVAL 30 DAY),'16:35:29',TIMESTAMP((CURDATE() - INTERVAL 30 DAY), '16:00:00')),
(752,124,8,(CURDATE() - INTERVAL 29 DAY),'17:18:36',TIMESTAMP((CURDATE() - INTERVAL 29 DAY), '17:00:00')),
(753,124,8,(CURDATE() - INTERVAL 26 DAY),'18:37:31',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '18:00:00')),
(754,124,8,(CURDATE() - INTERVAL 20 DAY),'18:01:14',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '18:00:00')),
(755,124,8,(CURDATE() - INTERVAL 16 DAY),'18:00:48',TIMESTAMP((CURDATE() - INTERVAL 16 DAY), '18:00:00')),
(756,124,8,(CURDATE() - INTERVAL 12 DAY),'19:15:26',TIMESTAMP((CURDATE() - INTERVAL 12 DAY), '19:00:00')),
(757,124,8,(CURDATE() - INTERVAL 11 DAY),'16:09:45',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '16:00:00')),
(758,124,8,(CURDATE() - INTERVAL 10 DAY),'16:58:14',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '16:00:00')),
(759,124,8,(CURDATE() - INTERVAL 6 DAY),'20:05:37',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '20:00:00')),
(760,124,8,(CURDATE() - INTERVAL 5 DAY),'17:40:52',TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '17:00:00')),
(761,124,8,(CURDATE() - INTERVAL 4 DAY),'19:36:03',TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '19:00:00')),
(762,124,8,(CURDATE() - INTERVAL 3 DAY),'17:15:18',TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '17:00:00')),
(763,124,8,(CURDATE() - INTERVAL 2 DAY),'18:59:51',TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '18:00:00')),
(764,124,8,(CURDATE() - INTERVAL 1 DAY),'20:20:20',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '20:00:00')),
(765,124,8,CURDATE(),'07:04:00',TIMESTAMP(CURDATE(), '07:00:00')),
(766,125,8,(CURDATE() - INTERVAL 14 DAY),'05:10:28',TIMESTAMP((CURDATE() - INTERVAL 14 DAY), '05:00:00')),
(767,125,8,(CURDATE() - INTERVAL 13 DAY),'07:07:34',TIMESTAMP((CURDATE() - INTERVAL 13 DAY), '07:00:00')),
(768,125,8,(CURDATE() - INTERVAL 12 DAY),'06:28:19',TIMESTAMP((CURDATE() - INTERVAL 12 DAY), '06:00:00')),
(769,125,8,(CURDATE() - INTERVAL 11 DAY),'05:05:10',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '05:00:00')),
(770,125,8,(CURDATE() - INTERVAL 9 DAY),'08:44:38',TIMESTAMP((CURDATE() - INTERVAL 9 DAY), '08:00:00')),
(771,125,8,(CURDATE() - INTERVAL 8 DAY),'06:09:05',TIMESTAMP((CURDATE() - INTERVAL 8 DAY), '06:00:00')),
(772,125,8,(CURDATE() - INTERVAL 5 DAY),'05:43:19',TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '05:00:00')),
(773,125,8,(CURDATE() - INTERVAL 4 DAY),'06:01:25',TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '06:00:00')),
(774,125,8,CURDATE(),'06:51:00',TIMESTAMP(CURDATE(), '06:00:00')),
(775,126,101,(CURDATE() - INTERVAL 20 DAY),'06:08:12',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '06:00:00')),
(776,126,101,(CURDATE() - INTERVAL 18 DAY),'08:41:05',TIMESTAMP((CURDATE() - INTERVAL 18 DAY), '08:00:00')),
(777,126,101,(CURDATE() - INTERVAL 16 DAY),'05:01:04',TIMESTAMP((CURDATE() - INTERVAL 16 DAY), '05:00:00')),
(778,126,101,(CURDATE() - INTERVAL 15 DAY),'08:28:51',TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '08:00:00')),
(779,126,101,(CURDATE() - INTERVAL 14 DAY),'06:07:02',TIMESTAMP((CURDATE() - INTERVAL 14 DAY), '06:00:00')),
(780,126,101,(CURDATE() - INTERVAL 12 DAY),'07:27:52',TIMESTAMP((CURDATE() - INTERVAL 12 DAY), '07:00:00')),
(781,126,101,(CURDATE() - INTERVAL 10 DAY),'07:43:27',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '07:00:00')),
(782,126,101,(CURDATE() - INTERVAL 9 DAY),'06:58:11',TIMESTAMP((CURDATE() - INTERVAL 9 DAY), '06:00:00')),
(783,126,101,(CURDATE() - INTERVAL 8 DAY),'07:56:09',TIMESTAMP((CURDATE() - INTERVAL 8 DAY), '07:00:00')),
(784,126,101,(CURDATE() - INTERVAL 7 DAY),'07:39:15',TIMESTAMP((CURDATE() - INTERVAL 7 DAY), '07:00:00')),
(785,126,101,(CURDATE() - INTERVAL 5 DAY),'07:30:03',TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '07:00:00')),
(786,126,101,(CURDATE() - INTERVAL 4 DAY),'07:08:26',TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '07:00:00')),
(787,126,101,(CURDATE() - INTERVAL 3 DAY),'07:15:40',TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '07:00:00')),
(788,126,101,CURDATE(),'17:50:00',TIMESTAMP(CURDATE(), '17:00:00')),
(789,127,101,(CURDATE() - INTERVAL 49 DAY),'07:32:20',TIMESTAMP((CURDATE() - INTERVAL 49 DAY), '07:00:00')),
(790,127,101,(CURDATE() - INTERVAL 48 DAY),'06:01:20',TIMESTAMP((CURDATE() - INTERVAL 48 DAY), '06:00:00')),
(791,127,101,(CURDATE() - INTERVAL 47 DAY),'05:57:51',TIMESTAMP((CURDATE() - INTERVAL 47 DAY), '05:00:00')),
(792,127,101,(CURDATE() - INTERVAL 45 DAY),'07:33:22',TIMESTAMP((CURDATE() - INTERVAL 45 DAY), '07:00:00')),
(793,127,101,(CURDATE() - INTERVAL 41 DAY),'08:15:17',TIMESTAMP((CURDATE() - INTERVAL 41 DAY), '08:00:00')),
(794,127,101,(CURDATE() - INTERVAL 40 DAY),'08:03:48',TIMESTAMP((CURDATE() - INTERVAL 40 DAY), '08:00:00')),
(795,127,101,(CURDATE() - INTERVAL 38 DAY),'07:22:59',TIMESTAMP((CURDATE() - INTERVAL 38 DAY), '07:00:00')),
(796,127,101,(CURDATE() - INTERVAL 35 DAY),'07:20:51',TIMESTAMP((CURDATE() - INTERVAL 35 DAY), '07:00:00')),
(797,127,101,(CURDATE() - INTERVAL 33 DAY),'07:01:45',TIMESTAMP((CURDATE() - INTERVAL 33 DAY), '07:00:00')),
(798,127,101,(CURDATE() - INTERVAL 30 DAY),'07:12:53',TIMESTAMP((CURDATE() - INTERVAL 30 DAY), '07:00:00')),
(799,127,101,(CURDATE() - INTERVAL 27 DAY),'06:11:31',TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '06:00:00')),
(800,127,101,(CURDATE() - INTERVAL 26 DAY),'05:14:38',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '05:00:00')),
(801,127,101,(CURDATE() - INTERVAL 25 DAY),'07:30:00',TIMESTAMP((CURDATE() - INTERVAL 25 DAY), '07:00:00')),
(802,127,101,(CURDATE() - INTERVAL 24 DAY),'07:12:51',TIMESTAMP((CURDATE() - INTERVAL 24 DAY), '07:00:00')),
(803,127,101,(CURDATE() - INTERVAL 23 DAY),'08:11:58',TIMESTAMP((CURDATE() - INTERVAL 23 DAY), '08:00:00')),
(804,127,101,(CURDATE() - INTERVAL 20 DAY),'06:37:45',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '06:00:00')),
(805,127,101,(CURDATE() - INTERVAL 14 DAY),'08:25:37',TIMESTAMP((CURDATE() - INTERVAL 14 DAY), '08:00:00')),
(806,127,101,(CURDATE() - INTERVAL 13 DAY),'06:20:08',TIMESTAMP((CURDATE() - INTERVAL 13 DAY), '06:00:00')),
(807,127,101,(CURDATE() - INTERVAL 10 DAY),'08:31:41',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '08:00:00')),
(808,127,101,(CURDATE() - INTERVAL 9 DAY),'08:35:44',TIMESTAMP((CURDATE() - INTERVAL 9 DAY), '08:00:00')),
(809,127,101,(CURDATE() - INTERVAL 6 DAY),'08:37:52',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '08:00:00')),
(810,127,101,(CURDATE() - INTERVAL 5 DAY),'06:46:44',TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '06:00:00')),
(811,127,101,(CURDATE() - INTERVAL 4 DAY),'06:46:00',TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '06:00:00')),
(812,127,101,(CURDATE() - INTERVAL 1 DAY),'07:02:11',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '07:00:00')),
(813,128,101,(CURDATE() - INTERVAL 80 DAY),'18:09:21',TIMESTAMP((CURDATE() - INTERVAL 80 DAY), '18:00:00')),
(814,128,101,(CURDATE() - INTERVAL 78 DAY),'18:10:40',TIMESTAMP((CURDATE() - INTERVAL 78 DAY), '18:00:00')),
(815,128,101,(CURDATE() - INTERVAL 76 DAY),'20:42:40',TIMESTAMP((CURDATE() - INTERVAL 76 DAY), '20:00:00')),
(816,128,101,(CURDATE() - INTERVAL 74 DAY),'16:16:13',TIMESTAMP((CURDATE() - INTERVAL 74 DAY), '16:00:00')),
(817,128,101,(CURDATE() - INTERVAL 73 DAY),'16:22:16',TIMESTAMP((CURDATE() - INTERVAL 73 DAY), '16:00:00')),
(818,128,101,(CURDATE() - INTERVAL 70 DAY),'18:46:26',TIMESTAMP((CURDATE() - INTERVAL 70 DAY), '18:00:00')),
(819,128,101,(CURDATE() - INTERVAL 67 DAY),'18:22:34',TIMESTAMP((CURDATE() - INTERVAL 67 DAY), '18:00:00')),
(820,128,101,(CURDATE() - INTERVAL 66 DAY),'18:50:55',TIMESTAMP((CURDATE() - INTERVAL 66 DAY), '18:00:00')),
(821,128,101,(CURDATE() - INTERVAL 63 DAY),'18:04:51',TIMESTAMP((CURDATE() - INTERVAL 63 DAY), '18:00:00')),
(822,128,101,(CURDATE() - INTERVAL 61 DAY),'18:16:06',TIMESTAMP((CURDATE() - INTERVAL 61 DAY), '18:00:00')),
(823,128,101,(CURDATE() - INTERVAL 60 DAY),'17:56:24',TIMESTAMP((CURDATE() - INTERVAL 60 DAY), '17:00:00')),
(824,128,101,(CURDATE() - INTERVAL 59 DAY),'16:35:57',TIMESTAMP((CURDATE() - INTERVAL 59 DAY), '16:00:00')),
(825,128,101,(CURDATE() - INTERVAL 57 DAY),'19:57:30',TIMESTAMP((CURDATE() - INTERVAL 57 DAY), '19:00:00')),
(826,128,101,(CURDATE() - INTERVAL 55 DAY),'20:10:38',TIMESTAMP((CURDATE() - INTERVAL 55 DAY), '20:00:00')),
(827,128,101,(CURDATE() - INTERVAL 53 DAY),'16:21:13',TIMESTAMP((CURDATE() - INTERVAL 53 DAY), '16:00:00')),
(828,128,101,(CURDATE() - INTERVAL 51 DAY),'19:46:59',TIMESTAMP((CURDATE() - INTERVAL 51 DAY), '19:00:00')),
(829,128,101,(CURDATE() - INTERVAL 49 DAY),'18:19:15',TIMESTAMP((CURDATE() - INTERVAL 49 DAY), '18:00:00')),
(830,128,101,(CURDATE() - INTERVAL 48 DAY),'18:36:35',TIMESTAMP((CURDATE() - INTERVAL 48 DAY), '18:00:00')),
(831,128,101,(CURDATE() - INTERVAL 46 DAY),'18:00:27',TIMESTAMP((CURDATE() - INTERVAL 46 DAY), '18:00:00')),
(832,128,101,(CURDATE() - INTERVAL 45 DAY),'20:40:38',TIMESTAMP((CURDATE() - INTERVAL 45 DAY), '20:00:00')),
(833,128,101,(CURDATE() - INTERVAL 44 DAY),'16:01:13',TIMESTAMP((CURDATE() - INTERVAL 44 DAY), '16:00:00')),
(834,128,101,(CURDATE() - INTERVAL 43 DAY),'18:05:30',TIMESTAMP((CURDATE() - INTERVAL 43 DAY), '18:00:00')),
(835,128,101,(CURDATE() - INTERVAL 41 DAY),'18:30:31',TIMESTAMP((CURDATE() - INTERVAL 41 DAY), '18:00:00')),
(836,128,101,(CURDATE() - INTERVAL 39 DAY),'20:34:24',TIMESTAMP((CURDATE() - INTERVAL 39 DAY), '20:00:00')),
(837,128,101,(CURDATE() - INTERVAL 38 DAY),'18:23:11',TIMESTAMP((CURDATE() - INTERVAL 38 DAY), '18:00:00')),
(838,128,101,(CURDATE() - INTERVAL 37 DAY),'18:28:29',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '18:00:00')),
(839,128,101,(CURDATE() - INTERVAL 36 DAY),'18:36:03',TIMESTAMP((CURDATE() - INTERVAL 36 DAY), '18:00:00')),
(840,128,101,(CURDATE() - INTERVAL 35 DAY),'20:42:06',TIMESTAMP((CURDATE() - INTERVAL 35 DAY), '20:00:00')),
(841,128,101,(CURDATE() - INTERVAL 34 DAY),'18:51:34',TIMESTAMP((CURDATE() - INTERVAL 34 DAY), '18:00:00')),
(842,128,101,(CURDATE() - INTERVAL 33 DAY),'19:14:35',TIMESTAMP((CURDATE() - INTERVAL 33 DAY), '19:00:00')),
(843,128,101,(CURDATE() - INTERVAL 32 DAY),'18:52:33',TIMESTAMP((CURDATE() - INTERVAL 32 DAY), '18:00:00')),
(844,128,101,(CURDATE() - INTERVAL 31 DAY),'19:43:55',TIMESTAMP((CURDATE() - INTERVAL 31 DAY), '19:00:00')),
(845,128,101,(CURDATE() - INTERVAL 28 DAY),'18:05:25',TIMESTAMP((CURDATE() - INTERVAL 28 DAY), '18:00:00')),
(846,128,101,(CURDATE() - INTERVAL 20 DAY),'18:11:10',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '18:00:00')),
(847,128,101,(CURDATE() - INTERVAL 17 DAY),'18:05:43',TIMESTAMP((CURDATE() - INTERVAL 17 DAY), '18:00:00')),
(848,128,101,(CURDATE() - INTERVAL 16 DAY),'20:09:53',TIMESTAMP((CURDATE() - INTERVAL 16 DAY), '20:00:00')),
(849,128,101,(CURDATE() - INTERVAL 14 DAY),'20:58:51',TIMESTAMP((CURDATE() - INTERVAL 14 DAY), '20:00:00')),
(850,128,101,(CURDATE() - INTERVAL 13 DAY),'18:35:25',TIMESTAMP((CURDATE() - INTERVAL 13 DAY), '18:00:00')),
(851,128,101,(CURDATE() - INTERVAL 8 DAY),'20:39:37',TIMESTAMP((CURDATE() - INTERVAL 8 DAY), '20:00:00')),
(852,128,101,(CURDATE() - INTERVAL 6 DAY),'18:09:09',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '18:00:00')),
(853,128,101,(CURDATE() - INTERVAL 2 DAY),'16:36:49',TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '16:00:00')),
(854,128,101,(CURDATE() - INTERVAL 1 DAY),'18:55:34',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '18:00:00')),
(855,129,101,(CURDATE() - INTERVAL 27 DAY),'07:38:30',TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '07:00:00')),
(856,129,101,(CURDATE() - INTERVAL 26 DAY),'06:25:09',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '06:00:00')),
(857,129,101,(CURDATE() - INTERVAL 25 DAY),'08:44:25',TIMESTAMP((CURDATE() - INTERVAL 25 DAY), '08:00:00')),
(858,129,101,(CURDATE() - INTERVAL 24 DAY),'06:44:15',TIMESTAMP((CURDATE() - INTERVAL 24 DAY), '06:00:00')),
(859,129,101,(CURDATE() - INTERVAL 23 DAY),'07:58:17',TIMESTAMP((CURDATE() - INTERVAL 23 DAY), '07:00:00')),
(860,129,101,(CURDATE() - INTERVAL 21 DAY),'06:19:17',TIMESTAMP((CURDATE() - INTERVAL 21 DAY), '06:00:00')),
(861,129,101,(CURDATE() - INTERVAL 18 DAY),'06:08:19',TIMESTAMP((CURDATE() - INTERVAL 18 DAY), '06:00:00')),
(862,129,101,(CURDATE() - INTERVAL 16 DAY),'06:17:46',TIMESTAMP((CURDATE() - INTERVAL 16 DAY), '06:00:00')),
(863,129,101,(CURDATE() - INTERVAL 15 DAY),'08:05:12',TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '08:00:00')),
(864,129,101,(CURDATE() - INTERVAL 14 DAY),'07:47:31',TIMESTAMP((CURDATE() - INTERVAL 14 DAY), '07:00:00')),
(865,129,101,(CURDATE() - INTERVAL 10 DAY),'06:04:19',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '06:00:00')),
(866,129,101,(CURDATE() - INTERVAL 9 DAY),'07:08:49',TIMESTAMP((CURDATE() - INTERVAL 9 DAY), '07:00:00')),
(867,129,101,(CURDATE() - INTERVAL 6 DAY),'06:56:53',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '06:00:00')),
(868,129,101,(CURDATE() - INTERVAL 5 DAY),'05:15:02',TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '05:00:00')),
(869,129,101,(CURDATE() - INTERVAL 4 DAY),'06:45:12',TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '06:00:00')),
(870,129,101,(CURDATE() - INTERVAL 3 DAY),'07:32:25',TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '07:00:00')),
(871,129,101,(CURDATE() - INTERVAL 2 DAY),'05:43:01',TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '05:00:00')),
(872,129,101,(CURDATE() - INTERVAL 1 DAY),'07:38:28',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '07:00:00')),
(873,129,101,CURDATE(),'17:37:00',TIMESTAMP(CURDATE(), '17:00:00')),
(874,130,101,(CURDATE() - INTERVAL 39 DAY),'08:05:18',TIMESTAMP((CURDATE() - INTERVAL 39 DAY), '08:00:00')),
(875,130,101,(CURDATE() - INTERVAL 38 DAY),'05:10:54',TIMESTAMP((CURDATE() - INTERVAL 38 DAY), '05:00:00')),
(876,130,101,(CURDATE() - INTERVAL 37 DAY),'06:54:14',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '06:00:00')),
(877,130,101,(CURDATE() - INTERVAL 34 DAY),'07:32:01',TIMESTAMP((CURDATE() - INTERVAL 34 DAY), '07:00:00')),
(878,130,101,(CURDATE() - INTERVAL 30 DAY),'06:41:11',TIMESTAMP((CURDATE() - INTERVAL 30 DAY), '06:00:00')),
(879,130,101,(CURDATE() - INTERVAL 28 DAY),'06:38:51',TIMESTAMP((CURDATE() - INTERVAL 28 DAY), '06:00:00')),
(880,130,101,(CURDATE() - INTERVAL 24 DAY),'07:54:22',TIMESTAMP((CURDATE() - INTERVAL 24 DAY), '07:00:00')),
(881,130,101,(CURDATE() - INTERVAL 23 DAY),'06:29:19',TIMESTAMP((CURDATE() - INTERVAL 23 DAY), '06:00:00')),
(882,130,101,(CURDATE() - INTERVAL 20 DAY),'05:00:32',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '05:00:00')),
(883,130,101,(CURDATE() - INTERVAL 16 DAY),'07:38:18',TIMESTAMP((CURDATE() - INTERVAL 16 DAY), '07:00:00')),
(884,130,101,(CURDATE() - INTERVAL 15 DAY),'05:30:04',TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '05:00:00')),
(885,130,101,(CURDATE() - INTERVAL 14 DAY),'06:40:20',TIMESTAMP((CURDATE() - INTERVAL 14 DAY), '06:00:00')),
(886,130,101,(CURDATE() - INTERVAL 12 DAY),'08:57:41',TIMESTAMP((CURDATE() - INTERVAL 12 DAY), '08:00:00')),
(887,130,101,(CURDATE() - INTERVAL 11 DAY),'06:33:48',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '06:00:00')),
(888,130,101,(CURDATE() - INTERVAL 10 DAY),'05:51:54',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '05:00:00')),
(889,131,101,(CURDATE() - INTERVAL 3 DAY),'20:01:41',TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '20:00:00')),
(890,131,101,(CURDATE() - INTERVAL 2 DAY),'18:16:58',TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '18:00:00')),
(891,131,101,(CURDATE() - INTERVAL 1 DAY),'18:47:02',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '18:00:00')),
(892,131,101,CURDATE(),'18:52:00',TIMESTAMP(CURDATE(), '18:00:00')),
(893,134,102,(CURDATE() - INTERVAL 8 DAY),'16:30:08',TIMESTAMP((CURDATE() - INTERVAL 8 DAY), '16:00:00')),
(894,134,102,(CURDATE() - INTERVAL 5 DAY),'17:43:57',TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '17:00:00')),
(895,134,102,(CURDATE() - INTERVAL 4 DAY),'16:14:22',TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '16:00:00')),
(896,134,102,(CURDATE() - INTERVAL 3 DAY),'18:26:50',TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '18:00:00')),
(897,134,102,(CURDATE() - INTERVAL 1 DAY),'19:18:29',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '19:00:00')),
(898,135,102,(CURDATE() - INTERVAL 60 DAY),'07:39:04',TIMESTAMP((CURDATE() - INTERVAL 60 DAY), '07:00:00')),
(899,135,102,(CURDATE() - INTERVAL 59 DAY),'06:32:07',TIMESTAMP((CURDATE() - INTERVAL 59 DAY), '06:00:00')),
(900,135,102,(CURDATE() - INTERVAL 57 DAY),'06:26:03',TIMESTAMP((CURDATE() - INTERVAL 57 DAY), '06:00:00'));
INSERT INTO attendance (attendance_id,member_id,gym_id,check_in_date,check_in_time,created_at) VALUES
(901,135,102,(CURDATE() - INTERVAL 55 DAY),'06:21:26',TIMESTAMP((CURDATE() - INTERVAL 55 DAY), '06:00:00')),
(902,135,102,(CURDATE() - INTERVAL 51 DAY),'08:11:49',TIMESTAMP((CURDATE() - INTERVAL 51 DAY), '08:00:00')),
(903,135,102,(CURDATE() - INTERVAL 50 DAY),'06:40:11',TIMESTAMP((CURDATE() - INTERVAL 50 DAY), '06:00:00')),
(904,135,102,(CURDATE() - INTERVAL 49 DAY),'05:00:28',TIMESTAMP((CURDATE() - INTERVAL 49 DAY), '05:00:00')),
(905,135,102,(CURDATE() - INTERVAL 48 DAY),'06:36:48',TIMESTAMP((CURDATE() - INTERVAL 48 DAY), '06:00:00')),
(906,135,102,(CURDATE() - INTERVAL 47 DAY),'05:08:39',TIMESTAMP((CURDATE() - INTERVAL 47 DAY), '05:00:00')),
(907,135,102,(CURDATE() - INTERVAL 46 DAY),'07:25:27',TIMESTAMP((CURDATE() - INTERVAL 46 DAY), '07:00:00')),
(908,135,102,(CURDATE() - INTERVAL 44 DAY),'05:34:12',TIMESTAMP((CURDATE() - INTERVAL 44 DAY), '05:00:00')),
(909,135,102,(CURDATE() - INTERVAL 43 DAY),'05:57:20',TIMESTAMP((CURDATE() - INTERVAL 43 DAY), '05:00:00')),
(910,135,102,(CURDATE() - INTERVAL 41 DAY),'05:43:00',TIMESTAMP((CURDATE() - INTERVAL 41 DAY), '05:00:00')),
(911,135,102,(CURDATE() - INTERVAL 40 DAY),'06:14:44',TIMESTAMP((CURDATE() - INTERVAL 40 DAY), '06:00:00')),
(912,135,102,(CURDATE() - INTERVAL 38 DAY),'05:24:32',TIMESTAMP((CURDATE() - INTERVAL 38 DAY), '05:00:00')),
(913,135,102,(CURDATE() - INTERVAL 37 DAY),'06:04:52',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '06:00:00')),
(914,135,102,(CURDATE() - INTERVAL 36 DAY),'06:29:46',TIMESTAMP((CURDATE() - INTERVAL 36 DAY), '06:00:00')),
(915,135,102,(CURDATE() - INTERVAL 35 DAY),'07:21:27',TIMESTAMP((CURDATE() - INTERVAL 35 DAY), '07:00:00')),
(916,135,102,(CURDATE() - INTERVAL 32 DAY),'07:22:48',TIMESTAMP((CURDATE() - INTERVAL 32 DAY), '07:00:00')),
(917,135,102,(CURDATE() - INTERVAL 31 DAY),'07:01:14',TIMESTAMP((CURDATE() - INTERVAL 31 DAY), '07:00:00')),
(918,135,102,(CURDATE() - INTERVAL 30 DAY),'06:13:46',TIMESTAMP((CURDATE() - INTERVAL 30 DAY), '06:00:00')),
(919,135,102,(CURDATE() - INTERVAL 29 DAY),'07:10:07',TIMESTAMP((CURDATE() - INTERVAL 29 DAY), '07:00:00')),
(920,135,102,(CURDATE() - INTERVAL 28 DAY),'08:50:02',TIMESTAMP((CURDATE() - INTERVAL 28 DAY), '08:00:00')),
(921,135,102,(CURDATE() - INTERVAL 27 DAY),'08:16:49',TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '08:00:00')),
(922,135,102,(CURDATE() - INTERVAL 26 DAY),'05:38:03',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '05:00:00')),
(923,135,102,(CURDATE() - INTERVAL 25 DAY),'08:53:01',TIMESTAMP((CURDATE() - INTERVAL 25 DAY), '08:00:00')),
(924,135,102,(CURDATE() - INTERVAL 24 DAY),'05:26:28',TIMESTAMP((CURDATE() - INTERVAL 24 DAY), '05:00:00')),
(925,135,102,(CURDATE() - INTERVAL 23 DAY),'07:16:30',TIMESTAMP((CURDATE() - INTERVAL 23 DAY), '07:00:00')),
(926,135,102,(CURDATE() - INTERVAL 22 DAY),'06:44:43',TIMESTAMP((CURDATE() - INTERVAL 22 DAY), '06:00:00')),
(927,135,102,(CURDATE() - INTERVAL 21 DAY),'06:26:42',TIMESTAMP((CURDATE() - INTERVAL 21 DAY), '06:00:00')),
(928,135,102,(CURDATE() - INTERVAL 20 DAY),'07:17:39',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '07:00:00')),
(929,135,102,(CURDATE() - INTERVAL 19 DAY),'06:26:53',TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '06:00:00')),
(930,135,102,(CURDATE() - INTERVAL 17 DAY),'07:07:18',TIMESTAMP((CURDATE() - INTERVAL 17 DAY), '07:00:00')),
(931,135,102,(CURDATE() - INTERVAL 16 DAY),'05:31:12',TIMESTAMP((CURDATE() - INTERVAL 16 DAY), '05:00:00')),
(932,135,102,(CURDATE() - INTERVAL 15 DAY),'06:53:33',TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '06:00:00')),
(933,135,102,(CURDATE() - INTERVAL 13 DAY),'07:18:10',TIMESTAMP((CURDATE() - INTERVAL 13 DAY), '07:00:00')),
(934,135,102,(CURDATE() - INTERVAL 12 DAY),'07:58:13',TIMESTAMP((CURDATE() - INTERVAL 12 DAY), '07:00:00')),
(935,135,102,(CURDATE() - INTERVAL 11 DAY),'07:21:15',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '07:00:00')),
(936,135,102,(CURDATE() - INTERVAL 10 DAY),'08:05:58',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '08:00:00')),
(937,135,102,(CURDATE() - INTERVAL 9 DAY),'07:42:31',TIMESTAMP((CURDATE() - INTERVAL 9 DAY), '07:00:00')),
(938,135,102,(CURDATE() - INTERVAL 8 DAY),'05:49:32',TIMESTAMP((CURDATE() - INTERVAL 8 DAY), '05:00:00')),
(939,135,102,(CURDATE() - INTERVAL 7 DAY),'08:06:57',TIMESTAMP((CURDATE() - INTERVAL 7 DAY), '08:00:00')),
(940,135,102,(CURDATE() - INTERVAL 6 DAY),'06:29:18',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '06:00:00')),
(941,135,102,(CURDATE() - INTERVAL 5 DAY),'05:06:52',TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '05:00:00')),
(942,135,102,(CURDATE() - INTERVAL 4 DAY),'05:54:18',TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '05:00:00')),
(943,135,102,(CURDATE() - INTERVAL 3 DAY),'08:20:27',TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '08:00:00')),
(944,135,102,(CURDATE() - INTERVAL 2 DAY),'05:54:48',TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '05:00:00')),
(945,135,102,CURDATE(),'07:42:00',TIMESTAMP(CURDATE(), '07:00:00')),
(946,136,102,(CURDATE() - INTERVAL 24 DAY),'08:05:23',TIMESTAMP((CURDATE() - INTERVAL 24 DAY), '08:00:00')),
(947,136,102,(CURDATE() - INTERVAL 22 DAY),'07:25:29',TIMESTAMP((CURDATE() - INTERVAL 22 DAY), '07:00:00')),
(948,136,102,(CURDATE() - INTERVAL 21 DAY),'07:44:54',TIMESTAMP((CURDATE() - INTERVAL 21 DAY), '07:00:00')),
(949,136,102,(CURDATE() - INTERVAL 20 DAY),'07:41:56',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '07:00:00')),
(950,136,102,(CURDATE() - INTERVAL 18 DAY),'08:46:03',TIMESTAMP((CURDATE() - INTERVAL 18 DAY), '08:00:00')),
(951,136,102,(CURDATE() - INTERVAL 15 DAY),'07:30:51',TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '07:00:00')),
(952,136,102,(CURDATE() - INTERVAL 13 DAY),'07:24:49',TIMESTAMP((CURDATE() - INTERVAL 13 DAY), '07:00:00')),
(953,136,102,(CURDATE() - INTERVAL 12 DAY),'05:55:43',TIMESTAMP((CURDATE() - INTERVAL 12 DAY), '05:00:00')),
(954,136,102,(CURDATE() - INTERVAL 8 DAY),'07:07:56',TIMESTAMP((CURDATE() - INTERVAL 8 DAY), '07:00:00')),
(955,136,102,(CURDATE() - INTERVAL 7 DAY),'05:04:16',TIMESTAMP((CURDATE() - INTERVAL 7 DAY), '05:00:00')),
(956,136,102,(CURDATE() - INTERVAL 5 DAY),'08:33:49',TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '08:00:00')),
(957,136,102,(CURDATE() - INTERVAL 2 DAY),'08:55:21',TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '08:00:00')),
(958,137,102,(CURDATE() - INTERVAL 41 DAY),'07:57:39',TIMESTAMP((CURDATE() - INTERVAL 41 DAY), '07:00:00')),
(959,137,102,(CURDATE() - INTERVAL 40 DAY),'08:59:10',TIMESTAMP((CURDATE() - INTERVAL 40 DAY), '08:00:00')),
(960,137,102,(CURDATE() - INTERVAL 36 DAY),'07:20:15',TIMESTAMP((CURDATE() - INTERVAL 36 DAY), '07:00:00')),
(961,137,102,(CURDATE() - INTERVAL 35 DAY),'06:03:32',TIMESTAMP((CURDATE() - INTERVAL 35 DAY), '06:00:00')),
(962,137,102,(CURDATE() - INTERVAL 34 DAY),'08:24:25',TIMESTAMP((CURDATE() - INTERVAL 34 DAY), '08:00:00')),
(963,137,102,(CURDATE() - INTERVAL 32 DAY),'07:51:36',TIMESTAMP((CURDATE() - INTERVAL 32 DAY), '07:00:00')),
(964,137,102,(CURDATE() - INTERVAL 28 DAY),'07:47:41',TIMESTAMP((CURDATE() - INTERVAL 28 DAY), '07:00:00')),
(965,137,102,(CURDATE() - INTERVAL 27 DAY),'07:26:02',TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '07:00:00')),
(966,137,102,(CURDATE() - INTERVAL 25 DAY),'05:50:38',TIMESTAMP((CURDATE() - INTERVAL 25 DAY), '05:00:00')),
(967,137,102,(CURDATE() - INTERVAL 18 DAY),'05:52:14',TIMESTAMP((CURDATE() - INTERVAL 18 DAY), '05:00:00')),
(968,137,102,(CURDATE() - INTERVAL 16 DAY),'07:38:30',TIMESTAMP((CURDATE() - INTERVAL 16 DAY), '07:00:00')),
(969,138,102,(CURDATE() - INTERVAL 2 DAY),'20:14:00',TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '20:00:00')),
(970,138,102,(CURDATE() - INTERVAL 1 DAY),'20:51:18',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '20:00:00')),
(971,138,102,CURDATE(),'08:44:00',TIMESTAMP(CURDATE(), '08:00:00')),
(972,139,102,(CURDATE() - INTERVAL 90 DAY),'06:52:45',TIMESTAMP((CURDATE() - INTERVAL 90 DAY), '06:00:00')),
(973,139,102,(CURDATE() - INTERVAL 87 DAY),'06:12:07',TIMESTAMP((CURDATE() - INTERVAL 87 DAY), '06:00:00')),
(974,139,102,(CURDATE() - INTERVAL 81 DAY),'07:02:59',TIMESTAMP((CURDATE() - INTERVAL 81 DAY), '07:00:00')),
(975,139,102,(CURDATE() - INTERVAL 78 DAY),'07:29:42',TIMESTAMP((CURDATE() - INTERVAL 78 DAY), '07:00:00')),
(976,139,102,(CURDATE() - INTERVAL 74 DAY),'08:03:35',TIMESTAMP((CURDATE() - INTERVAL 74 DAY), '08:00:00')),
(977,139,102,(CURDATE() - INTERVAL 68 DAY),'07:11:46',TIMESTAMP((CURDATE() - INTERVAL 68 DAY), '07:00:00')),
(978,139,102,(CURDATE() - INTERVAL 66 DAY),'08:38:38',TIMESTAMP((CURDATE() - INTERVAL 66 DAY), '08:00:00')),
(979,139,102,(CURDATE() - INTERVAL 59 DAY),'06:18:28',TIMESTAMP((CURDATE() - INTERVAL 59 DAY), '06:00:00')),
(980,139,102,(CURDATE() - INTERVAL 57 DAY),'07:44:56',TIMESTAMP((CURDATE() - INTERVAL 57 DAY), '07:00:00')),
(981,139,102,(CURDATE() - INTERVAL 55 DAY),'08:35:55',TIMESTAMP((CURDATE() - INTERVAL 55 DAY), '08:00:00')),
(982,139,102,(CURDATE() - INTERVAL 54 DAY),'08:59:35',TIMESTAMP((CURDATE() - INTERVAL 54 DAY), '08:00:00')),
(983,139,102,(CURDATE() - INTERVAL 52 DAY),'07:45:18',TIMESTAMP((CURDATE() - INTERVAL 52 DAY), '07:00:00')),
(984,139,102,(CURDATE() - INTERVAL 49 DAY),'08:41:11',TIMESTAMP((CURDATE() - INTERVAL 49 DAY), '08:00:00')),
(985,139,102,(CURDATE() - INTERVAL 46 DAY),'05:48:22',TIMESTAMP((CURDATE() - INTERVAL 46 DAY), '05:00:00')),
(986,139,102,(CURDATE() - INTERVAL 36 DAY),'05:01:24',TIMESTAMP((CURDATE() - INTERVAL 36 DAY), '05:00:00')),
(987,139,102,(CURDATE() - INTERVAL 35 DAY),'08:03:12',TIMESTAMP((CURDATE() - INTERVAL 35 DAY), '08:00:00')),
(988,139,102,(CURDATE() - INTERVAL 34 DAY),'06:18:43',TIMESTAMP((CURDATE() - INTERVAL 34 DAY), '06:00:00')),
(989,139,102,(CURDATE() - INTERVAL 33 DAY),'05:44:50',TIMESTAMP((CURDATE() - INTERVAL 33 DAY), '05:00:00')),
(990,139,102,(CURDATE() - INTERVAL 32 DAY),'07:02:22',TIMESTAMP((CURDATE() - INTERVAL 32 DAY), '07:00:00')),
(991,139,102,(CURDATE() - INTERVAL 30 DAY),'08:47:35',TIMESTAMP((CURDATE() - INTERVAL 30 DAY), '08:00:00')),
(992,139,102,(CURDATE() - INTERVAL 26 DAY),'08:18:44',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '08:00:00')),
(993,139,102,(CURDATE() - INTERVAL 20 DAY),'07:03:00',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '07:00:00')),
(994,139,102,(CURDATE() - INTERVAL 18 DAY),'07:53:14',TIMESTAMP((CURDATE() - INTERVAL 18 DAY), '07:00:00')),
(995,139,102,(CURDATE() - INTERVAL 9 DAY),'06:43:04',TIMESTAMP((CURDATE() - INTERVAL 9 DAY), '06:00:00')),
(996,139,102,(CURDATE() - INTERVAL 8 DAY),'06:47:32',TIMESTAMP((CURDATE() - INTERVAL 8 DAY), '06:00:00')),
(997,139,102,(CURDATE() - INTERVAL 7 DAY),'05:27:17',TIMESTAMP((CURDATE() - INTERVAL 7 DAY), '05:00:00')),
(998,139,102,(CURDATE() - INTERVAL 5 DAY),'07:54:16',TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '07:00:00')),
(999,139,102,(CURDATE() - INTERVAL 4 DAY),'07:45:59',TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '07:00:00')),
(1000,139,102,(CURDATE() - INTERVAL 3 DAY),'06:59:20',TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '06:00:00')),
(1001,140,106,(CURDATE() - INTERVAL 70 DAY),'06:04:50',TIMESTAMP((CURDATE() - INTERVAL 70 DAY), '06:00:00')),
(1002,140,106,(CURDATE() - INTERVAL 68 DAY),'06:33:04',TIMESTAMP((CURDATE() - INTERVAL 68 DAY), '06:00:00')),
(1003,140,106,(CURDATE() - INTERVAL 66 DAY),'07:34:25',TIMESTAMP((CURDATE() - INTERVAL 66 DAY), '07:00:00')),
(1004,140,106,(CURDATE() - INTERVAL 65 DAY),'06:56:13',TIMESTAMP((CURDATE() - INTERVAL 65 DAY), '06:00:00')),
(1005,140,106,(CURDATE() - INTERVAL 63 DAY),'06:13:48',TIMESTAMP((CURDATE() - INTERVAL 63 DAY), '06:00:00')),
(1006,140,106,(CURDATE() - INTERVAL 61 DAY),'07:52:48',TIMESTAMP((CURDATE() - INTERVAL 61 DAY), '07:00:00')),
(1007,140,106,(CURDATE() - INTERVAL 59 DAY),'08:22:28',TIMESTAMP((CURDATE() - INTERVAL 59 DAY), '08:00:00')),
(1008,140,106,(CURDATE() - INTERVAL 58 DAY),'08:39:58',TIMESTAMP((CURDATE() - INTERVAL 58 DAY), '08:00:00')),
(1009,140,106,(CURDATE() - INTERVAL 54 DAY),'05:24:16',TIMESTAMP((CURDATE() - INTERVAL 54 DAY), '05:00:00')),
(1010,140,106,(CURDATE() - INTERVAL 53 DAY),'06:01:58',TIMESTAMP((CURDATE() - INTERVAL 53 DAY), '06:00:00')),
(1011,140,106,(CURDATE() - INTERVAL 52 DAY),'06:32:51',TIMESTAMP((CURDATE() - INTERVAL 52 DAY), '06:00:00')),
(1012,140,106,(CURDATE() - INTERVAL 51 DAY),'07:02:18',TIMESTAMP((CURDATE() - INTERVAL 51 DAY), '07:00:00')),
(1013,140,106,(CURDATE() - INTERVAL 49 DAY),'07:05:06',TIMESTAMP((CURDATE() - INTERVAL 49 DAY), '07:00:00')),
(1014,140,106,(CURDATE() - INTERVAL 48 DAY),'07:34:00',TIMESTAMP((CURDATE() - INTERVAL 48 DAY), '07:00:00')),
(1015,140,106,(CURDATE() - INTERVAL 46 DAY),'08:49:13',TIMESTAMP((CURDATE() - INTERVAL 46 DAY), '08:00:00')),
(1016,140,106,(CURDATE() - INTERVAL 44 DAY),'05:13:34',TIMESTAMP((CURDATE() - INTERVAL 44 DAY), '05:00:00')),
(1017,140,106,(CURDATE() - INTERVAL 40 DAY),'05:47:43',TIMESTAMP((CURDATE() - INTERVAL 40 DAY), '05:00:00')),
(1018,141,106,(CURDATE() - INTERVAL 44 DAY),'05:03:11',TIMESTAMP((CURDATE() - INTERVAL 44 DAY), '05:00:00')),
(1019,141,106,(CURDATE() - INTERVAL 40 DAY),'06:26:24',TIMESTAMP((CURDATE() - INTERVAL 40 DAY), '06:00:00')),
(1020,141,106,(CURDATE() - INTERVAL 39 DAY),'07:27:20',TIMESTAMP((CURDATE() - INTERVAL 39 DAY), '07:00:00')),
(1021,141,106,(CURDATE() - INTERVAL 38 DAY),'08:07:34',TIMESTAMP((CURDATE() - INTERVAL 38 DAY), '08:00:00')),
(1022,141,106,(CURDATE() - INTERVAL 37 DAY),'08:39:04',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '08:00:00')),
(1023,141,106,(CURDATE() - INTERVAL 33 DAY),'07:06:18',TIMESTAMP((CURDATE() - INTERVAL 33 DAY), '07:00:00')),
(1024,141,106,(CURDATE() - INTERVAL 31 DAY),'05:18:48',TIMESTAMP((CURDATE() - INTERVAL 31 DAY), '05:00:00')),
(1025,141,106,(CURDATE() - INTERVAL 29 DAY),'08:01:30',TIMESTAMP((CURDATE() - INTERVAL 29 DAY), '08:00:00')),
(1026,141,106,(CURDATE() - INTERVAL 28 DAY),'06:08:47',TIMESTAMP((CURDATE() - INTERVAL 28 DAY), '06:00:00')),
(1027,141,106,(CURDATE() - INTERVAL 27 DAY),'07:18:40',TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '07:00:00')),
(1028,141,106,(CURDATE() - INTERVAL 26 DAY),'08:56:58',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '08:00:00')),
(1029,141,106,(CURDATE() - INTERVAL 21 DAY),'07:09:07',TIMESTAMP((CURDATE() - INTERVAL 21 DAY), '07:00:00')),
(1030,141,106,(CURDATE() - INTERVAL 20 DAY),'07:38:25',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '07:00:00')),
(1031,141,106,(CURDATE() - INTERVAL 17 DAY),'08:47:57',TIMESTAMP((CURDATE() - INTERVAL 17 DAY), '08:00:00')),
(1032,141,106,(CURDATE() - INTERVAL 15 DAY),'08:54:32',TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '08:00:00')),
(1033,142,106,(CURDATE() - INTERVAL 20 DAY),'06:12:07',TIMESTAMP((CURDATE() - INTERVAL 20 DAY), '06:00:00')),
(1034,142,106,(CURDATE() - INTERVAL 19 DAY),'07:54:03',TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '07:00:00')),
(1035,142,106,(CURDATE() - INTERVAL 15 DAY),'07:04:18',TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '07:00:00')),
(1036,142,106,(CURDATE() - INTERVAL 13 DAY),'06:46:37',TIMESTAMP((CURDATE() - INTERVAL 13 DAY), '06:00:00')),
(1037,142,106,(CURDATE() - INTERVAL 12 DAY),'06:22:08',TIMESTAMP((CURDATE() - INTERVAL 12 DAY), '06:00:00')),
(1038,142,106,(CURDATE() - INTERVAL 10 DAY),'06:39:04',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '06:00:00')),
(1039,142,106,(CURDATE() - INTERVAL 8 DAY),'07:21:39',TIMESTAMP((CURDATE() - INTERVAL 8 DAY), '07:00:00')),
(1040,142,106,(CURDATE() - INTERVAL 5 DAY),'07:23:51',TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '07:00:00')),
(1041,142,106,(CURDATE() - INTERVAL 4 DAY),'07:10:00',TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '07:00:00')),
(1042,142,106,(CURDATE() - INTERVAL 3 DAY),'06:45:47',TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '06:00:00')),
(1043,142,106,(CURDATE() - INTERVAL 1 DAY),'06:08:43',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '06:00:00'));

/* 10. Workout plans assigned by trainers (newest = current plan) */
INSERT INTO workout_plans (workout_plan_id,member_id,trainer_id,title,details,assigned_date,created_at) VALUES
(101,3,101,'Mobility & Core — Beginner','Daily warm-up (10 min): cat-cow, world''s greatest stretch, hip circles, band pull-aparts

Mon / Thu
  Dead Bug 3x10
  Bird Dog 3x10 each side
  Glute Bridge 3x15
  Side Plank 3x30s each side

Tue / Fri — Yoga flow 30 min (Surya Namaskar x6, warrior series, pigeon pose)

Focus: posture, lower-back pain relief. Progress to weighted core work after 4 weeks.',(CURDATE() - INTERVAL 60 DAY),TIMESTAMP((CURDATE() - INTERVAL 60 DAY), '10:00:00')),
(102,3,101,'Strength Foundation — 4 Day Upper/Lower','Mon — Upper A
  Barbell Bench Press 4x8 (rest 90s)
  Bent-over Barbell Row 4x8
  Overhead Press 3x10
  Lat Pulldown 3x12
  Plank 3x45s

Tue — Lower A
  Back Squat 4x6 (rest 2 min)
  Romanian Deadlift 3x10
  Walking Lunges 3x12 each leg
  Standing Calf Raise 4x15

Thu — Upper B
  Incline Dumbbell Press 4x10
  Seated Cable Row 4x10
  Lateral Raise 3x15
  EZ-bar Curl 3x12 / Rope Pushdown 3x12

Fri — Lower B
  Deadlift 3x5
  Leg Press 4x12
  Lying Leg Curl 3x12
  Hanging Knee Raise 3x15

Notes: add 2.5 kg to main lifts when all sets hit target reps. Sleep 7+ hrs.',(CURDATE() - INTERVAL 12 DAY),TIMESTAMP((CURDATE() - INTERVAL 12 DAY), '10:00:00')),
(103,101,101,'Push / Pull / Legs — Hypertrophy','Push: Bench Press 4x8, Incline DB Press 3x10, Cable Fly 3x12, Overhead Press 3x10, Lateral Raise 4x15, Tricep Dips 3x10
Pull: Pull-Up 4xAMRAP, Barbell Row 4x8, Face Pull 3x15, Hammer Curl 3x12, Preacher Curl 3x12
Legs: Squat 4x8, Leg Press 3x12, Leg Curl 3x12, Leg Extension 3x15, Calf Raise 4x15

Run PPL twice a week (6 days), Sunday rest. Rest 60-90s on accessories.',(CURDATE() - INTERVAL 15 DAY),TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '10:00:00')),
(104,102,102,'Fat Loss Circuit — 3 Days + Cardio','Mon / Wed / Fri — full-body circuit, 4 rounds, 60s rest between rounds
  Goblet Squat x15
  Push-Up x12
  Kettlebell Swing x20
  Dumbbell Row x12 each arm
  Mountain Climbers x30s

Tue / Thu — 35 min incline treadmill walk (zone 2, HR 120-140)
Sat — 45 min cycling or outdoor walk

Diet: 400-500 kcal deficit, 1.6 g protein per kg body weight, 3 L water/day.',(CURDATE() - INTERVAL 94 DAY),TIMESTAMP((CURDATE() - INTERVAL 94 DAY), '10:00:00')),
(105,102,102,'Mobility & Core — Beginner','Daily warm-up (10 min): cat-cow, world''s greatest stretch, hip circles, band pull-aparts

Mon / Thu
  Dead Bug 3x10
  Bird Dog 3x10 each side
  Glute Bridge 3x15
  Side Plank 3x30s each side

Tue / Fri — Yoga flow 30 min (Surya Namaskar x6, warrior series, pigeon pose)

Focus: posture, lower-back pain relief. Progress to weighted core work after 4 weeks.',(CURDATE() - INTERVAL 25 DAY),TIMESTAMP((CURDATE() - INTERVAL 25 DAY), '10:00:00')),
(106,103,103,'Fat Loss Circuit — 3 Days + Cardio','Mon / Wed / Fri — full-body circuit, 4 rounds, 60s rest between rounds
  Goblet Squat x15
  Push-Up x12
  Kettlebell Swing x20
  Dumbbell Row x12 each arm
  Mountain Climbers x30s

Tue / Thu — 35 min incline treadmill walk (zone 2, HR 120-140)
Sat — 45 min cycling or outdoor walk

Diet: 400-500 kcal deficit, 1.6 g protein per kg body weight, 3 L water/day.',(CURDATE() - INTERVAL 6 DAY),TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '10:00:00')),
(107,104,101,'Strength Foundation — 4 Day Upper/Lower','Mon — Upper A
  Barbell Bench Press 4x8 (rest 90s)
  Bent-over Barbell Row 4x8
  Overhead Press 3x10
  Lat Pulldown 3x12
  Plank 3x45s

Tue — Lower A
  Back Squat 4x6 (rest 2 min)
  Romanian Deadlift 3x10
  Walking Lunges 3x12 each leg
  Standing Calf Raise 4x15

Thu — Upper B
  Incline Dumbbell Press 4x10
  Seated Cable Row 4x10
  Lateral Raise 3x15
  EZ-bar Curl 3x12 / Rope Pushdown 3x12

Fri — Lower B
  Deadlift 3x5
  Leg Press 4x12
  Lying Leg Curl 3x12
  Hanging Knee Raise 3x15

Notes: add 2.5 kg to main lifts when all sets hit target reps. Sleep 7+ hrs.',(CURDATE() - INTERVAL 9 DAY),TIMESTAMP((CURDATE() - INTERVAL 9 DAY), '10:00:00')),
(108,105,104,'HIIT Conditioning Block','3 sessions per week, 30 min each
  Warm-up 5 min rowing
  EMOM 20 min: odd minutes 12 burpees, even minutes 15 wall balls
  Finisher: 4 x 200 m sprint on rower, 1 min rest
Retest 2 km row time at the end of week 4.',(CURDATE() - INTERVAL 18 DAY),TIMESTAMP((CURDATE() - INTERVAL 18 DAY), '10:00:00')),
(109,107,103,'Mobility & Core — Beginner','Daily warm-up (10 min): cat-cow, world''s greatest stretch, hip circles, band pull-aparts

Mon / Thu
  Dead Bug 3x10
  Bird Dog 3x10 each side
  Glute Bridge 3x15
  Side Plank 3x30s each side

Tue / Fri — Yoga flow 30 min (Surya Namaskar x6, warrior series, pigeon pose)

Focus: posture, lower-back pain relief. Progress to weighted core work after 4 weeks.',(CURDATE() - INTERVAL 59 DAY),TIMESTAMP((CURDATE() - INTERVAL 59 DAY), '10:00:00')),
(110,107,103,'Fat Loss Circuit — 3 Days + Cardio','Mon / Wed / Fri — full-body circuit, 4 rounds, 60s rest between rounds
  Goblet Squat x15
  Push-Up x12
  Kettlebell Swing x20
  Dumbbell Row x12 each arm
  Mountain Climbers x30s

Tue / Thu — 35 min incline treadmill walk (zone 2, HR 120-140)
Sat — 45 min cycling or outdoor walk

Diet: 400-500 kcal deficit, 1.6 g protein per kg body weight, 3 L water/day.',(CURDATE() - INTERVAL 24 DAY),TIMESTAMP((CURDATE() - INTERVAL 24 DAY), '10:00:00')),
(111,108,102,'Mobility & Core — Beginner','Daily warm-up (10 min): cat-cow, world''s greatest stretch, hip circles, band pull-aparts

Mon / Thu
  Dead Bug 3x10
  Bird Dog 3x10 each side
  Glute Bridge 3x15
  Side Plank 3x30s each side

Tue / Fri — Yoga flow 30 min (Surya Namaskar x6, warrior series, pigeon pose)

Focus: posture, lower-back pain relief. Progress to weighted core work after 4 weeks.',(CURDATE() - INTERVAL 24 DAY),TIMESTAMP((CURDATE() - INTERVAL 24 DAY), '10:00:00')),
(112,109,101,'Mobility & Core — Beginner','Daily warm-up (10 min): cat-cow, world''s greatest stretch, hip circles, band pull-aparts

Mon / Thu
  Dead Bug 3x10
  Bird Dog 3x10 each side
  Glute Bridge 3x15
  Side Plank 3x30s each side

Tue / Fri — Yoga flow 30 min (Surya Namaskar x6, warrior series, pigeon pose)

Focus: posture, lower-back pain relief. Progress to weighted core work after 4 weeks.',(CURDATE() - INTERVAL 99 DAY),TIMESTAMP((CURDATE() - INTERVAL 99 DAY), '10:00:00')),
(113,109,101,'Strength Foundation — 4 Day Upper/Lower','Mon — Upper A
  Barbell Bench Press 4x8 (rest 90s)
  Bent-over Barbell Row 4x8
  Overhead Press 3x10
  Lat Pulldown 3x12
  Plank 3x45s

Tue — Lower A
  Back Squat 4x6 (rest 2 min)
  Romanian Deadlift 3x10
  Walking Lunges 3x12 each leg
  Standing Calf Raise 4x15

Thu — Upper B
  Incline Dumbbell Press 4x10
  Seated Cable Row 4x10
  Lateral Raise 3x15
  EZ-bar Curl 3x12 / Rope Pushdown 3x12

Fri — Lower B
  Deadlift 3x5
  Leg Press 4x12
  Lying Leg Curl 3x12
  Hanging Knee Raise 3x15

Notes: add 2.5 kg to main lifts when all sets hit target reps. Sleep 7+ hrs.',(CURDATE() - INTERVAL 19 DAY),TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '10:00:00')),
(114,110,104,'HIIT Conditioning Block','3 sessions per week, 30 min each
  Warm-up 5 min rowing
  EMOM 20 min: odd minutes 12 burpees, even minutes 15 wall balls
  Finisher: 4 x 200 m sprint on rower, 1 min rest
Retest 2 km row time at the end of week 4.',(CURDATE() - INTERVAL 2 DAY),TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '10:00:00')),
(115,111,101,'Fat Loss Circuit — 3 Days + Cardio','Mon / Wed / Fri — full-body circuit, 4 rounds, 60s rest between rounds
  Goblet Squat x15
  Push-Up x12
  Kettlebell Swing x20
  Dumbbell Row x12 each arm
  Mountain Climbers x30s

Tue / Thu — 35 min incline treadmill walk (zone 2, HR 120-140)
Sat — 45 min cycling or outdoor walk

Diet: 400-500 kcal deficit, 1.6 g protein per kg body weight, 3 L water/day.',(CURDATE() - INTERVAL 149 DAY),TIMESTAMP((CURDATE() - INTERVAL 149 DAY), '10:00:00')),
(116,111,101,'Push / Pull / Legs — Hypertrophy','Push: Bench Press 4x8, Incline DB Press 3x10, Cable Fly 3x12, Overhead Press 3x10, Lateral Raise 4x15, Tricep Dips 3x10
Pull: Pull-Up 4xAMRAP, Barbell Row 4x8, Face Pull 3x15, Hammer Curl 3x12, Preacher Curl 3x12
Legs: Squat 4x8, Leg Press 3x12, Leg Curl 3x12, Leg Extension 3x15, Calf Raise 4x15

Run PPL twice a week (6 days), Sunday rest. Rest 60-90s on accessories.',(CURDATE() - INTERVAL 21 DAY),TIMESTAMP((CURDATE() - INTERVAL 21 DAY), '10:00:00')),
(117,112,103,'Fat Loss Circuit — 3 Days + Cardio','Mon / Wed / Fri — full-body circuit, 4 rounds, 60s rest between rounds
  Goblet Squat x15
  Push-Up x12
  Kettlebell Swing x20
  Dumbbell Row x12 each arm
  Mountain Climbers x30s

Tue / Thu — 35 min incline treadmill walk (zone 2, HR 120-140)
Sat — 45 min cycling or outdoor walk

Diet: 400-500 kcal deficit, 1.6 g protein per kg body weight, 3 L water/day.',(CURDATE() - INTERVAL 8 DAY),TIMESTAMP((CURDATE() - INTERVAL 8 DAY), '10:00:00')),
(118,114,102,'Fat Loss Circuit — 3 Days + Cardio','Mon / Wed / Fri — full-body circuit, 4 rounds, 60s rest between rounds
  Goblet Squat x15
  Push-Up x12
  Kettlebell Swing x20
  Dumbbell Row x12 each arm
  Mountain Climbers x30s

Tue / Thu — 35 min incline treadmill walk (zone 2, HR 120-140)
Sat — 45 min cycling or outdoor walk

Diet: 400-500 kcal deficit, 1.6 g protein per kg body weight, 3 L water/day.',(CURDATE() - INTERVAL 54 DAY),TIMESTAMP((CURDATE() - INTERVAL 54 DAY), '10:00:00')),
(119,114,102,'Mobility & Core — Beginner','Daily warm-up (10 min): cat-cow, world''s greatest stretch, hip circles, band pull-aparts

Mon / Thu
  Dead Bug 3x10
  Bird Dog 3x10 each side
  Glute Bridge 3x15
  Side Plank 3x30s each side

Tue / Fri — Yoga flow 30 min (Surya Namaskar x6, warrior series, pigeon pose)

Focus: posture, lower-back pain relief. Progress to weighted core work after 4 weeks.',(CURDATE() - INTERVAL 15 DAY),TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '10:00:00')),
(120,115,104,'HIIT Conditioning Block','3 sessions per week, 30 min each
  Warm-up 5 min rowing
  EMOM 20 min: odd minutes 12 burpees, even minutes 15 wall balls
  Finisher: 4 x 200 m sprint on rower, 1 min rest
Retest 2 km row time at the end of week 4.',(CURDATE() - INTERVAL 13 DAY),TIMESTAMP((CURDATE() - INTERVAL 13 DAY), '10:00:00')),
(121,117,101,'Strength Foundation — 4 Day Upper/Lower','Mon — Upper A
  Barbell Bench Press 4x8 (rest 90s)
  Bent-over Barbell Row 4x8
  Overhead Press 3x10
  Lat Pulldown 3x12
  Plank 3x45s

Tue — Lower A
  Back Squat 4x6 (rest 2 min)
  Romanian Deadlift 3x10
  Walking Lunges 3x12 each leg
  Standing Calf Raise 4x15

Thu — Upper B
  Incline Dumbbell Press 4x10
  Seated Cable Row 4x10
  Lateral Raise 3x15
  EZ-bar Curl 3x12 / Rope Pushdown 3x12

Fri — Lower B
  Deadlift 3x5
  Leg Press 4x12
  Lying Leg Curl 3x12
  Hanging Knee Raise 3x15

Notes: add 2.5 kg to main lifts when all sets hit target reps. Sleep 7+ hrs.',(CURDATE() + INTERVAL 2 DAY),TIMESTAMP((CURDATE() + INTERVAL 2 DAY), '10:00:00')),
(122,118,103,'Mobility & Core — Beginner','Daily warm-up (10 min): cat-cow, world''s greatest stretch, hip circles, band pull-aparts

Mon / Thu
  Dead Bug 3x10
  Bird Dog 3x10 each side
  Glute Bridge 3x15
  Side Plank 3x30s each side

Tue / Fri — Yoga flow 30 min (Surya Namaskar x6, warrior series, pigeon pose)

Focus: posture, lower-back pain relief. Progress to weighted core work after 4 weeks.',(CURDATE() - INTERVAL 44 DAY),TIMESTAMP((CURDATE() - INTERVAL 44 DAY), '10:00:00')),
(123,118,103,'Fat Loss Circuit — 3 Days + Cardio','Mon / Wed / Fri — full-body circuit, 4 rounds, 60s rest between rounds
  Goblet Squat x15
  Push-Up x12
  Kettlebell Swing x20
  Dumbbell Row x12 each arm
  Mountain Climbers x30s

Tue / Thu — 35 min incline treadmill walk (zone 2, HR 120-140)
Sat — 45 min cycling or outdoor walk

Diet: 400-500 kcal deficit, 1.6 g protein per kg body weight, 3 L water/day.',(CURDATE() - INTERVAL 15 DAY),TIMESTAMP((CURDATE() - INTERVAL 15 DAY), '10:00:00')),
(124,120,102,'Mobility & Core — Beginner','Daily warm-up (10 min): cat-cow, world''s greatest stretch, hip circles, band pull-aparts

Mon / Thu
  Dead Bug 3x10
  Bird Dog 3x10 each side
  Glute Bridge 3x15
  Side Plank 3x30s each side

Tue / Fri — Yoga flow 30 min (Surya Namaskar x6, warrior series, pigeon pose)

Focus: posture, lower-back pain relief. Progress to weighted core work after 4 weeks.',(CURDATE() - INTERVAL 69 DAY),TIMESTAMP((CURDATE() - INTERVAL 69 DAY), '10:00:00')),
(125,120,102,'Mobility & Core — Beginner','Daily warm-up (10 min): cat-cow, world''s greatest stretch, hip circles, band pull-aparts

Mon / Thu
  Dead Bug 3x10
  Bird Dog 3x10 each side
  Glute Bridge 3x15
  Side Plank 3x30s each side

Tue / Fri — Yoga flow 30 min (Surya Namaskar x6, warrior series, pigeon pose)

Focus: posture, lower-back pain relief. Progress to weighted core work after 4 weeks.',(CURDATE() - INTERVAL 12 DAY),TIMESTAMP((CURDATE() - INTERVAL 12 DAY), '10:00:00')),
(126,124,101,'Fat Loss Circuit — 3 Days + Cardio','Mon / Wed / Fri — full-body circuit, 4 rounds, 60s rest between rounds
  Goblet Squat x15
  Push-Up x12
  Kettlebell Swing x20
  Dumbbell Row x12 each arm
  Mountain Climbers x30s

Tue / Thu — 35 min incline treadmill walk (zone 2, HR 120-140)
Sat — 45 min cycling or outdoor walk

Diet: 400-500 kcal deficit, 1.6 g protein per kg body weight, 3 L water/day.',(CURDATE() - INTERVAL 149 DAY),TIMESTAMP((CURDATE() - INTERVAL 149 DAY), '10:00:00')),
(127,124,101,'Strength Foundation — 4 Day Upper/Lower','Mon — Upper A
  Barbell Bench Press 4x8 (rest 90s)
  Bent-over Barbell Row 4x8
  Overhead Press 3x10
  Lat Pulldown 3x12
  Plank 3x45s

Tue — Lower A
  Back Squat 4x6 (rest 2 min)
  Romanian Deadlift 3x10
  Walking Lunges 3x12 each leg
  Standing Calf Raise 4x15

Thu — Upper B
  Incline Dumbbell Press 4x10
  Seated Cable Row 4x10
  Lateral Raise 3x15
  EZ-bar Curl 3x12 / Rope Pushdown 3x12

Fri — Lower B
  Deadlift 3x5
  Leg Press 4x12
  Lying Leg Curl 3x12
  Hanging Knee Raise 3x15

Notes: add 2.5 kg to main lifts when all sets hit target reps. Sleep 7+ hrs.',(CURDATE() - INTERVAL 3 DAY),TIMESTAMP((CURDATE() - INTERVAL 3 DAY), '10:00:00')),
(128,125,104,'Mobility & Core — Beginner','Daily warm-up (10 min): cat-cow, world''s greatest stretch, hip circles, band pull-aparts

Mon / Thu
  Dead Bug 3x10
  Bird Dog 3x10 each side
  Glute Bridge 3x15
  Side Plank 3x30s each side

Tue / Fri — Yoga flow 30 min (Surya Namaskar x6, warrior series, pigeon pose)

Focus: posture, lower-back pain relief. Progress to weighted core work after 4 weeks.',(CURDATE() - INTERVAL 14 DAY),TIMESTAMP((CURDATE() - INTERVAL 14 DAY), '10:00:00')),
(129,125,104,'HIIT Conditioning Block','3 sessions per week, 30 min each
  Warm-up 5 min rowing
  EMOM 20 min: odd minutes 12 burpees, even minutes 15 wall balls
  Finisher: 4 x 200 m sprint on rower, 1 min rest
Retest 2 km row time at the end of week 4.',(CURDATE() - INTERVAL 13 DAY),TIMESTAMP((CURDATE() - INTERVAL 13 DAY), '10:00:00')),
(130,126,106,'Fat Loss Circuit — 3 Days + Cardio','Mon / Wed / Fri — full-body circuit, 4 rounds, 60s rest between rounds
  Goblet Squat x15
  Push-Up x12
  Kettlebell Swing x20
  Dumbbell Row x12 each arm
  Mountain Climbers x30s

Tue / Thu — 35 min incline treadmill walk (zone 2, HR 120-140)
Sat — 45 min cycling or outdoor walk

Diet: 400-500 kcal deficit, 1.6 g protein per kg body weight, 3 L water/day.',(CURDATE() - INTERVAL 19 DAY),TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '10:00:00')),
(131,126,106,'Strength Foundation — 4 Day Upper/Lower','Mon — Upper A
  Barbell Bench Press 4x8 (rest 90s)
  Bent-over Barbell Row 4x8
  Overhead Press 3x10
  Lat Pulldown 3x12
  Plank 3x45s

Tue — Lower A
  Back Squat 4x6 (rest 2 min)
  Romanian Deadlift 3x10
  Walking Lunges 3x12 each leg
  Standing Calf Raise 4x15

Thu — Upper B
  Incline Dumbbell Press 4x10
  Seated Cable Row 4x10
  Lateral Raise 3x15
  EZ-bar Curl 3x12 / Rope Pushdown 3x12

Fri — Lower B
  Deadlift 3x5
  Leg Press 4x12
  Lying Leg Curl 3x12
  Hanging Knee Raise 3x15

Notes: add 2.5 kg to main lifts when all sets hit target reps. Sleep 7+ hrs.',(CURDATE() - INTERVAL 16 DAY),TIMESTAMP((CURDATE() - INTERVAL 16 DAY), '10:00:00')),
(132,127,106,'Fat Loss Circuit — 3 Days + Cardio','Mon / Wed / Fri — full-body circuit, 4 rounds, 60s rest between rounds
  Goblet Squat x15
  Push-Up x12
  Kettlebell Swing x20
  Dumbbell Row x12 each arm
  Mountain Climbers x30s

Tue / Thu — 35 min incline treadmill walk (zone 2, HR 120-140)
Sat — 45 min cycling or outdoor walk

Diet: 400-500 kcal deficit, 1.6 g protein per kg body weight, 3 L water/day.',(CURDATE() - INTERVAL 49 DAY),TIMESTAMP((CURDATE() - INTERVAL 49 DAY), '10:00:00')),
(133,127,106,'Strength Foundation — 4 Day Upper/Lower','Mon — Upper A
  Barbell Bench Press 4x8 (rest 90s)
  Bent-over Barbell Row 4x8
  Overhead Press 3x10
  Lat Pulldown 3x12
  Plank 3x45s

Tue — Lower A
  Back Squat 4x6 (rest 2 min)
  Romanian Deadlift 3x10
  Walking Lunges 3x12 each leg
  Standing Calf Raise 4x15

Thu — Upper B
  Incline Dumbbell Press 4x10
  Seated Cable Row 4x10
  Lateral Raise 3x15
  EZ-bar Curl 3x12 / Rope Pushdown 3x12

Fri — Lower B
  Deadlift 3x5
  Leg Press 4x12
  Lying Leg Curl 3x12
  Hanging Knee Raise 3x15

Notes: add 2.5 kg to main lifts when all sets hit target reps. Sleep 7+ hrs.',(CURDATE() - INTERVAL 2 DAY),TIMESTAMP((CURDATE() - INTERVAL 2 DAY), '10:00:00')),
(134,129,106,'Strength Foundation — 4 Day Upper/Lower','Mon — Upper A
  Barbell Bench Press 4x8 (rest 90s)
  Bent-over Barbell Row 4x8
  Overhead Press 3x10
  Lat Pulldown 3x12
  Plank 3x45s

Tue — Lower A
  Back Squat 4x6 (rest 2 min)
  Romanian Deadlift 3x10
  Walking Lunges 3x12 each leg
  Standing Calf Raise 4x15

Thu — Upper B
  Incline Dumbbell Press 4x10
  Seated Cable Row 4x10
  Lateral Raise 3x15
  EZ-bar Curl 3x12 / Rope Pushdown 3x12

Fri — Lower B
  Deadlift 3x5
  Leg Press 4x12
  Lying Leg Curl 3x12
  Hanging Knee Raise 3x15

Notes: add 2.5 kg to main lifts when all sets hit target reps. Sleep 7+ hrs.',(CURDATE() - INTERVAL 4 DAY),TIMESTAMP((CURDATE() - INTERVAL 4 DAY), '10:00:00')),
(135,132,106,'Strength Foundation — 4 Day Upper/Lower','Mon — Upper A
  Barbell Bench Press 4x8 (rest 90s)
  Bent-over Barbell Row 4x8
  Overhead Press 3x10
  Lat Pulldown 3x12
  Plank 3x45s

Tue — Lower A
  Back Squat 4x6 (rest 2 min)
  Romanian Deadlift 3x10
  Walking Lunges 3x12 each leg
  Standing Calf Raise 4x15

Thu — Upper B
  Incline Dumbbell Press 4x10
  Seated Cable Row 4x10
  Lateral Raise 3x15
  EZ-bar Curl 3x12 / Rope Pushdown 3x12

Fri — Lower B
  Deadlift 3x5
  Leg Press 4x12
  Lying Leg Curl 3x12
  Hanging Knee Raise 3x15

Notes: add 2.5 kg to main lifts when all sets hit target reps. Sleep 7+ hrs.',(CURDATE() + INTERVAL 1 DAY),TIMESTAMP((CURDATE() + INTERVAL 1 DAY), '10:00:00')),
(136,133,107,'Mobility & Core — Beginner','Daily warm-up (10 min): cat-cow, world''s greatest stretch, hip circles, band pull-aparts

Mon / Thu
  Dead Bug 3x10
  Bird Dog 3x10 each side
  Glute Bridge 3x15
  Side Plank 3x30s each side

Tue / Fri — Yoga flow 30 min (Surya Namaskar x6, warrior series, pigeon pose)

Focus: posture, lower-back pain relief. Progress to weighted core work after 4 weeks.',(CURDATE() + INTERVAL 1 DAY),TIMESTAMP((CURDATE() + INTERVAL 1 DAY), '10:00:00')),
(137,133,107,'Fat Loss Circuit — 3 Days + Cardio','Mon / Wed / Fri — full-body circuit, 4 rounds, 60s rest between rounds
  Goblet Squat x15
  Push-Up x12
  Kettlebell Swing x20
  Dumbbell Row x12 each arm
  Mountain Climbers x30s

Tue / Thu — 35 min incline treadmill walk (zone 2, HR 120-140)
Sat — 45 min cycling or outdoor walk

Diet: 400-500 kcal deficit, 1.6 g protein per kg body weight, 3 L water/day.',(CURDATE() + INTERVAL 2 DAY),TIMESTAMP((CURDATE() + INTERVAL 2 DAY), '10:00:00')),
(138,135,108,'Push / Pull / Legs — Hypertrophy','Push: Bench Press 4x8, Incline DB Press 3x10, Cable Fly 3x12, Overhead Press 3x10, Lateral Raise 4x15, Tricep Dips 3x10
Pull: Pull-Up 4xAMRAP, Barbell Row 4x8, Face Pull 3x15, Hammer Curl 3x12, Preacher Curl 3x12
Legs: Squat 4x8, Leg Press 3x12, Leg Curl 3x12, Leg Extension 3x15, Calf Raise 4x15

Run PPL twice a week (6 days), Sunday rest. Rest 60-90s on accessories.',(CURDATE() - INTERVAL 17 DAY),TIMESTAMP((CURDATE() - INTERVAL 17 DAY), '10:00:00')),
(139,137,108,'Mobility & Core — Beginner','Daily warm-up (10 min): cat-cow, world''s greatest stretch, hip circles, band pull-aparts

Mon / Thu
  Dead Bug 3x10
  Bird Dog 3x10 each side
  Glute Bridge 3x15
  Side Plank 3x30s each side

Tue / Fri — Yoga flow 30 min (Surya Namaskar x6, warrior series, pigeon pose)

Focus: posture, lower-back pain relief. Progress to weighted core work after 4 weeks.',(CURDATE() - INTERVAL 44 DAY),TIMESTAMP((CURDATE() - INTERVAL 44 DAY), '10:00:00')),
(140,137,108,'Push / Pull / Legs — Hypertrophy','Push: Bench Press 4x8, Incline DB Press 3x10, Cable Fly 3x12, Overhead Press 3x10, Lateral Raise 4x15, Tricep Dips 3x10
Pull: Pull-Up 4xAMRAP, Barbell Row 4x8, Face Pull 3x15, Hammer Curl 3x12, Preacher Curl 3x12
Legs: Squat 4x8, Leg Press 3x12, Leg Curl 3x12, Leg Extension 3x15, Calf Raise 4x15

Run PPL twice a week (6 days), Sunday rest. Rest 60-90s on accessories.',(CURDATE() - INTERVAL 12 DAY),TIMESTAMP((CURDATE() - INTERVAL 12 DAY), '10:00:00')),
(141,138,108,'Push / Pull / Legs — Hypertrophy','Push: Bench Press 4x8, Incline DB Press 3x10, Cable Fly 3x12, Overhead Press 3x10, Lateral Raise 4x15, Tricep Dips 3x10
Pull: Pull-Up 4xAMRAP, Barbell Row 4x8, Face Pull 3x15, Hammer Curl 3x12, Preacher Curl 3x12
Legs: Squat 4x8, Leg Press 3x12, Leg Curl 3x12, Leg Extension 3x15, Calf Raise 4x15

Run PPL twice a week (6 days), Sunday rest. Rest 60-90s on accessories.',CURDATE(),TIMESTAMP(CURDATE(), '10:00:00')),
(142,140,109,'Push / Pull / Legs — Hypertrophy','Push: Bench Press 4x8, Incline DB Press 3x10, Cable Fly 3x12, Overhead Press 3x10, Lateral Raise 4x15, Tricep Dips 3x10
Pull: Pull-Up 4xAMRAP, Barbell Row 4x8, Face Pull 3x15, Hammer Curl 3x12, Preacher Curl 3x12
Legs: Squat 4x8, Leg Press 3x12, Leg Curl 3x12, Leg Extension 3x15, Calf Raise 4x15

Run PPL twice a week (6 days), Sunday rest. Rest 60-90s on accessories.',(CURDATE() - INTERVAL 17 DAY),TIMESTAMP((CURDATE() - INTERVAL 17 DAY), '10:00:00')),
(143,141,109,'Push / Pull / Legs — Hypertrophy','Push: Bench Press 4x8, Incline DB Press 3x10, Cable Fly 3x12, Overhead Press 3x10, Lateral Raise 4x15, Tricep Dips 3x10
Pull: Pull-Up 4xAMRAP, Barbell Row 4x8, Face Pull 3x15, Hammer Curl 3x12, Preacher Curl 3x12
Legs: Squat 4x8, Leg Press 3x12, Leg Curl 3x12, Leg Extension 3x15, Calf Raise 4x15

Run PPL twice a week (6 days), Sunday rest. Rest 60-90s on accessories.',(CURDATE() - INTERVAL 6 DAY),TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '10:00:00')),
(144,142,109,'Fat Loss Circuit — 3 Days + Cardio','Mon / Wed / Fri — full-body circuit, 4 rounds, 60s rest between rounds
  Goblet Squat x15
  Push-Up x12
  Kettlebell Swing x20
  Dumbbell Row x12 each arm
  Mountain Climbers x30s

Tue / Thu — 35 min incline treadmill walk (zone 2, HR 120-140)
Sat — 45 min cycling or outdoor walk

Diet: 400-500 kcal deficit, 1.6 g protein per kg body weight, 3 L water/day.',(CURDATE() - INTERVAL 19 DAY),TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '10:00:00')),
(145,142,109,'Push / Pull / Legs — Hypertrophy','Push: Bench Press 4x8, Incline DB Press 3x10, Cable Fly 3x12, Overhead Press 3x10, Lateral Raise 4x15, Tricep Dips 3x10
Pull: Pull-Up 4xAMRAP, Barbell Row 4x8, Face Pull 3x15, Hammer Curl 3x12, Preacher Curl 3x12
Legs: Squat 4x8, Leg Press 3x12, Leg Curl 3x12, Leg Extension 3x15, Calf Raise 4x15

Run PPL twice a week (6 days), Sunday rest. Rest 60-90s on accessories.',(CURDATE() - INTERVAL 5 DAY),TIMESTAMP((CURDATE() - INTERVAL 5 DAY), '10:00:00'));

/* 11. BMI history (Adarsh's shows a downward trend from Overweight towards Normal) */
INSERT INTO bmi_records (bmi_id,user_id,height,weight,bmi,category,created_at) VALUES
(101,6,176.00,83.60,27.0,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 55 DAY), '08:15:00')),
(102,6,176.00,82.30,26.6,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 46 DAY), '08:15:00')),
(103,6,176.00,81.30,26.2,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '08:15:00')),
(104,6,176.00,79.00,25.5,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 28 DAY), '08:15:00')),
(105,6,176.00,77.70,25.1,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 19 DAY), '08:15:00')),
(106,6,176.00,76.90,24.8,'Normal weight',TIMESTAMP((CURDATE() - INTERVAL 10 DAY), '08:15:00')),
(107,101,182.00,89.10,26.9,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 71 DAY), '08:15:00')),
(108,101,182.00,87.00,26.3,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 48 DAY), '08:15:00')),
(109,101,182.00,86.00,26.0,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 24 DAY), '08:15:00')),
(110,102,162.00,51.40,19.6,'Normal weight',TIMESTAMP((CURDATE() - INTERVAL 33 DAY), '08:15:00')),
(111,102,162.00,51.40,19.6,'Normal weight',TIMESTAMP((CURDATE() - INTERVAL 22 DAY), '08:15:00')),
(112,102,162.00,49.90,19.0,'Normal weight',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '08:15:00')),
(113,103,153.00,68.40,29.2,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 90 DAY), '08:15:00')),
(114,103,153.00,68.80,29.4,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 68 DAY), '08:15:00')),
(115,103,153.00,69.40,29.6,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 45 DAY), '08:15:00')),
(116,103,153.00,69.20,29.6,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 23 DAY), '08:15:00')),
(117,104,178.00,82.00,25.9,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 69 DAY), '08:15:00')),
(118,104,178.00,81.70,25.8,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 46 DAY), '08:15:00')),
(119,104,178.00,82.40,26.0,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 23 DAY), '08:15:00')),
(120,105,181.00,84.00,25.6,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 54 DAY), '08:15:00')),
(121,105,181.00,82.50,25.2,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 44 DAY), '08:15:00')),
(122,105,181.00,81.70,24.9,'Normal weight',TIMESTAMP((CURDATE() - INTERVAL 33 DAY), '08:15:00')),
(123,105,181.00,80.80,24.7,'Normal weight',TIMESTAMP((CURDATE() - INTERVAL 22 DAY), '08:15:00')),
(124,105,181.00,79.20,24.2,'Normal weight',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '08:15:00')),
(125,107,163.00,64.60,24.3,'Normal weight',TIMESTAMP((CURDATE() - INTERVAL 86 DAY), '08:15:00')),
(126,107,163.00,63.20,23.8,'Normal weight',TIMESTAMP((CURDATE() - INTERVAL 43 DAY), '08:15:00')),
(127,108,182.00,88.50,26.7,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 87 DAY), '08:15:00')),
(128,108,182.00,89.40,27.0,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 44 DAY), '08:15:00')),
(129,109,178.00,72.80,23.0,'Normal weight',TIMESTAMP((CURDATE() - INTERVAL 44 DAY), '08:15:00')),
(130,109,178.00,70.90,22.4,'Normal weight',TIMESTAMP((CURDATE() - INTERVAL 36 DAY), '08:15:00')),
(131,109,178.00,69.80,22.0,'Normal weight',TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '08:15:00')),
(132,109,178.00,67.90,21.4,'Normal weight',TIMESTAMP((CURDATE() - INTERVAL 18 DAY), '08:15:00')),
(133,109,178.00,67.00,21.1,'Normal weight',TIMESTAMP((CURDATE() - INTERVAL 9 DAY), '08:15:00')),
(134,112,179.00,63.70,19.9,'Normal weight',TIMESTAMP((CURDATE() - INTERVAL 88 DAY), '08:15:00')),
(135,112,179.00,61.90,19.3,'Normal weight',TIMESTAMP((CURDATE() - INTERVAL 59 DAY), '08:15:00')),
(136,112,179.00,61.60,19.2,'Normal weight',TIMESTAMP((CURDATE() - INTERVAL 30 DAY), '08:15:00')),
(137,113,164.00,48.60,18.1,'Underweight',TIMESTAMP((CURDATE() - INTERVAL 66 DAY), '08:15:00')),
(138,113,164.00,48.60,18.1,'Underweight',TIMESTAMP((CURDATE() - INTERVAL 33 DAY), '08:15:00')),
(139,114,165.00,72.90,26.8,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 36 DAY), '08:15:00')),
(140,114,165.00,72.30,26.6,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 27 DAY), '08:15:00')),
(141,114,165.00,70.70,26.0,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 18 DAY), '08:15:00')),
(142,114,165.00,70.30,25.8,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 9 DAY), '08:15:00')),
(143,115,175.00,79.10,25.8,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 78 DAY), '08:15:00')),
(144,115,175.00,80.00,26.1,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 63 DAY), '08:15:00')),
(145,115,175.00,80.50,26.3,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 47 DAY), '08:15:00')),
(146,115,175.00,80.60,26.3,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 32 DAY), '08:15:00')),
(147,115,175.00,81.50,26.6,'Overweight',TIMESTAMP((CURDATE() - INTERVAL 16 DAY), '08:15:00'));

/* 12. Workout splits built in the split builder */
INSERT INTO user_splits (split_id,user_id,split_type,created_at) VALUES
(101,6,'bro',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '19:05:00')),
(102,101,'bro',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '19:05:00')),
(103,102,'custom',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '19:05:00')),
(104,107,'custom',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '19:05:00')),
(105,108,'custom',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '19:05:00')),
(106,113,'bro',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '19:05:00'));
INSERT INTO split_exercises (id,split_id,body_part,exercise_name,created_at) VALUES
(101,101,'chest','Barbell Bench Press',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '19:05:00')),
(102,101,'chest','Dumbbell Flyes',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '19:05:00')),
(103,101,'chest','Pec Deck Machine',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '19:05:00')),
(104,101,'back','Deadlift',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '19:05:00')),
(105,101,'back','T-Bar Row',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '19:05:00')),
(106,101,'back','Seated Cable Row',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '19:05:00')),
(107,101,'shoulders','Overhead Press',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '19:05:00')),
(108,101,'shoulders','Lateral Raise',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '19:05:00')),
(109,101,'shoulders','Face Pull',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '19:05:00')),
(110,101,'biceps','Barbell Curl',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '19:05:00')),
(111,101,'biceps','Preacher Curl',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '19:05:00')),
(112,101,'triceps','Rope Pushdown',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '19:05:00')),
(113,101,'quads','Leg Extension',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '19:05:00')),
(114,101,'abs','Hanging Leg Raise',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '19:05:00')),
(115,101,'abs','Plank',TIMESTAMP((CURDATE() - INTERVAL 6 DAY), '19:05:00')),
(116,102,'chest','Barbell Bench Press',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '19:05:00')),
(117,102,'chest','Dumbbell Flyes',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '19:05:00')),
(118,102,'chest','Pec Deck Machine',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '19:05:00')),
(119,102,'back','Deadlift',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '19:05:00')),
(120,102,'back','T-Bar Row',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '19:05:00')),
(121,102,'back','Seated Cable Row',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '19:05:00')),
(122,102,'shoulders','Overhead Press',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '19:05:00')),
(123,102,'shoulders','Lateral Raise',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '19:05:00')),
(124,102,'shoulders','Face Pull',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '19:05:00')),
(125,102,'biceps','Barbell Curl',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '19:05:00')),
(126,102,'biceps','Preacher Curl',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '19:05:00')),
(127,102,'triceps','Rope Pushdown',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '19:05:00')),
(128,102,'quads','Leg Extension',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '19:05:00')),
(129,102,'abs','Hanging Leg Raise',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '19:05:00')),
(130,102,'abs','Plank',TIMESTAMP((CURDATE() - INTERVAL 37 DAY), '19:05:00')),
(131,103,'chest','Push-Up',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '19:05:00')),
(132,103,'chest','Machine Chest Press',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '19:05:00')),
(133,103,'back','Lat Pulldown',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '19:05:00')),
(134,103,'glutes','Hip Thrust',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '19:05:00')),
(135,103,'quads','Goblet Squat',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '19:05:00')),
(136,103,'abs','Plank',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '19:05:00')),
(137,103,'abs','Crunch',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '19:05:00')),
(138,104,'chest','Push-Up',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '19:05:00')),
(139,104,'chest','Machine Chest Press',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '19:05:00')),
(140,104,'back','Lat Pulldown',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '19:05:00')),
(141,104,'glutes','Hip Thrust',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '19:05:00')),
(142,104,'quads','Goblet Squat',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '19:05:00')),
(143,104,'abs','Plank',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '19:05:00')),
(144,104,'abs','Crunch',TIMESTAMP((CURDATE() - INTERVAL 11 DAY), '19:05:00')),
(145,105,'chest','Push-Up',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '19:05:00')),
(146,105,'chest','Machine Chest Press',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '19:05:00')),
(147,105,'back','Lat Pulldown',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '19:05:00')),
(148,105,'glutes','Hip Thrust',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '19:05:00')),
(149,105,'quads','Goblet Squat',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '19:05:00')),
(150,105,'abs','Plank',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '19:05:00')),
(151,105,'abs','Crunch',TIMESTAMP((CURDATE() - INTERVAL 26 DAY), '19:05:00')),
(152,106,'chest','Barbell Bench Press',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '19:05:00')),
(153,106,'chest','Dumbbell Flyes',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '19:05:00')),
(154,106,'chest','Pec Deck Machine',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '19:05:00')),
(155,106,'back','Deadlift',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '19:05:00')),
(156,106,'back','T-Bar Row',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '19:05:00')),
(157,106,'back','Seated Cable Row',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '19:05:00')),
(158,106,'shoulders','Overhead Press',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '19:05:00')),
(159,106,'shoulders','Lateral Raise',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '19:05:00')),
(160,106,'shoulders','Face Pull',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '19:05:00')),
(161,106,'biceps','Barbell Curl',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '19:05:00')),
(162,106,'biceps','Preacher Curl',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '19:05:00')),
(163,106,'triceps','Rope Pushdown',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '19:05:00')),
(164,106,'quads','Leg Extension',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '19:05:00')),
(165,106,'abs','Hanging Leg Raise',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '19:05:00')),
(166,106,'abs','Plank',TIMESTAMP((CURDATE() - INTERVAL 1 DAY), '19:05:00'));

/* 13. A second admin account */
INSERT INTO admins (admin_id,full_name,email,password,created_at) VALUES (101,'Project Reviewer','reviewer@fitco.com','demo123',NOW());

COMMIT;