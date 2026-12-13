-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 13, 2026 at 03:40 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `paypen`
--

-- --------------------------------------------------------

--
-- Table structure for table `audit_logs`
--

CREATE TABLE `audit_logs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `actor_user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `action` varchar(255) NOT NULL,
  `target_type` varchar(255) DEFAULT NULL,
  `target_id` bigint(20) UNSIGNED DEFAULT NULL,
  `old_values` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`old_values`)),
  `new_values` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`new_values`)),
  `ip_address` varchar(45) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `audit_logs`
--

INSERT INTO `audit_logs` (`id`, `actor_user_id`, `action`, `target_type`, `target_id`, `old_values`, `new_values`, `ip_address`, `created_at`) VALUES
(1, 2, 'deposit_completed', 'App\\Models\\Transaction', 1, NULL, '{\"amount\":2500000,\"gateway_reference\":\"SBX-DEP-YUYWE300Q5WA\",\"wallet_id\":7}', '127.0.0.1', '2026-12-01 11:28:08'),
(2, 3, 'deposit_completed', 'App\\Models\\Transaction', 2, NULL, '{\"amount\":1000000,\"gateway_reference\":\"SBX-DEP-1X8XPBPCJBOE\",\"wallet_id\":8}', '127.0.0.1', '2026-12-01 11:28:09'),
(3, 4, 'user_registered', 'App\\Models\\User', 4, NULL, '{\"name\":\"Danial Arif\",\"email\":\"daniyalarif2004@gmail.com\",\"role\":\"user\"}', '127.0.0.1', '2026-12-01 11:30:15'),
(4, 4, 'email_verified', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-01 11:30:25'),
(5, 4, 'deposit_completed', 'App\\Models\\Transaction', 4, NULL, '{\"amount\":400000,\"gateway_reference\":\"SBX-DEP-FSFM0THFDM9U\",\"wallet_id\":9}', '127.0.0.1', '2026-12-01 11:30:54'),
(6, 4, 'mpin_updated', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-01 11:31:34'),
(7, 4, 'p2p_transfer_completed', 'App\\Models\\Transaction', 5, NULL, '{\"amount\":50000,\"fee\":750,\"total_debit\":50750,\"recipient_id\":3,\"flagged_for_review\":false}', '127.0.0.1', '2026-12-01 11:31:43'),
(8, 4, 'user_logged_out', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-01 11:32:36'),
(9, 3, 'user_logged_in', 'App\\Models\\User', 3, NULL, NULL, '127.0.0.1', '2026-12-01 11:33:57'),
(10, 3, 'bill_payment_completed', 'App\\Models\\UtilityBill', 2, '{\"status\":\"unpaid\"}', '{\"status\":\"paid\",\"amount\":845000,\"biller_name\":\"K-Electric\",\"consumer_number\":\"KE-1002\",\"transaction_id\":6}', '127.0.0.1', '2026-12-01 11:34:39'),
(11, 3, 'money_request_created', 'App\\Models\\MoneyRequest', 1, NULL, '{\"payer_user_id\":4,\"amount\":20000,\"note\":\"PLease\",\"expires_at\":\"2026-12-03T16:35:16+00:00\"}', '127.0.0.1', '2026-12-01 11:35:16'),
(12, 4, 'user_logged_in', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-01 11:35:30'),
(13, 4, 'p2p_transfer_completed', 'App\\Models\\Transaction', 7, NULL, '{\"amount\":20000,\"fee\":300,\"total_debit\":20300,\"recipient_id\":3,\"flagged_for_review\":false}', '127.0.0.1', '2026-12-01 11:35:46'),
(14, 4, 'money_request_accepted', 'App\\Models\\MoneyRequest', 1, '{\"status\":\"pending\"}', '{\"status\":\"accepted\",\"transaction_id\":7,\"amount\":20000}', '127.0.0.1', '2026-12-01 11:35:46'),
(15, 3, 'money_request_created', 'App\\Models\\MoneyRequest', 2, NULL, '{\"payer_user_id\":4,\"amount\":2200,\"note\":\"323\",\"expires_at\":\"2026-12-03T16:36:06+00:00\"}', '127.0.0.1', '2026-12-01 11:36:06'),
(16, 4, 'money_request_rejected', 'App\\Models\\MoneyRequest', 2, '{\"status\":\"pending\"}', '{\"status\":\"rejected\"}', '127.0.0.1', '2026-12-01 11:36:19'),
(17, 3, 'user_logged_out', 'App\\Models\\User', 3, NULL, NULL, '127.0.0.1', '2026-12-01 11:37:01'),
(18, 1, 'user_logged_in', 'App\\Models\\User', 1, NULL, NULL, '127.0.0.1', '2026-12-01 11:37:26'),
(19, 1, 'system_settings_updated', 'App\\Models\\SystemSetting', NULL, '{\"fee_percentage\":\"1.5\"}', '{\"fee_percentage\":\"1\"}', '127.0.0.1', '2026-12-01 11:38:11'),
(20, 1, 'transaction_reversed', 'App\\Models\\Transaction', 7, '{\"status\":\"completed\"}', '{\"status\":\"reversed\",\"reversal_transaction_id\":8,\"reversal_reference_id\":\"4b89ffc8-aef0-451c-b075-85f61a157a74\",\"amount\":20000,\"fee\":300,\"reason\":\"Dispute resolved\"}', '127.0.0.1', '2026-12-01 11:38:53'),
(21, 4, 'user_logged_out', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-01 11:39:38'),
(22, 3, 'user_logged_in', 'App\\Models\\User', 3, NULL, NULL, '127.0.0.1', '2026-12-01 11:39:49'),
(23, 3, 'p2p_transfer_completed', 'App\\Models\\Transaction', 9, NULL, '{\"amount\":201900,\"fee\":2019,\"total_debit\":203919,\"recipient_id\":4,\"flagged_for_review\":false}', '127.0.0.1', '2026-12-01 11:45:14'),
(24, 3, 'money_request_created', 'App\\Models\\MoneyRequest', 3, NULL, '{\"payer_user_id\":4,\"amount\":20000,\"note\":null,\"expires_at\":\"2026-12-03T16:45:31+00:00\"}', '127.0.0.1', '2026-12-01 11:45:31'),
(25, 4, 'user_logged_in', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-01 11:46:10'),
(26, 4, 'p2p_transfer_completed', 'App\\Models\\Transaction', 10, NULL, '{\"amount\":20000,\"fee\":200,\"total_debit\":20200,\"recipient_id\":3,\"flagged_for_review\":false}', '127.0.0.1', '2026-12-01 11:46:24'),
(27, 4, 'money_request_accepted', 'App\\Models\\MoneyRequest', 3, '{\"status\":\"pending\"}', '{\"status\":\"accepted\",\"transaction_id\":10,\"amount\":20000}', '127.0.0.1', '2026-12-01 11:46:24'),
(28, 1, 'transaction_reversed', 'App\\Models\\Transaction', 10, '{\"status\":\"completed\"}', '{\"status\":\"reversed\",\"reversal_transaction_id\":11,\"reversal_reference_id\":\"3bf21916-2935-4d18-80e9-4f68c59567cc\",\"amount\":20000,\"fee\":200,\"reason\":\"Dispute resolved\"}', '127.0.0.1', '2026-12-01 11:46:50'),
(29, 3, 'money_request_created', 'App\\Models\\MoneyRequest', 4, NULL, '{\"payer_user_id\":4,\"amount\":22200,\"note\":null,\"expires_at\":\"2026-12-03T16:47:10+00:00\"}', '127.0.0.1', '2026-12-01 11:47:10'),
(30, 4, 'p2p_transfer_completed', 'App\\Models\\Transaction', 12, NULL, '{\"amount\":22200,\"fee\":222,\"total_debit\":22422,\"recipient_id\":3,\"flagged_for_review\":false}', '127.0.0.1', '2026-12-01 11:47:24'),
(31, 4, 'money_request_accepted', 'App\\Models\\MoneyRequest', 4, '{\"status\":\"pending\"}', '{\"status\":\"accepted\",\"transaction_id\":12,\"amount\":22200}', '127.0.0.1', '2026-12-01 11:47:24'),
(32, 3, 'p2p_transfer_completed', 'App\\Models\\Transaction', 13, NULL, '{\"amount\":22900,\"fee\":229,\"total_debit\":23129,\"recipient_id\":4,\"flagged_for_review\":false}', '127.0.0.1', '2026-12-01 11:47:54'),
(33, 1, 'transaction_reversed', 'App\\Models\\Transaction', 13, '{\"status\":\"completed\"}', '{\"status\":\"reversed\",\"reversal_transaction_id\":14,\"reversal_reference_id\":\"5ae66524-954f-45dd-baed-1f8e7bc62f7d\",\"amount\":22900,\"fee\":229,\"reason\":\"Dispute resolved\"}', '127.0.0.1', '2026-12-01 11:48:05'),
(34, 3, 'p2p_transfer_completed', 'App\\Models\\Transaction', 15, NULL, '{\"amount\":22900,\"fee\":229,\"total_debit\":23129,\"recipient_id\":4,\"flagged_for_review\":false}', '127.0.0.1', '2026-12-01 11:48:56'),
(35, 1, 'wallet_frozen', 'App\\Models\\Wallet', 8, '{\"status\":\"active\"}', '{\"status\":\"frozen\",\"reason\":\"suspected of fraud\",\"wallet_code\":\"PP-98E61B0C\",\"user_id\":3}', '127.0.0.1', '2026-12-01 11:51:10'),
(36, 3, 'money_request_created', 'App\\Models\\MoneyRequest', 5, NULL, '{\"payer_user_id\":4,\"amount\":11200,\"note\":null,\"expires_at\":\"2026-12-03T16:52:57+00:00\"}', '127.0.0.1', '2026-12-01 11:52:57'),
(37, 4, 'user_logged_out', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-01 11:55:11'),
(38, 2, 'user_logged_in', 'App\\Models\\User', 2, NULL, NULL, '127.0.0.1', '2026-12-01 11:55:18'),
(39, 2, 'bill_payment_completed', 'App\\Models\\UtilityBill', 1, '{\"status\":\"unpaid\"}', '{\"status\":\"paid\",\"amount\":1250000,\"biller_name\":\"K-Electric\",\"consumer_number\":\"KE-1001\",\"transaction_id\":21}', '127.0.0.1', '2026-12-01 11:56:22'),
(40, 4, 'user_logged_in', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-02 16:21:58'),
(41, 4, 'bill_payment_completed', 'App\\Models\\UtilityBill', 4, '{\"status\":\"unpaid\"}', '{\"status\":\"paid\",\"amount\":495000,\"biller_name\":\"SSGC\",\"consumer_number\":\"SSGC-2002\",\"transaction_id\":22}', '127.0.0.1', '2026-12-02 16:34:23'),
(42, 4, 'user_logged_out', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-02 18:01:42'),
(43, 4, 'password_reset_requested', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-02 18:02:17'),
(44, 1, 'user_logged_out', 'App\\Models\\User', 1, NULL, NULL, '127.0.0.1', '2026-12-04 13:47:15'),
(45, 5, 'user_registered', 'App\\Models\\User', 5, NULL, '{\"name\":\"Danial Arif\",\"email\":\"daniyalarif2004+1@gmail.com\",\"role\":\"user\"}', '127.0.0.1', '2026-12-04 13:48:46'),
(46, 5, 'email_verified', 'App\\Models\\User', 5, NULL, NULL, '127.0.0.1', '2026-12-04 13:49:30'),
(47, 5, 'user_logged_out', 'App\\Models\\User', 5, NULL, NULL, '127.0.0.1', '2026-12-04 17:45:44'),
(48, 6, 'user_registered', 'App\\Models\\User', 6, NULL, '{\"name\":\"Danial Arif\",\"email\":\"sharfanaz11@gmail.com\",\"role\":\"user\"}', '127.0.0.1', '2026-12-04 17:47:43'),
(49, 6, 'user_logged_in', 'App\\Models\\User', 6, NULL, NULL, '127.0.0.1', '2026-12-04 17:47:59'),
(50, 6, 'email_verified', 'App\\Models\\User', 6, NULL, NULL, '127.0.0.1', '2026-12-04 18:06:45'),
(51, 4, 'user_logged_in', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-04 18:08:51'),
(52, 4, 'p2p_transfer_completed', 'App\\Models\\Transaction', 25, NULL, '{\"amount\":50000,\"fee\":500,\"total_debit\":50500,\"recipient_id\":6,\"flagged_for_review\":false}', '127.0.0.1', '2026-12-04 18:11:32'),
(53, 4, 'deposit_completed', 'App\\Models\\Transaction', 26, NULL, '{\"amount\":392000,\"gateway_reference\":\"SBX-DEP-T8O0HJDQSONB\",\"wallet_id\":9}', '127.0.0.1', '2026-12-04 18:16:35'),
(54, 4, 'user_logged_out', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-04 18:17:17'),
(55, 4, 'password_reset_requested', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-04 18:17:39'),
(56, 4, 'user_logged_in', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-04 18:19:23'),
(57, 4, 'user_logged_out', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-04 18:22:07'),
(58, 6, 'user_logged_in', 'App\\Models\\User', 6, NULL, NULL, '127.0.0.1', '2026-12-04 18:22:13'),
(59, 6, 'deposit_completed', 'App\\Models\\Transaction', 27, NULL, '{\"amount\":10000000,\"gateway_reference\":\"SBX-DEP-BBBBRR6SFK64\",\"wallet_id\":11}', '127.0.0.1', '2026-12-04 18:22:23'),
(60, 6, 'money_request_created', 'App\\Models\\MoneyRequest', 6, NULL, '{\"payer_user_id\":4,\"amount\":200000,\"note\":null,\"expires_at\":\"2026-12-06T23:23:25+00:00\"}', '127.0.0.1', '2026-12-04 18:23:25'),
(61, 6, 'user_logged_out', 'App\\Models\\User', 6, NULL, NULL, '127.0.0.1', '2026-12-04 18:23:38'),
(62, 4, 'user_logged_in', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-04 18:23:45'),
(63, 4, 'deposit_completed', 'App\\Models\\Transaction', 28, NULL, '{\"amount\":1483200,\"gateway_reference\":\"SBX-DEP-KUN7UBPJ46ZY\",\"wallet_id\":9}', '127.0.0.1', '2026-12-04 18:25:22'),
(64, 4, 'user_logged_out', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-04 18:25:43'),
(65, 1, 'user_logged_in', 'App\\Models\\User', 1, NULL, NULL, '127.0.0.1', '2026-12-04 18:26:22'),
(66, 1, 'transaction_reversed', 'App\\Models\\Transaction', 22, '{\"status\":\"completed\"}', '{\"status\":\"reversed\",\"reversal_transaction_id\":29,\"reversal_reference_id\":\"7ce8a1b7-db1b-43d5-9945-f330e65c5726\",\"amount\":495000,\"fee\":0,\"reason\":\"Dispute resolved\"}', '127.0.0.1', '2026-12-04 18:27:53'),
(67, 1, 'user_logged_out', 'App\\Models\\User', 1, NULL, NULL, '127.0.0.1', '2026-12-06 10:47:32'),
(68, 4, 'user_logged_in', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-06 10:47:40'),
(69, 1, 'user_logged_in', 'App\\Models\\User', 1, NULL, NULL, '127.0.0.1', '2026-12-12 10:58:44'),
(70, 1, 'user_logged_out', 'App\\Models\\User', 1, NULL, NULL, '127.0.0.1', '2026-12-12 11:00:37'),
(71, 4, 'user_logged_in', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-12 11:00:42'),
(72, 4, 'deposit_completed', 'App\\Models\\Transaction', 31, NULL, '{\"amount\":100000,\"gateway_reference\":\"SBX-DEP-DL9UD8MB7KUQ\",\"wallet_id\":9}', '127.0.0.1', '2026-12-13 09:19:45'),
(73, 4, 'bill_payment_completed', 'App\\Models\\UtilityBill', 5, '{\"status\":\"unpaid\"}', '{\"status\":\"paid\",\"amount\":550000,\"biller_name\":\"PTCL\",\"consumer_number\":\"PTCL-3001\",\"transaction_id\":32}', '127.0.0.1', '2026-12-13 09:20:04'),
(74, 4, 'money_request_created', 'App\\Models\\MoneyRequest', 7, NULL, '{\"payer_user_id\":6,\"amount\":2222200,\"note\":null,\"expires_at\":\"2026-12-15T14:20:26+00:00\"}', '127.0.0.1', '2026-12-13 09:20:26'),
(75, 4, 'user_logged_out', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-13 09:20:39'),
(76, 1, 'user_logged_in', 'App\\Models\\User', 1, NULL, NULL, '127.0.0.1', '2026-12-13 09:20:46'),
(77, 1, 'user_logged_out', 'App\\Models\\User', 1, NULL, NULL, '127.0.0.1', '2026-12-13 09:35:16'),
(78, 4, 'user_logged_in', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-13 09:35:27'),
(79, 4, 'p2p_transfer_completed', 'App\\Models\\Transaction', 33, NULL, '{\"amount\":14000,\"fee\":140,\"total_debit\":14140,\"recipient_id\":6,\"flagged_for_review\":false}', '127.0.0.1', '2026-12-13 09:35:40'),
(80, 4, 'deposit_completed', 'App\\Models\\Transaction', 34, NULL, '{\"amount\":1000000,\"gateway_reference\":\"SBX-DEP-L786P8UJTCGF\",\"wallet_id\":9}', '127.0.0.1', '2026-12-13 09:35:50'),
(81, 4, 'bill_payment_completed', 'App\\Models\\UtilityBill', 3, '{\"status\":\"unpaid\"}', '{\"status\":\"paid\",\"amount\":320000,\"biller_name\":\"SSGC\",\"consumer_number\":\"SSGC-2001\",\"transaction_id\":35}', '127.0.0.1', '2026-12-13 09:36:25'),
(82, 4, 'mpin_updated', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-13 09:36:41'),
(83, 4, 'user_logged_out', 'App\\Models\\User', 4, NULL, NULL, '127.0.0.1', '2026-12-13 09:36:46'),
(84, 6, 'user_logged_in', 'App\\Models\\User', 6, NULL, NULL, '127.0.0.1', '2026-12-13 09:36:52'),
(85, 6, 'mpin_updated', 'App\\Models\\User', 6, NULL, NULL, '127.0.0.1', '2026-12-13 09:37:16'),
(86, 6, 'p2p_transfer_completed', 'App\\Models\\Transaction', 36, NULL, '{\"amount\":250000,\"fee\":2500,\"total_debit\":252500,\"recipient_id\":4,\"flagged_for_review\":false}', '127.0.0.1', '2026-12-13 09:37:29'),
(87, 6, 'p2p_transfer_completed', 'App\\Models\\Transaction', 37, NULL, '{\"amount\":2222200,\"fee\":22222,\"total_debit\":2244422,\"recipient_id\":4,\"flagged_for_review\":false}', '127.0.0.1', '2026-12-13 09:37:38'),
(88, 6, 'money_request_accepted', 'App\\Models\\MoneyRequest', 7, '{\"status\":\"pending\"}', '{\"status\":\"accepted\",\"transaction_id\":37,\"amount\":2222200}', '127.0.0.1', '2026-12-13 09:37:38'),
(89, 6, 'user_logged_out', 'App\\Models\\User', 6, NULL, NULL, '127.0.0.1', '2026-12-13 09:37:57');

-- --------------------------------------------------------

--
-- Table structure for table `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `failed_jobs`
--

CREATE TABLE `failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `idempotency_keys`
--

CREATE TABLE `idempotency_keys` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `idempotency_key` char(36) NOT NULL,
  `endpoint` varchar(255) NOT NULL,
  `request_hash` varchar(64) NOT NULL,
  `response_status` smallint(5) UNSIGNED NOT NULL,
  `response_body` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`response_body`)),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `idempotency_keys`
--

INSERT INTO `idempotency_keys` (`id`, `user_id`, `idempotency_key`, `endpoint`, `request_hash`, `response_status`, `response_body`, `created_at`) VALUES
(1, 4, '5c9a9633-c034-4db0-912f-aa7ecab4f9c1', 'api/deposits', '66a79889f6ee97bd8835a31d4ebbc0110b73172627bbc8fe84db1aec63eb07ba', 422, '{\"message\":\"Monthly incoming limit of PKR 400,000.00 exceeded. Your remaining monthly allowance is PKR 400,000.00.\",\"code\":\"MONTHLY_RECEIVE_LIMIT_EXCEEDED\"}', '2026-12-01 11:30:46'),
(2, 4, '528472dc-ebd1-4a04-adff-55565c8a612d', 'api/deposits', 'f9101d49bffb5b6fce0ca99bab71b25897e1ecfb465e2b008ca1d46a6a287e3f', 201, '{\"message\":\"Deposit completed successfully.\",\"transaction\":{\"id\":4,\"reference_id\":\"75b34e0a-865e-4def-8679-e1b1338daeb0\",\"type\":\"deposit\",\"direction\":\"deposit\",\"counterparty\":\"Bank Card Deposit\",\"amount\":400000,\"formatted_amount\":\"4,000.00\",\"fee\":0,\"formatted_fee\":\"0.00\",\"status\":\"completed\",\"description\":\"Deposit via Card **** 4242\",\"metadata\":{\"card_last4\":\"4242\",\"gateway\":\"SandboxGateway\",\"gateway_reference\":\"SBX-DEP-FSFM0THFDM9U\",\"raw_gateway_payload\":{\"card_last4\":\"4242\",\"amount_minor\":400000,\"auth_code\":\"AUTH_569894\",\"network\":\"VISA\"}},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":400000,\"formatted_balance_after\":\"4,000.00\",\"created_at\":\"2026-12-01T16:30:54+00:00\"},\"wallet\":{\"id\":9,\"wallet_code\":\"PP-962D42C6\",\"name\":\"Danial Arif\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":400000,\"formatted_balance\":\"4,000.00\",\"currency\":\"PKR\",\"created_at\":\"2026-12-01T16:30:10.000000Z\"}}', '2026-12-01 11:30:54'),
(3, 4, '7be02684-5648-4814-846f-382de02458e3', 'api/transfers', '5a3c83877faf0dd5c7d1567c2cd32a24f99bf9acde1c521801b4ece15e229bb0', 201, '{\"message\":\"P2P transfer completed successfully.\",\"transaction\":{\"id\":5,\"reference_id\":\"34f08add-d0fc-4137-ba38-353a6e0db29c\",\"type\":\"p2p_transfer\",\"direction\":\"sent\",\"counterparty\":\"Bob Ahmed\",\"amount\":50000,\"formatted_amount\":\"500.00\",\"fee\":750,\"formatted_fee\":\"7.50\",\"status\":\"completed\",\"description\":\"P2P Transfer to Bob Ahmed\",\"metadata\":{\"sender_name\":\"Danial Arif\",\"sender_email\":\"daniyalarif2004@gmail.com\",\"sender_wallet_code\":\"PP-962D42C6\",\"recipient_id\":3,\"recipient_name\":\"Bob Ahmed\",\"recipient_email\":\"bob@paypen.test\",\"recipient_wallet_code\":\"PP-98E61B0C\",\"recipient_identifier\":\"bob@paypen.test\",\"note\":null,\"fee_percentage\":1.5},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":349250,\"formatted_balance_after\":\"3,492.50\",\"created_at\":\"2026-12-01T16:31:43+00:00\"},\"wallet\":{\"id\":9,\"wallet_code\":\"PP-962D42C6\",\"name\":\"Danial Arif\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":349250,\"formatted_balance\":\"3,492.50\",\"currency\":\"PKR\",\"created_at\":\"2026-12-01T16:30:10.000000Z\"}}', '2026-12-01 11:31:43'),
(4, 3, '3a72b39f-fe01-4bd5-a582-036c848e0a6b', 'api/bills/2/pay', '471ef262e9054a0caae66366cdf12dfe93673db4f48e34a130673ff0a5704e05', 422, '{\"message\":\"Incorrect MPIN. 4 attempt(s) remaining before account lockout.\",\"code\":\"INVALID_MPIN\"}', '2026-12-01 11:34:24'),
(5, 3, '9c4179b3-1ab4-439d-97a0-71c1e4f43371', 'api/bills/2/pay', '14c5b87dcef83d09f139dc8cf89d7f514de2b340e891a75be5583b9ce15a1d3f', 201, '{\"message\":\"Utility bill paid successfully.\",\"bill\":{\"id\":2,\"biller_wallet_id\":3,\"biller_name\":\"K-Electric\",\"biller_wallet_code\":\"PP-BILL-KE\",\"category\":\"electricity\",\"consumer_number\":\"KE-1002\",\"billing_month\":\"2026-11\",\"amount\":845000,\"formatted_amount\":\"8,450.00\",\"due_date\":\"2026-11-29\",\"status\":\"paid\",\"paid_by_user_id\":3,\"transaction_id\":6,\"paid_at\":\"2026-12-01T16:34:39+00:00\"},\"transaction\":{\"id\":6,\"reference_id\":\"e4be7c9b-4486-461a-86da-887bec4613ca\",\"type\":\"bill_payment\",\"direction\":\"sent\",\"counterparty\":\"K-Electric\",\"amount\":845000,\"formatted_amount\":\"8,450.00\",\"fee\":0,\"formatted_fee\":\"0.00\",\"status\":\"completed\",\"description\":\"Bill Payment: K-Electric (KE-1002)\",\"metadata\":{\"bill_id\":2,\"biller_name\":\"K-Electric\",\"biller_wallet_code\":\"PP-BILL-KE\",\"category\":\"electricity\",\"consumer_number\":\"KE-1002\",\"billing_month\":\"2026-11\",\"due_date\":\"2026-11-29\"},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":205000,\"formatted_balance_after\":\"2,050.00\",\"created_at\":\"2026-12-01T16:34:39+00:00\"},\"wallet\":{\"id\":8,\"wallet_code\":\"PP-98E61B0C\",\"name\":\"Bob Ahmed\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":205000,\"formatted_balance\":\"2,050.00\",\"currency\":\"PKR\",\"created_at\":\"2026-12-01T16:28:09.000000Z\"}}', '2026-12-01 11:34:39'),
(6, 4, 'c6e62668-e80d-447c-82f3-d1e5a0467234', 'api/money-requests/1/accept', '471ef262e9054a0caae66366cdf12dfe93673db4f48e34a130673ff0a5704e05', 200, '{\"message\":\"Money request accepted and funds transferred successfully.\",\"money_request\":{\"id\":1,\"requester_user_id\":3,\"payer_user_id\":4,\"requester\":{\"id\":3,\"name\":\"Bob Ahmed\",\"email\":\"bob@paypen.test\"},\"payer\":{\"id\":4,\"name\":\"Danial Arif\",\"email\":\"daniyalarif2004@gmail.com\"},\"amount\":20000,\"formatted_amount\":\"200.00\",\"note\":\"PLease\",\"status\":\"accepted\",\"expires_at\":\"2026-12-01T21:35:46+00:00\",\"transaction_id\":7,\"responded_at\":\"2026-12-01T16:35:46+00:00\",\"created_at\":\"2026-12-01T16:35:16+00:00\"},\"transaction\":{\"id\":7,\"reference_id\":\"8291ddd5-b387-4333-ae4c-786bfa350319\",\"type\":\"money_request\",\"direction\":\"sent\",\"counterparty\":\"Bob Ahmed\",\"amount\":20000,\"formatted_amount\":\"200.00\",\"fee\":300,\"formatted_fee\":\"3.00\",\"status\":\"completed\",\"description\":\"Money Request Payment to Bob Ahmed\",\"metadata\":{\"sender_name\":\"Danial Arif\",\"sender_email\":\"daniyalarif2004@gmail.com\",\"sender_wallet_code\":\"PP-962D42C6\",\"recipient_id\":3,\"recipient_name\":\"Bob Ahmed\",\"recipient_email\":\"bob@paypen.test\",\"recipient_wallet_code\":\"PP-98E61B0C\",\"recipient_identifier\":\"bob@paypen.test\",\"note\":\"PLease\",\"fee_percentage\":1.5},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":328950,\"formatted_balance_after\":\"3,289.50\",\"created_at\":\"2026-12-01T16:35:46+00:00\"},\"wallet\":{\"id\":9,\"wallet_code\":\"PP-962D42C6\",\"name\":\"Danial Arif\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":328950,\"formatted_balance\":\"3,289.50\",\"currency\":\"PKR\",\"created_at\":\"2026-12-01T16:30:10.000000Z\"}}', '2026-12-01 11:35:46'),
(7, 3, '18807b14-2b9f-4127-b455-3b4dc934d465', 'api/transfers', 'f955b122aec4d7a4c25d1cb56bd15be2b60c3839dd3ee135642b0cefef9aae35', 422, '{\"message\":\"Incorrect MPIN. 4 attempt(s) remaining before account lockout.\",\"code\":\"INVALID_MPIN\"}', '2026-12-01 11:41:19'),
(8, 3, '296ca34a-57e8-4891-a6f4-d99cfd29cbe9', 'api/transfers', 'fc620be4c53f50854f12ce29a40a0c826c4d63684276a6a795cd0a8e18b2e558', 201, '{\"message\":\"P2P transfer completed successfully.\",\"transaction\":{\"id\":9,\"reference_id\":\"56d82b15-6983-4d0c-b352-9890eccdbfb7\",\"type\":\"p2p_transfer\",\"direction\":\"sent\",\"counterparty\":\"Danial Arif\",\"amount\":201900,\"formatted_amount\":\"2,019.00\",\"fee\":2019,\"formatted_fee\":\"20.19\",\"status\":\"completed\",\"description\":\"P2P Transfer to Danial Arif\",\"metadata\":{\"sender_name\":\"Bob Ahmed\",\"sender_email\":\"bob@paypen.test\",\"sender_wallet_code\":\"PP-98E61B0C\",\"recipient_id\":4,\"recipient_name\":\"Danial Arif\",\"recipient_email\":\"daniyalarif2004@gmail.com\",\"recipient_wallet_code\":\"PP-962D42C6\",\"recipient_identifier\":\"daniyalarif2004@gmail.com\",\"note\":null,\"fee_percentage\":1},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":1081,\"formatted_balance_after\":\"10.81\",\"created_at\":\"2026-12-01T16:45:14+00:00\"},\"wallet\":{\"id\":8,\"wallet_code\":\"PP-98E61B0C\",\"name\":\"Bob Ahmed\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":1081,\"formatted_balance\":\"10.81\",\"currency\":\"PKR\",\"created_at\":\"2026-12-01T16:28:09.000000Z\"}}', '2026-12-01 11:45:14'),
(9, 4, '2a303521-21fc-49fc-8c27-1d8dcac20191', 'api/money-requests/3/accept', '471ef262e9054a0caae66366cdf12dfe93673db4f48e34a130673ff0a5704e05', 200, '{\"message\":\"Money request accepted and funds transferred successfully.\",\"money_request\":{\"id\":3,\"requester_user_id\":3,\"payer_user_id\":4,\"requester\":{\"id\":3,\"name\":\"Bob Ahmed\",\"email\":\"bob@paypen.test\"},\"payer\":{\"id\":4,\"name\":\"Danial Arif\",\"email\":\"daniyalarif2004@gmail.com\"},\"amount\":20000,\"formatted_amount\":\"200.00\",\"note\":null,\"status\":\"accepted\",\"expires_at\":\"2026-12-01T21:46:24+00:00\",\"transaction_id\":10,\"responded_at\":\"2026-12-01T16:46:24+00:00\",\"created_at\":\"2026-12-01T16:45:31+00:00\"},\"transaction\":{\"id\":10,\"reference_id\":\"1bd79c45-1313-413b-8626-75fa10cd71cc\",\"type\":\"money_request\",\"direction\":\"sent\",\"counterparty\":\"Bob Ahmed\",\"amount\":20000,\"formatted_amount\":\"200.00\",\"fee\":200,\"formatted_fee\":\"2.00\",\"status\":\"completed\",\"description\":\"Money Request Payment to Bob Ahmed\",\"metadata\":{\"sender_name\":\"Danial Arif\",\"sender_email\":\"daniyalarif2004@gmail.com\",\"sender_wallet_code\":\"PP-962D42C6\",\"recipient_id\":3,\"recipient_name\":\"Bob Ahmed\",\"recipient_email\":\"bob@paypen.test\",\"recipient_wallet_code\":\"PP-98E61B0C\",\"recipient_identifier\":\"bob@paypen.test\",\"note\":null,\"fee_percentage\":1},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":530950,\"formatted_balance_after\":\"5,309.50\",\"created_at\":\"2026-12-01T16:46:24+00:00\"},\"wallet\":{\"id\":9,\"wallet_code\":\"PP-962D42C6\",\"name\":\"Danial Arif\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":530950,\"formatted_balance\":\"5,309.50\",\"currency\":\"PKR\",\"created_at\":\"2026-12-01T16:30:10.000000Z\"}}', '2026-12-01 11:46:24'),
(10, 4, '5048db42-1525-4f83-bfa8-2dd8dbc2ced8', 'api/money-requests/4/accept', '471ef262e9054a0caae66366cdf12dfe93673db4f48e34a130673ff0a5704e05', 200, '{\"message\":\"Money request accepted and funds transferred successfully.\",\"money_request\":{\"id\":4,\"requester_user_id\":3,\"payer_user_id\":4,\"requester\":{\"id\":3,\"name\":\"Bob Ahmed\",\"email\":\"bob@paypen.test\"},\"payer\":{\"id\":4,\"name\":\"Danial Arif\",\"email\":\"daniyalarif2004@gmail.com\"},\"amount\":22200,\"formatted_amount\":\"222.00\",\"note\":null,\"status\":\"accepted\",\"expires_at\":\"2026-12-01T21:47:24+00:00\",\"transaction_id\":12,\"responded_at\":\"2026-12-01T16:47:24+00:00\",\"created_at\":\"2026-12-01T16:47:10+00:00\"},\"transaction\":{\"id\":12,\"reference_id\":\"63f00381-af22-453d-834f-24a20ebfc898\",\"type\":\"money_request\",\"direction\":\"sent\",\"counterparty\":\"Bob Ahmed\",\"amount\":22200,\"formatted_amount\":\"222.00\",\"fee\":222,\"formatted_fee\":\"2.22\",\"status\":\"completed\",\"description\":\"Money Request Payment to Bob Ahmed\",\"metadata\":{\"sender_name\":\"Danial Arif\",\"sender_email\":\"daniyalarif2004@gmail.com\",\"sender_wallet_code\":\"PP-962D42C6\",\"recipient_id\":3,\"recipient_name\":\"Bob Ahmed\",\"recipient_email\":\"bob@paypen.test\",\"recipient_wallet_code\":\"PP-98E61B0C\",\"recipient_identifier\":\"bob@paypen.test\",\"note\":null,\"fee_percentage\":1},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":528728,\"formatted_balance_after\":\"5,287.28\",\"created_at\":\"2026-12-01T16:47:24+00:00\"},\"wallet\":{\"id\":9,\"wallet_code\":\"PP-962D42C6\",\"name\":\"Danial Arif\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":528728,\"formatted_balance\":\"5,287.28\",\"currency\":\"PKR\",\"created_at\":\"2026-12-01T16:30:10.000000Z\"}}', '2026-12-01 11:47:24'),
(11, 3, '837165ec-2f54-41de-83fc-0e091b75f4fa', 'api/transfers', '6ba225e300bcbd5d8aaddd8d57db0dc74cfc0808d45a0cb848dfd7ef145ebb93', 201, '{\"message\":\"P2P transfer completed successfully.\",\"transaction\":{\"id\":13,\"reference_id\":\"4b13432a-7e41-4df1-a74e-3e067aee0606\",\"type\":\"p2p_transfer\",\"direction\":\"sent\",\"counterparty\":\"Danial Arif\",\"amount\":22900,\"formatted_amount\":\"229.00\",\"fee\":229,\"formatted_fee\":\"2.29\",\"status\":\"completed\",\"description\":\"P2P Transfer to Danial Arif\",\"metadata\":{\"sender_name\":\"Bob Ahmed\",\"sender_email\":\"bob@paypen.test\",\"sender_wallet_code\":\"PP-98E61B0C\",\"recipient_id\":4,\"recipient_name\":\"Danial Arif\",\"recipient_email\":\"daniyalarif2004@gmail.com\",\"recipient_wallet_code\":\"PP-962D42C6\",\"recipient_identifier\":\"daniyalarif2004@gmail.com\",\"note\":null,\"fee_percentage\":1},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":152,\"formatted_balance_after\":\"1.52\",\"created_at\":\"2026-12-01T16:47:54+00:00\"},\"wallet\":{\"id\":8,\"wallet_code\":\"PP-98E61B0C\",\"name\":\"Bob Ahmed\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":152,\"formatted_balance\":\"1.52\",\"currency\":\"PKR\",\"created_at\":\"2026-12-01T16:28:09.000000Z\"}}', '2026-12-01 11:47:54'),
(12, 3, '42696fde-851b-4ac8-9f0e-4cabcfa23d9c', 'api/transfers', '6ba225e300bcbd5d8aaddd8d57db0dc74cfc0808d45a0cb848dfd7ef145ebb93', 201, '{\"message\":\"P2P transfer completed successfully.\",\"transaction\":{\"id\":15,\"reference_id\":\"7d4c3e6a-569d-41af-b547-fb8f1dc789b9\",\"type\":\"p2p_transfer\",\"direction\":\"sent\",\"counterparty\":\"Danial Arif\",\"amount\":22900,\"formatted_amount\":\"229.00\",\"fee\":229,\"formatted_fee\":\"2.29\",\"status\":\"completed\",\"description\":\"P2P Transfer to Danial Arif\",\"metadata\":{\"sender_name\":\"Bob Ahmed\",\"sender_email\":\"bob@paypen.test\",\"sender_wallet_code\":\"PP-98E61B0C\",\"recipient_id\":4,\"recipient_name\":\"Danial Arif\",\"recipient_email\":\"daniyalarif2004@gmail.com\",\"recipient_wallet_code\":\"PP-962D42C6\",\"recipient_identifier\":\"daniyalarif2004@gmail.com\",\"note\":null,\"fee_percentage\":1},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":152,\"formatted_balance_after\":\"1.52\",\"created_at\":\"2026-12-01T16:48:56+00:00\"},\"wallet\":{\"id\":8,\"wallet_code\":\"PP-98E61B0C\",\"name\":\"Bob Ahmed\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":152,\"formatted_balance\":\"1.52\",\"currency\":\"PKR\",\"created_at\":\"2026-12-01T16:28:09.000000Z\"}}', '2026-12-01 11:48:56'),
(13, 3, 'dce1eca8-16d8-4a29-9545-fb7b6a2a4bf1', 'api/transfers', '4b0be78035960467ae8162162c87d25bc7c9bc680b471e9b0dbe007d2ba8c8bd', 403, '{\"message\":\"Your digital wallet is frozen. Transfers are disabled.\",\"code\":\"WALLET_FROZEN\"}', '2026-12-01 11:51:33'),
(14, 4, '281f8299-9cf8-432e-9076-a339a4f270c0', 'api/transfers', '5a3c83877faf0dd5c7d1567c2cd32a24f99bf9acde1c521801b4ece15e229bb0', 422, '{\"message\":\"Recipient wallet is not active or is temporarily frozen. (and 1 more error)\",\"errors\":{\"recipient\":[\"Recipient wallet is not active or is temporarily frozen.\"],\"recipient_email\":[\"Recipient wallet is not active or is temporarily frozen.\"]}}', '2026-12-01 11:51:58'),
(15, 3, '00e17588-0666-4aef-8a38-96ede757a675', 'api/transfers', '4b0be78035960467ae8162162c87d25bc7c9bc680b471e9b0dbe007d2ba8c8bd', 403, '{\"message\":\"Your digital wallet is frozen. Transfers are disabled.\",\"code\":\"WALLET_FROZEN\"}', '2026-12-01 11:52:27'),
(16, 3, '585afb17-97f8-45e2-8703-0048826d05f0', 'api/bills/1/pay', '14c5b87dcef83d09f139dc8cf89d7f514de2b340e891a75be5583b9ce15a1d3f', 403, '{\"message\":\"Your digital wallet is frozen. Bill payments are disabled.\",\"code\":\"WALLET_FROZEN\"}', '2026-12-01 11:52:46'),
(17, 4, '067a32d2-7b12-409c-8fe0-70c43386bfc2', 'api/money-requests/5/accept', '471ef262e9054a0caae66366cdf12dfe93673db4f48e34a130673ff0a5704e05', 422, '{\"message\":\"Recipient wallet is not active or is temporarily frozen. (and 1 more error)\",\"errors\":{\"recipient\":[\"Recipient wallet is not active or is temporarily frozen.\"],\"recipient_email\":[\"Recipient wallet is not active or is temporarily frozen.\"]}}', '2026-12-01 11:53:12'),
(18, 4, '0427064c-c5db-4da1-be60-537b80bf7efb', 'api/transfers', '68687bb5f8a6a80c353f064b2a166ab3499b04059b5064f101f28b67f9591f63', 422, '{\"message\":\"Incorrect MPIN. 4 attempt(s) remaining before account lockout.\",\"code\":\"INVALID_MPIN\"}', '2026-12-01 11:54:25'),
(19, 4, 'ab65804d-c1fb-4e65-9568-b85c8c2545a9', 'api/transfers', '13eb136506ca4e07bf06830764da7946b2d0da93a24f85a3b1e01e2cdfb3d899', 422, '{\"message\":\"Recipient wallet is not active or is temporarily frozen. (and 1 more error)\",\"errors\":{\"recipient\":[\"Recipient wallet is not active or is temporarily frozen.\"],\"recipient_email\":[\"Recipient wallet is not active or is temporarily frozen.\"]}}', '2026-12-01 11:54:32'),
(20, 2, '8848c062-1f67-480f-a5f1-11306ae814e1', 'api/deposits', '9f59fad7f67f6d0bf714f78cb4d79e666e38bf02c4bc453cbaf58123ed57d5c0', 422, '{\"message\":\"Monthly incoming limit of PKR 400,000.00 exceeded. Your remaining monthly allowance is PKR 375,000.00.\",\"code\":\"MONTHLY_RECEIVE_LIMIT_EXCEEDED\"}', '2026-12-01 11:55:47'),
(21, 2, 'ca3fd180-e2dc-41dc-a9a0-cdf684a233c7', 'api/bills/1/pay', '14c5b87dcef83d09f139dc8cf89d7f514de2b340e891a75be5583b9ce15a1d3f', 422, '{\"message\":\"Incorrect MPIN. 4 attempt(s) remaining before account lockout.\",\"code\":\"INVALID_MPIN\"}', '2026-12-01 11:56:18'),
(22, 2, 'afd50bb1-ec75-4fe5-b737-dcce201ce950', 'api/bills/1/pay', '471ef262e9054a0caae66366cdf12dfe93673db4f48e34a130673ff0a5704e05', 201, '{\"message\":\"Utility bill paid successfully.\",\"bill\":{\"id\":1,\"biller_wallet_id\":3,\"biller_name\":\"K-Electric\",\"biller_wallet_code\":\"PP-BILL-KE\",\"category\":\"electricity\",\"consumer_number\":\"KE-1001\",\"billing_month\":\"2026-11\",\"amount\":1250000,\"formatted_amount\":\"12,500.00\",\"due_date\":\"2026-11-28\",\"status\":\"paid\",\"paid_by_user_id\":2,\"transaction_id\":21,\"paid_at\":\"2026-12-01T16:56:22+00:00\"},\"transaction\":{\"id\":21,\"reference_id\":\"777ef050-999b-46df-a9ba-70262c012c90\",\"type\":\"bill_payment\",\"direction\":\"sent\",\"counterparty\":\"K-Electric\",\"amount\":1250000,\"formatted_amount\":\"12,500.00\",\"fee\":0,\"formatted_fee\":\"0.00\",\"status\":\"completed\",\"description\":\"Bill Payment: K-Electric (KE-1001)\",\"metadata\":{\"bill_id\":1,\"biller_name\":\"K-Electric\",\"biller_wallet_code\":\"PP-BILL-KE\",\"category\":\"electricity\",\"consumer_number\":\"KE-1001\",\"billing_month\":\"2026-11\",\"due_date\":\"2026-11-28\"},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":1250000,\"formatted_balance_after\":\"12,500.00\",\"created_at\":\"2026-12-01T16:56:22+00:00\"},\"wallet\":{\"id\":7,\"wallet_code\":\"PP-1D86122F\",\"name\":\"Alice Khan\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":1250000,\"formatted_balance\":\"12,500.00\",\"currency\":\"PKR\",\"created_at\":\"2026-12-01T16:28:08.000000Z\"}}', '2026-12-01 11:56:22'),
(23, 4, '3019178d-4d74-4003-a3b2-ab925f28927d', 'api/money-requests/5/accept', '471ef262e9054a0caae66366cdf12dfe93673db4f48e34a130673ff0a5704e05', 422, '{\"message\":\"Recipient wallet is not active or is temporarily frozen. (and 1 more error)\",\"errors\":{\"recipient\":[\"Recipient wallet is not active or is temporarily frozen.\"],\"recipient_email\":[\"Recipient wallet is not active or is temporarily frozen.\"]}}', '2026-12-02 16:22:07'),
(24, 4, '0da7ed58-6680-4e35-b60c-cb5bfbd9d289', 'api/money-requests/5/accept', '471ef262e9054a0caae66366cdf12dfe93673db4f48e34a130673ff0a5704e05', 422, '{\"message\":\"Recipient wallet is not active or is temporarily frozen.\",\"errors\":{\"recipient\":[\"Recipient wallet is not active or is temporarily frozen.\"]}}', '2026-12-02 16:28:46'),
(25, 4, 'c8d1388c-a318-46c8-b9e0-e6b0b8b8d369', 'api/money-requests/5/accept', '471ef262e9054a0caae66366cdf12dfe93673db4f48e34a130673ff0a5704e05', 422, '{\"message\":\"Recipient wallet is not active or is temporarily frozen.\",\"errors\":{\"recipient\":[\"Recipient wallet is not active or is temporarily frozen.\"]}}', '2026-12-02 16:28:48'),
(26, 4, '6933f42d-7aa8-46e9-b5b7-87d86bceac88', 'api/bills/4/pay', '471ef262e9054a0caae66366cdf12dfe93673db4f48e34a130673ff0a5704e05', 201, '{\"message\":\"Utility bill paid successfully.\",\"bill\":{\"id\":4,\"biller_wallet_id\":4,\"biller_name\":\"SSGC\",\"biller_wallet_code\":\"PP-BILL-SSGC\",\"category\":\"gas\",\"consumer_number\":\"SSGC-2002\",\"billing_month\":\"2026-11\",\"amount\":495000,\"formatted_amount\":\"4,950.00\",\"due_date\":\"2026-11-27\",\"status\":\"paid\",\"paid_by_user_id\":4,\"transaction_id\":22,\"paid_at\":\"2026-12-02T21:34:23+00:00\"},\"transaction\":{\"id\":22,\"reference_id\":\"23653c6a-efa0-4352-a9ad-b68bbf535abf\",\"type\":\"bill_payment\",\"direction\":\"sent\",\"counterparty\":\"SSGC\",\"amount\":495000,\"formatted_amount\":\"4,950.00\",\"fee\":0,\"formatted_fee\":\"0.00\",\"status\":\"completed\",\"description\":\"Bill Payment: SSGC (SSGC-2002)\",\"metadata\":{\"bill_id\":4,\"biller_name\":\"SSGC\",\"biller_wallet_code\":\"PP-BILL-SSGC\",\"category\":\"gas\",\"consumer_number\":\"SSGC-2002\",\"billing_month\":\"2026-11\",\"due_date\":\"2026-11-27\"},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":56628,\"formatted_balance_after\":\"566.28\",\"created_at\":\"2026-12-02T21:34:23+00:00\"},\"wallet\":{\"id\":9,\"wallet_code\":\"PP-962D42C6\",\"name\":\"Danial Arif\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":56628,\"formatted_balance\":\"566.28\",\"currency\":\"PKR\",\"created_at\":\"2026-12-01T16:30:10.000000Z\"}}', '2026-12-02 16:34:23'),
(27, 4, '13105dfb-90c6-4f45-95a7-00a1b56eadac', 'api/deposits', 'b62a88d59553dc1421feb8fc7c73ff49e8f6dc231bba6b18f118392bf2bfcb57', 422, '{\"message\":\"Payment card declined: Insufficient card funds.\",\"code\":\"INSUFFICIENT_CARD_FUNDS\"}', '2026-12-04 18:09:14'),
(28, 4, '925245e5-658c-4642-a2c8-3dd921490b47', 'api/deposits', 'b62a88d59553dc1421feb8fc7c73ff49e8f6dc231bba6b18f118392bf2bfcb57', 422, '{\"message\":\"Payment card declined: Insufficient card funds.\",\"code\":\"INSUFFICIENT_CARD_FUNDS\"}', '2026-12-04 18:09:25'),
(29, 4, '696bd22d-3c1f-4d83-9f60-25f48ccedaa9', 'api/transfers', '2759788ea4ab22e756a755d2c5fa7d673e4e4f534a076f8c677cb8c84845ba99', 201, '{\"message\":\"P2P transfer completed successfully.\",\"transaction\":{\"id\":25,\"reference_id\":\"61961a24-e6d3-4d07-a08b-52de31a8927e\",\"type\":\"p2p_transfer\",\"direction\":\"sent\",\"counterparty\":\"Danial Arif\",\"amount\":50000,\"formatted_amount\":\"500.00\",\"fee\":500,\"formatted_fee\":\"5.00\",\"status\":\"completed\",\"description\":\"P2P Transfer to Danial Arif\",\"metadata\":{\"sender_name\":\"Danial Arif\",\"sender_email\":\"daniyalarif2004@gmail.com\",\"sender_wallet_code\":\"PP-962D42C6\",\"recipient_id\":6,\"recipient_name\":\"Danial Arif\",\"recipient_email\":\"sharfanaz11@gmail.com\",\"recipient_wallet_code\":\"PP-6118A60E\",\"recipient_identifier\":\"sharfanaz11@gmail.com\",\"note\":null,\"fee_percentage\":1},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":6128,\"formatted_balance_after\":\"61.28\",\"created_at\":\"2026-12-04T23:11:32+00:00\"},\"wallet\":{\"id\":9,\"wallet_code\":\"PP-962D42C6\",\"name\":\"Danial Arif\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":6128,\"formatted_balance\":\"61.28\",\"currency\":\"PKR\",\"created_at\":\"2026-12-01T16:30:10.000000Z\"}}', '2026-12-04 18:11:32'),
(30, 4, '3ad23d23-c9c2-4587-9707-3c5c9e6da52e', 'api/deposits', '47f0f48cf5ed4aaa5006584af2566640449734076fce2a0d18f17fbad7940ee3', 201, '{\"message\":\"Deposit completed successfully.\",\"transaction\":{\"id\":26,\"reference_id\":\"8fac5de2-93c3-4c4e-be30-ab8a2b484628\",\"type\":\"deposit\",\"direction\":\"deposit\",\"counterparty\":\"Bank Card Deposit\",\"amount\":392000,\"formatted_amount\":\"3,920.00\",\"fee\":0,\"formatted_fee\":\"0.00\",\"status\":\"completed\",\"description\":\"Deposit via Card **** 4242\",\"metadata\":{\"card_last4\":\"4242\",\"gateway\":\"SandboxGateway\",\"gateway_reference\":\"SBX-DEP-T8O0HJDQSONB\",\"raw_gateway_payload\":{\"card_last4\":\"4242\",\"amount_minor\":392000,\"auth_code\":\"AUTH_952337\",\"network\":\"VISA\"}},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":398128,\"formatted_balance_after\":\"3,981.28\",\"created_at\":\"2026-12-04T23:16:35+00:00\"},\"wallet\":{\"id\":9,\"wallet_code\":\"PP-962D42C6\",\"name\":\"Danial Arif\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":398128,\"formatted_balance\":\"3,981.28\",\"currency\":\"PKR\",\"created_at\":\"2026-12-01T16:30:10.000000Z\"}}', '2026-12-04 18:16:35'),
(31, 6, '2065429c-4f1f-4067-87ba-b8b2cc5e9ff5', 'api/deposits', '43c328f89541038522a0f494c144a3b8430122b1d8d1b53554088815a0676f3d', 201, '{\"message\":\"Deposit completed successfully.\",\"transaction\":{\"id\":27,\"reference_id\":\"790deda1-d308-4807-8439-099200baedfd\",\"type\":\"deposit\",\"direction\":\"deposit\",\"counterparty\":\"Bank Card Deposit\",\"amount\":10000000,\"formatted_amount\":\"100,000.00\",\"fee\":0,\"formatted_fee\":\"0.00\",\"status\":\"completed\",\"description\":\"Deposit via Card **** 4242\",\"metadata\":{\"card_last4\":\"4242\",\"gateway\":\"SandboxGateway\",\"gateway_reference\":\"SBX-DEP-BBBBRR6SFK64\",\"raw_gateway_payload\":{\"card_last4\":\"4242\",\"amount_minor\":10000000,\"auth_code\":\"AUTH_536756\",\"network\":\"VISA\"}},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":10050000,\"formatted_balance_after\":\"100,500.00\",\"created_at\":\"2026-12-04T23:22:23+00:00\"},\"wallet\":{\"id\":11,\"wallet_code\":\"PP-6118A60E\",\"name\":\"Danial Arif\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":10050000,\"formatted_balance\":\"100,500.00\",\"currency\":\"PKR\",\"created_at\":\"2026-12-04T22:47:39.000000Z\"}}', '2026-12-04 18:22:23'),
(32, 4, '38e42d2a-3e10-4e4f-9196-07b97271c273', 'api/deposits', '83bb9343567d37a651569e2017285b19db756b90a55715386a856c265da8eea1', 201, '{\"message\":\"Deposit completed successfully.\",\"transaction\":{\"id\":28,\"reference_id\":\"60b89de6-a6f7-4f6d-8cb7-464ca48f62a0\",\"type\":\"deposit\",\"direction\":\"deposit\",\"counterparty\":\"Bank Card Deposit\",\"amount\":1483200,\"formatted_amount\":\"14,832.00\",\"fee\":0,\"formatted_fee\":\"0.00\",\"status\":\"completed\",\"description\":\"Deposit via Card **** 4242\",\"metadata\":{\"card_last4\":\"4242\",\"gateway\":\"SandboxGateway\",\"gateway_reference\":\"SBX-DEP-KUN7UBPJ46ZY\",\"raw_gateway_payload\":{\"card_last4\":\"4242\",\"amount_minor\":1483200,\"auth_code\":\"AUTH_116632\",\"network\":\"VISA\"}},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":1881328,\"formatted_balance_after\":\"18,813.28\",\"created_at\":\"2026-12-04T23:25:22+00:00\"},\"wallet\":{\"id\":9,\"wallet_code\":\"PP-962D42C6\",\"name\":\"Danial Arif\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":1881328,\"formatted_balance\":\"18,813.28\",\"currency\":\"PKR\",\"created_at\":\"2026-12-01T16:30:10.000000Z\"}}', '2026-12-04 18:25:22'),
(33, 4, '01616ad0-d8d8-4239-b018-9f0b1b68c23e', 'api/deposits', 'b62a88d59553dc1421feb8fc7c73ff49e8f6dc231bba6b18f118392bf2bfcb57', 422, '{\"message\":\"Payment card declined: Insufficient card funds.\",\"code\":\"INSUFFICIENT_CARD_FUNDS\"}', '2026-12-13 09:19:41'),
(34, 4, '70b9713d-0e5f-48c6-b787-ce04f739a3fb', 'api/deposits', 'ca6f61f206948cc9ddb491d6082d82444b022fc90ae09543527fa21f86dbf111', 201, '{\"message\":\"Deposit completed successfully.\",\"transaction\":{\"id\":31,\"reference_id\":\"f50d4944-fdcb-4a90-9ec7-7efb15883792\",\"type\":\"deposit\",\"direction\":\"deposit\",\"counterparty\":\"Bank Card Deposit\",\"amount\":100000,\"formatted_amount\":\"1,000.00\",\"fee\":0,\"formatted_fee\":\"0.00\",\"status\":\"completed\",\"description\":\"Deposit via Card **** 4242\",\"metadata\":{\"card_last4\":\"4242\",\"gateway\":\"SandboxGateway\",\"gateway_reference\":\"SBX-DEP-DL9UD8MB7KUQ\",\"raw_gateway_payload\":{\"card_last4\":\"4242\",\"amount_minor\":100000,\"auth_code\":\"AUTH_510678\",\"network\":\"VISA\"}},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":2476328,\"formatted_balance_after\":\"24,763.28\",\"created_at\":\"2026-12-13T14:19:45+00:00\"},\"wallet\":{\"id\":9,\"wallet_code\":\"PP-962D42C6\",\"name\":\"Danial Arif\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":2476328,\"formatted_balance\":\"24,763.28\",\"currency\":\"PKR\",\"created_at\":\"2026-12-01T16:30:10.000000Z\"}}', '2026-12-13 09:19:45'),
(35, 4, 'c2f8b624-9a75-4c02-8407-b2c36c3a3dd8', 'api/bills/5/pay', '471ef262e9054a0caae66366cdf12dfe93673db4f48e34a130673ff0a5704e05', 201, '{\"message\":\"Utility bill paid successfully.\",\"bill\":{\"id\":5,\"biller_wallet_id\":5,\"biller_name\":\"PTCL\",\"biller_wallet_code\":\"PP-BILL-PTCL\",\"category\":\"internet\",\"consumer_number\":\"PTCL-3001\",\"billing_month\":\"2026-11\",\"amount\":550000,\"formatted_amount\":\"5,500.00\",\"due_date\":\"2026-11-30\",\"status\":\"paid\",\"paid_by_user_id\":4,\"transaction_id\":32,\"paid_at\":\"2026-12-13T14:20:04+00:00\"},\"transaction\":{\"id\":32,\"reference_id\":\"a91bd8fe-22cb-4bb4-b628-7cad108fea3d\",\"type\":\"bill_payment\",\"direction\":\"sent\",\"counterparty\":\"PTCL\",\"amount\":550000,\"formatted_amount\":\"5,500.00\",\"fee\":0,\"formatted_fee\":\"0.00\",\"status\":\"completed\",\"description\":\"Bill Payment: PTCL (PTCL-3001)\",\"metadata\":{\"bill_id\":5,\"biller_name\":\"PTCL\",\"biller_wallet_code\":\"PP-BILL-PTCL\",\"category\":\"internet\",\"consumer_number\":\"PTCL-3001\",\"billing_month\":\"2026-11\",\"due_date\":\"2026-11-30\"},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":1926328,\"formatted_balance_after\":\"19,263.28\",\"created_at\":\"2026-12-13T14:20:04+00:00\"},\"wallet\":{\"id\":9,\"wallet_code\":\"PP-962D42C6\",\"name\":\"Danial Arif\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":1926328,\"formatted_balance\":\"19,263.28\",\"currency\":\"PKR\",\"created_at\":\"2026-12-01T16:30:10.000000Z\"}}', '2026-12-13 09:20:04'),
(36, 4, 'ea6f98fc-695f-41cd-a5aa-11cfa26c9e8d', 'api/transfers', '3deeef42041c857a738962617e4bf549f843101273882d569b8b3231957bd909', 201, '{\"message\":\"P2P transfer completed successfully.\",\"transaction\":{\"id\":33,\"reference_id\":\"bf640933-15ee-47a5-8740-130bcd08c6f9\",\"type\":\"p2p_transfer\",\"direction\":\"sent\",\"counterparty\":\"Danial Arif\",\"amount\":14000,\"formatted_amount\":\"140.00\",\"fee\":140,\"formatted_fee\":\"1.40\",\"status\":\"completed\",\"description\":\"P2P Transfer to Danial Arif\",\"metadata\":{\"sender_name\":\"Danial Arif\",\"sender_email\":\"daniyalarif2004@gmail.com\",\"sender_wallet_code\":\"PP-962D42C6\",\"recipient_id\":6,\"recipient_name\":\"Danial Arif\",\"recipient_email\":\"sharfanaz11@gmail.com\",\"recipient_wallet_code\":\"PP-6118A60E\",\"recipient_identifier\":\"sharfanaz11@gmail.com\",\"note\":null,\"fee_percentage\":1},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":1912188,\"formatted_balance_after\":\"19,121.88\",\"created_at\":\"2026-12-13T14:35:40+00:00\"},\"wallet\":{\"id\":9,\"wallet_code\":\"PP-962D42C6\",\"name\":\"Danial Arif\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":1912188,\"formatted_balance\":\"19,121.88\",\"currency\":\"PKR\",\"created_at\":\"2026-12-01T16:30:10.000000Z\"}}', '2026-12-13 09:35:40'),
(37, 4, '69e82d57-3387-4d20-80db-63222fa73667', 'api/deposits', '85651d7ae154b99547f3186abf5a61c4bd105699d02d3550a22cf09d4bde23e1', 201, '{\"message\":\"Deposit completed successfully.\",\"transaction\":{\"id\":34,\"reference_id\":\"f15d5b78-5466-48a5-9236-f632930023f4\",\"type\":\"deposit\",\"direction\":\"deposit\",\"counterparty\":\"Bank Card Deposit\",\"amount\":1000000,\"formatted_amount\":\"10,000.00\",\"fee\":0,\"formatted_fee\":\"0.00\",\"status\":\"completed\",\"description\":\"Deposit via Card **** 4242\",\"metadata\":{\"card_last4\":\"4242\",\"gateway\":\"SandboxGateway\",\"gateway_reference\":\"SBX-DEP-L786P8UJTCGF\",\"raw_gateway_payload\":{\"card_last4\":\"4242\",\"amount_minor\":1000000,\"auth_code\":\"AUTH_118528\",\"network\":\"VISA\"}},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":2912188,\"formatted_balance_after\":\"29,121.88\",\"created_at\":\"2026-12-13T14:35:50+00:00\"},\"wallet\":{\"id\":9,\"wallet_code\":\"PP-962D42C6\",\"name\":\"Danial Arif\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":2912188,\"formatted_balance\":\"29,121.88\",\"currency\":\"PKR\",\"created_at\":\"2026-12-01T16:30:10.000000Z\"}}', '2026-12-13 09:35:50'),
(38, 4, '82ce2076-7226-4861-8a85-0b1bbde51660', 'api/bills/3/pay', '471ef262e9054a0caae66366cdf12dfe93673db4f48e34a130673ff0a5704e05', 201, '{\"message\":\"Utility bill paid successfully.\",\"bill\":{\"id\":3,\"biller_wallet_id\":4,\"biller_name\":\"SSGC\",\"biller_wallet_code\":\"PP-BILL-SSGC\",\"category\":\"gas\",\"consumer_number\":\"SSGC-2001\",\"billing_month\":\"2026-11\",\"amount\":320000,\"formatted_amount\":\"3,200.00\",\"due_date\":\"2026-11-25\",\"status\":\"paid\",\"paid_by_user_id\":4,\"transaction_id\":35,\"paid_at\":\"2026-12-13T14:36:25+00:00\"},\"transaction\":{\"id\":35,\"reference_id\":\"6804c430-4119-4ba2-ba6a-0001c47842b6\",\"type\":\"bill_payment\",\"direction\":\"sent\",\"counterparty\":\"SSGC\",\"amount\":320000,\"formatted_amount\":\"3,200.00\",\"fee\":0,\"formatted_fee\":\"0.00\",\"status\":\"completed\",\"description\":\"Bill Payment: SSGC (SSGC-2001)\",\"metadata\":{\"bill_id\":3,\"biller_name\":\"SSGC\",\"biller_wallet_code\":\"PP-BILL-SSGC\",\"category\":\"gas\",\"consumer_number\":\"SSGC-2001\",\"billing_month\":\"2026-11\",\"due_date\":\"2026-11-25\"},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":2592188,\"formatted_balance_after\":\"25,921.88\",\"created_at\":\"2026-12-13T14:36:25+00:00\"},\"wallet\":{\"id\":9,\"wallet_code\":\"PP-962D42C6\",\"name\":\"Danial Arif\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":2592188,\"formatted_balance\":\"25,921.88\",\"currency\":\"PKR\",\"created_at\":\"2026-12-01T16:30:10.000000Z\"}}', '2026-12-13 09:36:25'),
(39, 6, '348f5255-918a-43c1-8c66-6911d618f1db', 'api/transfers', '7438a2872d12fb3a0bc79ae75f1cded55d96906ae9c9880355331519acafd717', 201, '{\"message\":\"P2P transfer completed successfully.\",\"transaction\":{\"id\":36,\"reference_id\":\"6a5e956c-2bbf-4cea-bb85-5726901d01c4\",\"type\":\"p2p_transfer\",\"direction\":\"sent\",\"counterparty\":\"Danial Arif\",\"amount\":250000,\"formatted_amount\":\"2,500.00\",\"fee\":2500,\"formatted_fee\":\"25.00\",\"status\":\"completed\",\"description\":\"P2P Transfer to Danial Arif\",\"metadata\":{\"sender_name\":\"Danial Arif\",\"sender_email\":\"sharfanaz11@gmail.com\",\"sender_wallet_code\":\"PP-6118A60E\",\"recipient_id\":4,\"recipient_name\":\"Danial Arif\",\"recipient_email\":\"daniyalarif2004@gmail.com\",\"recipient_wallet_code\":\"PP-962D42C6\",\"recipient_identifier\":\"PP-962D42C6\",\"note\":null,\"fee_percentage\":1},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":9811500,\"formatted_balance_after\":\"98,115.00\",\"created_at\":\"2026-12-13T14:37:29+00:00\"},\"wallet\":{\"id\":11,\"wallet_code\":\"PP-6118A60E\",\"name\":\"Danial Arif\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":9811500,\"formatted_balance\":\"98,115.00\",\"currency\":\"PKR\",\"created_at\":\"2026-12-04T22:47:39.000000Z\"}}', '2026-12-13 09:37:29'),
(40, 6, '05d69345-b45d-44bd-a624-d4744c1144e2', 'api/money-requests/7/accept', '471ef262e9054a0caae66366cdf12dfe93673db4f48e34a130673ff0a5704e05', 200, '{\"message\":\"Money request accepted and funds transferred successfully.\",\"money_request\":{\"id\":7,\"requester_user_id\":4,\"payer_user_id\":6,\"requester\":{\"id\":4,\"name\":\"Danial Arif\",\"email\":\"daniyalarif2004@gmail.com\"},\"payer\":{\"id\":6,\"name\":\"Danial Arif\",\"email\":\"sharfanaz11@gmail.com\"},\"amount\":2222200,\"formatted_amount\":\"22,222.00\",\"note\":null,\"status\":\"accepted\",\"expires_at\":\"2026-12-13T19:37:38+00:00\",\"transaction_id\":37,\"responded_at\":\"2026-12-13T14:37:38+00:00\",\"created_at\":\"2026-12-13T14:20:26+00:00\"},\"transaction\":{\"id\":37,\"reference_id\":\"b277386e-93db-4366-948d-0be777232332\",\"type\":\"money_request\",\"direction\":\"sent\",\"counterparty\":\"Danial Arif\",\"amount\":2222200,\"formatted_amount\":\"22,222.00\",\"fee\":22222,\"formatted_fee\":\"222.22\",\"status\":\"completed\",\"description\":\"Money Request Payment to Danial Arif\",\"metadata\":{\"sender_name\":\"Danial Arif\",\"sender_email\":\"sharfanaz11@gmail.com\",\"sender_wallet_code\":\"PP-6118A60E\",\"recipient_id\":4,\"recipient_name\":\"Danial Arif\",\"recipient_email\":\"daniyalarif2004@gmail.com\",\"recipient_wallet_code\":\"PP-962D42C6\",\"recipient_identifier\":\"daniyalarif2004@gmail.com\",\"note\":null,\"fee_percentage\":1},\"flagged_for_review\":false,\"flag_reason\":null,\"reversed_transaction_id\":null,\"balance_after\":7567078,\"formatted_balance_after\":\"75,670.78\",\"created_at\":\"2026-12-13T14:37:38+00:00\"},\"wallet\":{\"id\":11,\"wallet_code\":\"PP-6118A60E\",\"name\":\"Danial Arif\'s Wallet\",\"type\":\"user\",\"status\":\"active\",\"balance\":7567078,\"formatted_balance\":\"75,670.78\",\"currency\":\"PKR\",\"created_at\":\"2026-12-04T22:47:39.000000Z\"}}', '2026-12-13 09:37:38');

-- --------------------------------------------------------

--
-- Table structure for table `jobs`
--

CREATE TABLE `jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `job_batches`
--

CREATE TABLE `job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `ledger_entries`
--

CREATE TABLE `ledger_entries` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `transaction_id` bigint(20) UNSIGNED NOT NULL,
  `wallet_id` bigint(20) UNSIGNED NOT NULL,
  `entry_type` enum('DEBIT','CREDIT') NOT NULL,
  `amount` bigint(20) UNSIGNED NOT NULL,
  `balance_after` bigint(20) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `ledger_entries`
--

INSERT INTO `ledger_entries` (`id`, `transaction_id`, `wallet_id`, `entry_type`, `amount`, `balance_after`, `created_at`) VALUES
(1, 1, 1, 'DEBIT', 2500000, -2500000, '2026-12-01 11:28:08'),
(2, 1, 7, 'CREDIT', 2500000, 2500000, '2026-12-01 11:28:08'),
(3, 2, 1, 'DEBIT', 1000000, -3500000, '2026-12-01 11:28:09'),
(4, 2, 8, 'CREDIT', 1000000, 1000000, '2026-12-01 11:28:09'),
(5, 4, 1, 'DEBIT', 400000, -3900000, '2026-12-01 11:30:54'),
(6, 4, 9, 'CREDIT', 400000, 400000, '2026-12-01 11:30:54'),
(7, 5, 9, 'DEBIT', 50750, 349250, '2026-12-01 11:31:43'),
(8, 5, 8, 'CREDIT', 50000, 1050000, '2026-12-01 11:31:43'),
(9, 5, 2, 'CREDIT', 750, 750, '2026-12-01 11:31:43'),
(10, 6, 8, 'DEBIT', 845000, 205000, '2026-12-01 11:34:39'),
(11, 6, 3, 'CREDIT', 845000, 845000, '2026-12-01 11:34:39'),
(12, 7, 9, 'DEBIT', 20300, 328950, '2026-12-01 11:35:46'),
(13, 7, 8, 'CREDIT', 20000, 225000, '2026-12-01 11:35:46'),
(14, 7, 2, 'CREDIT', 300, 1050, '2026-12-01 11:35:46'),
(15, 8, 9, 'CREDIT', 20300, 349250, '2026-12-01 11:38:53'),
(16, 8, 8, 'DEBIT', 20000, 205000, '2026-12-01 11:38:53'),
(17, 8, 2, 'DEBIT', 300, 750, '2026-12-01 11:38:53'),
(18, 9, 8, 'DEBIT', 203919, 1081, '2026-12-01 11:45:14'),
(19, 9, 9, 'CREDIT', 201900, 551150, '2026-12-01 11:45:14'),
(20, 9, 2, 'CREDIT', 2019, 2769, '2026-12-01 11:45:14'),
(21, 10, 9, 'DEBIT', 20200, 530950, '2026-12-01 11:46:24'),
(22, 10, 8, 'CREDIT', 20000, 21081, '2026-12-01 11:46:24'),
(23, 10, 2, 'CREDIT', 200, 2969, '2026-12-01 11:46:24'),
(24, 11, 9, 'CREDIT', 20200, 551150, '2026-12-01 11:46:50'),
(25, 11, 8, 'DEBIT', 20000, 1081, '2026-12-01 11:46:50'),
(26, 11, 2, 'DEBIT', 200, 2769, '2026-12-01 11:46:50'),
(27, 12, 9, 'DEBIT', 22422, 528728, '2026-12-01 11:47:24'),
(28, 12, 8, 'CREDIT', 22200, 23281, '2026-12-01 11:47:24'),
(29, 12, 2, 'CREDIT', 222, 2991, '2026-12-01 11:47:24'),
(30, 13, 8, 'DEBIT', 23129, 152, '2026-12-01 11:47:54'),
(31, 13, 9, 'CREDIT', 22900, 551628, '2026-12-01 11:47:54'),
(32, 13, 2, 'CREDIT', 229, 3220, '2026-12-01 11:47:54'),
(33, 14, 8, 'CREDIT', 23129, 23281, '2026-12-01 11:48:05'),
(34, 14, 9, 'DEBIT', 22900, 528728, '2026-12-01 11:48:05'),
(35, 14, 2, 'DEBIT', 229, 2991, '2026-12-01 11:48:05'),
(36, 15, 8, 'DEBIT', 23129, 152, '2026-12-01 11:48:56'),
(37, 15, 9, 'CREDIT', 22900, 551628, '2026-12-01 11:48:56'),
(38, 15, 2, 'CREDIT', 229, 3220, '2026-12-01 11:48:56'),
(43, 21, 7, 'DEBIT', 1250000, 1250000, '2026-12-01 11:56:22'),
(44, 21, 3, 'CREDIT', 1250000, 2095000, '2026-12-01 11:56:22'),
(45, 22, 9, 'DEBIT', 495000, 56628, '2026-12-02 16:34:23'),
(46, 22, 4, 'CREDIT', 495000, 495000, '2026-12-02 16:34:23'),
(47, 25, 9, 'DEBIT', 50500, 6128, '2026-12-04 18:11:32'),
(48, 25, 11, 'CREDIT', 50000, 50000, '2026-12-04 18:11:32'),
(49, 25, 2, 'CREDIT', 500, 3720, '2026-12-04 18:11:32'),
(50, 26, 1, 'DEBIT', 392000, -4292000, '2026-12-04 18:16:35'),
(51, 26, 9, 'CREDIT', 392000, 398128, '2026-12-04 18:16:35'),
(52, 27, 1, 'DEBIT', 10000000, -14292000, '2026-12-04 18:22:23'),
(53, 27, 11, 'CREDIT', 10000000, 10050000, '2026-12-04 18:22:23'),
(54, 28, 1, 'DEBIT', 1483200, -15775200, '2026-12-04 18:25:22'),
(55, 28, 9, 'CREDIT', 1483200, 1881328, '2026-12-04 18:25:22'),
(56, 29, 9, 'CREDIT', 495000, 2376328, '2026-12-04 18:27:53'),
(57, 29, 4, 'DEBIT', 495000, 0, '2026-12-04 18:27:53'),
(58, 31, 1, 'DEBIT', 100000, -15875200, '2026-12-13 09:19:45'),
(59, 31, 9, 'CREDIT', 100000, 2476328, '2026-12-13 09:19:45'),
(60, 32, 9, 'DEBIT', 550000, 1926328, '2026-12-13 09:20:04'),
(61, 32, 5, 'CREDIT', 550000, 550000, '2026-12-13 09:20:04'),
(62, 33, 9, 'DEBIT', 14140, 1912188, '2026-12-13 09:35:40'),
(63, 33, 11, 'CREDIT', 14000, 10064000, '2026-12-13 09:35:40'),
(64, 33, 2, 'CREDIT', 140, 3860, '2026-12-13 09:35:40'),
(65, 34, 1, 'DEBIT', 1000000, -16875200, '2026-12-13 09:35:50'),
(66, 34, 9, 'CREDIT', 1000000, 2912188, '2026-12-13 09:35:50'),
(67, 35, 9, 'DEBIT', 320000, 2592188, '2026-12-13 09:36:25'),
(68, 35, 4, 'CREDIT', 320000, 320000, '2026-12-13 09:36:25'),
(69, 36, 11, 'DEBIT', 252500, 9811500, '2026-12-13 09:37:29'),
(70, 36, 9, 'CREDIT', 250000, 2842188, '2026-12-13 09:37:29'),
(71, 36, 2, 'CREDIT', 2500, 6360, '2026-12-13 09:37:29'),
(72, 37, 11, 'DEBIT', 2244422, 7567078, '2026-12-13 09:37:38'),
(73, 37, 9, 'CREDIT', 2222200, 5064388, '2026-12-13 09:37:38'),
(74, 37, 2, 'CREDIT', 22222, 28582, '2026-12-13 09:37:38');

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000000_create_users_table', 1),
(2, '0001_01_01_000001_create_cache_table', 1),
(3, '0001_01_01_000002_create_jobs_table', 1),
(4, '2026_01_01_000001_create_wallets_table', 1),
(5, '2026_01_01_000002_create_transactions_table', 1),
(6, '2026_01_01_000003_create_ledger_entries_table', 1),
(7, '2026_01_01_000004_create_idempotency_keys_table', 1),
(8, '2026_01_01_000005_create_system_settings_table', 1),
(9, '2026_01_01_000006_create_audit_logs_table', 1),
(10, '2026_01_01_000007_create_utility_bills_table', 1),
(11, '2026_01_01_000008_create_money_requests_table', 1),
(12, '2026_01_01_000009_create_personal_access_tokens_table', 1);

-- --------------------------------------------------------

--
-- Table structure for table `money_requests`
--

CREATE TABLE `money_requests` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `requester_user_id` bigint(20) UNSIGNED NOT NULL,
  `payer_user_id` bigint(20) UNSIGNED NOT NULL,
  `amount` bigint(20) UNSIGNED NOT NULL,
  `note` varchar(255) DEFAULT NULL,
  `status` enum('pending','accepted','rejected','cancelled','expired') NOT NULL DEFAULT 'pending',
  `expires_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `transaction_id` bigint(20) UNSIGNED DEFAULT NULL,
  `responded_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `money_requests`
--

INSERT INTO `money_requests` (`id`, `requester_user_id`, `payer_user_id`, `amount`, `note`, `status`, `expires_at`, `transaction_id`, `responded_at`, `created_at`, `updated_at`) VALUES
(1, 3, 4, 20000, 'PLease', 'accepted', '2026-12-01 16:35:46', 7, '2026-12-01 11:35:46', '2026-12-01 11:35:16', '2026-12-01 11:35:46'),
(2, 3, 4, 2200, '323', 'rejected', '2026-12-01 16:36:19', NULL, '2026-12-01 11:36:19', '2026-12-01 11:36:06', '2026-12-01 11:36:19'),
(3, 3, 4, 20000, NULL, 'accepted', '2026-12-01 16:46:24', 10, '2026-12-01 11:46:24', '2026-12-01 11:45:31', '2026-12-01 11:46:24'),
(4, 3, 4, 22200, NULL, 'accepted', '2026-12-01 16:47:24', 12, '2026-12-01 11:47:24', '2026-12-01 11:47:10', '2026-12-01 11:47:24'),
(5, 3, 4, 11200, NULL, 'expired', '2026-12-04 23:08:56', NULL, NULL, '2026-12-01 11:52:57', '2026-12-04 18:08:56'),
(6, 6, 4, 200000, NULL, 'expired', '2026-12-12 15:58:34', NULL, NULL, '2026-12-04 18:23:25', '2026-12-12 10:58:34'),
(7, 4, 6, 2222200, NULL, 'accepted', '2026-12-13 14:37:38', 37, '2026-12-13 09:37:38', '2026-12-13 09:20:26', '2026-12-13 09:37:38');

-- --------------------------------------------------------

--
-- Table structure for table `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `password_reset_tokens`
--

INSERT INTO `password_reset_tokens` (`email`, `token`, `created_at`) VALUES
('daniyalarif2004@gmail.com', '$2y$12$hBky4jdR4gNCs80ozv3xK.mbhDOXjc5YLGDQqm/vQjUm31yEzfviO', '2026-12-04 18:17:35');

-- --------------------------------------------------------

--
-- Table structure for table `personal_access_tokens`
--

CREATE TABLE `personal_access_tokens` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `tokenable_type` varchar(255) NOT NULL,
  `tokenable_id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `token` varchar(64) NOT NULL,
  `abilities` text DEFAULT NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `personal_access_tokens`
--

INSERT INTO `personal_access_tokens` (`id`, `tokenable_type`, `tokenable_id`, `name`, `token`, `abilities`, `last_used_at`, `expires_at`, `created_at`, `updated_at`) VALUES
(1, 'App\\Models\\User', 4, 'auth_token', 'bdbb72b1ad7c42c01141121b909b15e4ace802a10e301a123acc111912afce82', '[\"*\"]', NULL, NULL, '2026-12-01 11:30:15', '2026-12-01 11:30:15'),
(6, 'App\\Models\\User', 3, 'auth_token', '4f2e72ab5d31be5b3b5c4528bb92aa9e03b66f1852fa115fe8a060ba178ad356', '[\"*\"]', '2026-12-01 23:34:53', NULL, '2026-12-01 11:39:49', '2026-12-01 23:34:53'),
(8, 'App\\Models\\User', 2, 'auth_token', 'f42c008d0d51166f184b60a3bbc60204677a6e58ccb945011caee8b6a89b4caf', '[\"*\"]', '2026-12-01 23:34:53', NULL, '2026-12-01 11:55:18', '2026-12-01 23:34:53'),
(10, 'App\\Models\\User', 5, 'auth_token', '1ffee76a8a419c49f61b2fa76596bde750325103f86c6e04a2199dd2ec92a825', '[\"*\"]', NULL, NULL, '2026-12-04 13:48:47', '2026-12-04 13:48:47'),
(12, 'App\\Models\\User', 6, 'auth_token', '7cd42d661a7f4865c1a4b456dee21d4c0d9336c717560570a0a1adfdc20a9f93', '[\"*\"]', NULL, NULL, '2026-12-04 17:47:44', '2026-12-04 17:47:44'),
(13, 'App\\Models\\User', 6, 'auth_token', '2d45124c91e405e985db20a74e21d0972f229415608e28a3fe284ce13e70ae6a', '[\"*\"]', '2026-12-04 17:48:11', NULL, '2026-12-04 17:47:59', '2026-12-04 17:48:11'),
(14, 'App\\Models\\User', 6, 'auth_token', '04c2ed3102e6236f72640e455bb1ae74561b2e9b9e7c385aea41ac6eba99d721', '[\"*\"]', '2026-12-04 18:07:33', NULL, '2026-12-04 18:06:45', '2026-12-04 18:07:33'),
(20, 'App\\Models\\User', 4, 'auth_token', 'a4817bdb50ff8dc1b3642b4a89ac478e348804f9ed1fb695dcb49fbfa75e5471', '[\"*\"]', '2026-12-12 10:58:35', NULL, '2026-12-06 10:47:40', '2026-12-12 10:58:35');

-- --------------------------------------------------------

--
-- Table structure for table `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `system_settings`
--

CREATE TABLE `system_settings` (
  `key` varchar(255) NOT NULL,
  `value` text NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `system_settings`
--

INSERT INTO `system_settings` (`key`, `value`, `description`, `updated_at`) VALUES
('daily_transfer_limit_minor', '10000000', 'Maximum daily cumulative transfer limit in minor units (PKR 100,000.00)', '2026-12-01 11:28:08'),
('fee_percentage', '1', 'Standard transaction fee percentage applied to non-exempt transfers', '2026-12-01 11:38:11'),
('fraud_flag_threshold_minor', '2500000', 'Single transaction fraud inspection threshold in minor units (PKR 25,000.00)', '2026-12-01 11:28:08'),
('max_single_transfer_minor', '5000000', 'Maximum allowed single transfer amount in minor units (PKR 50,000.00)', '2026-12-01 11:28:08'),
('monthly_receive_limit_minor', '40000000', 'Maximum monthly incoming receive limit per user wallet in minor units (PKR 400,000.00)', '2026-12-01 11:28:08');

-- --------------------------------------------------------

--
-- Table structure for table `transactions`
--

CREATE TABLE `transactions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `reference_id` char(36) NOT NULL,
  `initiated_by_user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `type` enum('deposit','p2p_transfer','bill_payment','money_request','reversal') NOT NULL,
  `amount` bigint(20) UNSIGNED NOT NULL,
  `fee` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `status` enum('pending','completed','failed','reversed') NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `metadata` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`metadata`)),
  `flagged_for_review` tinyint(1) NOT NULL DEFAULT 0,
  `flag_reason` varchar(255) DEFAULT NULL,
  `reversed_transaction_id` bigint(20) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `transactions`
--

INSERT INTO `transactions` (`id`, `reference_id`, `initiated_by_user_id`, `type`, `amount`, `fee`, `status`, `description`, `metadata`, `flagged_for_review`, `flag_reason`, `reversed_transaction_id`, `created_at`, `updated_at`) VALUES
(1, '6b3be261-539f-420f-b94c-6e7c2367f35a', 2, 'deposit', 2500000, 0, 'completed', 'Deposit via Card **** 4242', '{\"card_last4\":\"4242\",\"gateway\":\"SandboxGateway\",\"gateway_reference\":\"SBX-DEP-YUYWE300Q5WA\",\"raw_gateway_payload\":{\"card_last4\":\"4242\",\"amount_minor\":2500000,\"auth_code\":\"AUTH_214954\",\"network\":\"VISA\"}}', 1, NULL, NULL, '2026-12-01 11:28:08', '2026-12-01 11:28:08'),
(2, '899a5caa-063b-47e8-9959-7c70b5ee4161', 3, 'deposit', 1000000, 0, 'completed', 'Deposit via Card **** 4242', '{\"card_last4\":\"4242\",\"gateway\":\"SandboxGateway\",\"gateway_reference\":\"SBX-DEP-1X8XPBPCJBOE\",\"raw_gateway_payload\":{\"card_last4\":\"4242\",\"amount_minor\":1000000,\"auth_code\":\"AUTH_632205\",\"network\":\"VISA\"}}', 0, NULL, NULL, '2026-12-01 11:28:09', '2026-12-01 11:28:09'),
(3, '8d325ea1-b301-4d17-9200-c8a31cbd1a76', 4, 'deposit', 400000000, 0, 'failed', 'Deposit via Card **** 4242', '{\"card_last4\":\"4242\",\"gateway\":\"SandboxGateway\"}', 0, NULL, NULL, '2026-12-01 11:30:46', '2026-12-01 11:30:46'),
(4, '75b34e0a-865e-4def-8679-e1b1338daeb0', 4, 'deposit', 400000, 0, 'completed', 'Deposit via Card **** 4242', '{\"card_last4\":\"4242\",\"gateway\":\"SandboxGateway\",\"gateway_reference\":\"SBX-DEP-FSFM0THFDM9U\",\"raw_gateway_payload\":{\"card_last4\":\"4242\",\"amount_minor\":400000,\"auth_code\":\"AUTH_569894\",\"network\":\"VISA\"}}', 0, NULL, NULL, '2026-12-01 11:30:54', '2026-12-01 11:30:54'),
(5, '34f08add-d0fc-4137-ba38-353a6e0db29c', 4, 'p2p_transfer', 50000, 750, 'completed', 'P2P Transfer to Bob Ahmed', '{\"sender_name\":\"Danial Arif\",\"sender_email\":\"daniyalarif2004@gmail.com\",\"sender_wallet_code\":\"PP-962D42C6\",\"recipient_id\":3,\"recipient_name\":\"Bob Ahmed\",\"recipient_email\":\"bob@paypen.test\",\"recipient_wallet_code\":\"PP-98E61B0C\",\"recipient_identifier\":\"bob@paypen.test\",\"note\":null,\"fee_percentage\":1.5}', 0, NULL, NULL, '2026-12-01 11:31:43', '2026-12-01 11:31:43'),
(6, 'e4be7c9b-4486-461a-86da-887bec4613ca', 3, 'bill_payment', 845000, 0, 'completed', 'Bill Payment: K-Electric (KE-1002)', '{\"bill_id\":2,\"biller_name\":\"K-Electric\",\"biller_wallet_code\":\"PP-BILL-KE\",\"category\":\"electricity\",\"consumer_number\":\"KE-1002\",\"billing_month\":\"2026-11\",\"due_date\":\"2026-11-29\"}', 0, NULL, NULL, '2026-12-01 11:34:39', '2026-12-01 11:34:39'),
(7, '8291ddd5-b387-4333-ae4c-786bfa350319', 4, 'money_request', 20000, 300, 'reversed', 'Money Request Payment to Bob Ahmed', '{\"sender_name\":\"Danial Arif\",\"sender_email\":\"daniyalarif2004@gmail.com\",\"sender_wallet_code\":\"PP-962D42C6\",\"recipient_id\":3,\"recipient_name\":\"Bob Ahmed\",\"recipient_email\":\"bob@paypen.test\",\"recipient_wallet_code\":\"PP-98E61B0C\",\"recipient_identifier\":\"bob@paypen.test\",\"note\":\"PLease\",\"fee_percentage\":1.5}', 0, NULL, NULL, '2026-12-01 11:35:46', '2026-12-01 11:38:53'),
(8, '4b89ffc8-aef0-451c-b075-85f61a157a74', 1, 'reversal', 20000, 300, 'completed', 'Reversal of 8291ddd5-b387-4333-ae4c-786bfa350319', '{\"reason\":\"Dispute resolved\",\"original_transaction_id\":7,\"original_reference_id\":\"8291ddd5-b387-4333-ae4c-786bfa350319\",\"original_type\":\"money_request\",\"reversed_by_admin_id\":1,\"reversed_by_admin_email\":\"admin@paypen.test\"}', 0, NULL, 7, '2026-12-01 11:38:53', '2026-12-01 11:38:53'),
(9, '56d82b15-6983-4d0c-b352-9890eccdbfb7', 3, 'p2p_transfer', 201900, 2019, 'completed', 'P2P Transfer to Danial Arif', '{\"sender_name\":\"Bob Ahmed\",\"sender_email\":\"bob@paypen.test\",\"sender_wallet_code\":\"PP-98E61B0C\",\"recipient_id\":4,\"recipient_name\":\"Danial Arif\",\"recipient_email\":\"daniyalarif2004@gmail.com\",\"recipient_wallet_code\":\"PP-962D42C6\",\"recipient_identifier\":\"daniyalarif2004@gmail.com\",\"note\":null,\"fee_percentage\":1}', 0, NULL, NULL, '2026-12-01 11:45:14', '2026-12-01 11:45:14'),
(10, '1bd79c45-1313-413b-8626-75fa10cd71cc', 4, 'money_request', 20000, 200, 'reversed', 'Money Request Payment to Bob Ahmed', '{\"sender_name\":\"Danial Arif\",\"sender_email\":\"daniyalarif2004@gmail.com\",\"sender_wallet_code\":\"PP-962D42C6\",\"recipient_id\":3,\"recipient_name\":\"Bob Ahmed\",\"recipient_email\":\"bob@paypen.test\",\"recipient_wallet_code\":\"PP-98E61B0C\",\"recipient_identifier\":\"bob@paypen.test\",\"note\":null,\"fee_percentage\":1}', 0, NULL, NULL, '2026-12-01 11:46:24', '2026-12-01 11:46:50'),
(11, '3bf21916-2935-4d18-80e9-4f68c59567cc', 1, 'reversal', 20000, 200, 'completed', 'Reversal of 1bd79c45-1313-413b-8626-75fa10cd71cc', '{\"reason\":\"Dispute resolved\",\"original_transaction_id\":10,\"original_reference_id\":\"1bd79c45-1313-413b-8626-75fa10cd71cc\",\"original_type\":\"money_request\",\"reversed_by_admin_id\":1,\"reversed_by_admin_email\":\"admin@paypen.test\"}', 0, NULL, 10, '2026-12-01 11:46:50', '2026-12-01 11:46:50'),
(12, '63f00381-af22-453d-834f-24a20ebfc898', 4, 'money_request', 22200, 222, 'completed', 'Money Request Payment to Bob Ahmed', '{\"sender_name\":\"Danial Arif\",\"sender_email\":\"daniyalarif2004@gmail.com\",\"sender_wallet_code\":\"PP-962D42C6\",\"recipient_id\":3,\"recipient_name\":\"Bob Ahmed\",\"recipient_email\":\"bob@paypen.test\",\"recipient_wallet_code\":\"PP-98E61B0C\",\"recipient_identifier\":\"bob@paypen.test\",\"note\":null,\"fee_percentage\":1}', 0, NULL, NULL, '2026-12-01 11:47:24', '2026-12-01 11:47:24'),
(13, '4b13432a-7e41-4df1-a74e-3e067aee0606', 3, 'p2p_transfer', 22900, 229, 'reversed', 'P2P Transfer to Danial Arif', '{\"sender_name\":\"Bob Ahmed\",\"sender_email\":\"bob@paypen.test\",\"sender_wallet_code\":\"PP-98E61B0C\",\"recipient_id\":4,\"recipient_name\":\"Danial Arif\",\"recipient_email\":\"daniyalarif2004@gmail.com\",\"recipient_wallet_code\":\"PP-962D42C6\",\"recipient_identifier\":\"daniyalarif2004@gmail.com\",\"note\":null,\"fee_percentage\":1}', 0, NULL, NULL, '2026-12-01 11:47:54', '2026-12-01 11:48:05'),
(14, '5ae66524-954f-45dd-baed-1f8e7bc62f7d', 1, 'reversal', 22900, 229, 'completed', 'Reversal of 4b13432a-7e41-4df1-a74e-3e067aee0606', '{\"reason\":\"Dispute resolved\",\"original_transaction_id\":13,\"original_reference_id\":\"4b13432a-7e41-4df1-a74e-3e067aee0606\",\"original_type\":\"p2p_transfer\",\"reversed_by_admin_id\":1,\"reversed_by_admin_email\":\"admin@paypen.test\"}', 0, NULL, 13, '2026-12-01 11:48:05', '2026-12-01 11:48:05'),
(15, '7d4c3e6a-569d-41af-b547-fb8f1dc789b9', 3, 'p2p_transfer', 22900, 229, 'completed', 'P2P Transfer to Danial Arif', '{\"sender_name\":\"Bob Ahmed\",\"sender_email\":\"bob@paypen.test\",\"sender_wallet_code\":\"PP-98E61B0C\",\"recipient_id\":4,\"recipient_name\":\"Danial Arif\",\"recipient_email\":\"daniyalarif2004@gmail.com\",\"recipient_wallet_code\":\"PP-962D42C6\",\"recipient_identifier\":\"daniyalarif2004@gmail.com\",\"note\":null,\"fee_percentage\":1}', 0, NULL, NULL, '2026-12-01 11:48:56', '2026-12-01 11:48:56'),
(20, '9d499154-a11e-420a-9442-c6855f0b7e48', 2, 'deposit', 38000000, 0, 'failed', 'Deposit via Card **** 4242', '{\"card_last4\":\"4242\",\"gateway\":\"SandboxGateway\"}', 0, NULL, NULL, '2026-12-01 11:55:46', '2026-12-01 11:55:46'),
(21, '777ef050-999b-46df-a9ba-70262c012c90', 2, 'bill_payment', 1250000, 0, 'completed', 'Bill Payment: K-Electric (KE-1001)', '{\"bill_id\":1,\"biller_name\":\"K-Electric\",\"biller_wallet_code\":\"PP-BILL-KE\",\"category\":\"electricity\",\"consumer_number\":\"KE-1001\",\"billing_month\":\"2026-11\",\"due_date\":\"2026-11-28\"}', 0, NULL, NULL, '2026-12-01 11:56:22', '2026-12-01 11:56:22'),
(22, '23653c6a-efa0-4352-a9ad-b68bbf535abf', 4, 'bill_payment', 495000, 0, 'reversed', 'Bill Payment: SSGC (SSGC-2002)', '{\"bill_id\":4,\"biller_name\":\"SSGC\",\"biller_wallet_code\":\"PP-BILL-SSGC\",\"category\":\"gas\",\"consumer_number\":\"SSGC-2002\",\"billing_month\":\"2026-11\",\"due_date\":\"2026-11-27\"}', 0, NULL, NULL, '2026-12-02 16:34:23', '2026-12-04 18:27:53'),
(23, '22c0162c-de6f-415a-ae72-166b4d195f8a', 4, 'deposit', 100000, 0, 'failed', 'Deposit via Card **** 0002', '{\"card_last4\":\"0002\",\"gateway\":\"SandboxGateway\",\"error_code\":\"INSUFFICIENT_CARD_FUNDS\",\"error_message\":\"Payment card declined: Insufficient card funds.\"}', 0, NULL, NULL, '2026-12-04 18:09:13', '2026-12-04 18:09:13'),
(24, '83998f4b-710a-4763-9d50-b231a46d852c', 4, 'deposit', 100000, 0, 'failed', 'Deposit via Card **** 0002', '{\"card_last4\":\"0002\",\"gateway\":\"SandboxGateway\",\"error_code\":\"INSUFFICIENT_CARD_FUNDS\",\"error_message\":\"Payment card declined: Insufficient card funds.\"}', 0, NULL, NULL, '2026-12-04 18:09:25', '2026-12-04 18:09:25'),
(25, '61961a24-e6d3-4d07-a08b-52de31a8927e', 4, 'p2p_transfer', 50000, 500, 'completed', 'P2P Transfer to Danial Arif', '{\"sender_name\":\"Danial Arif\",\"sender_email\":\"daniyalarif2004@gmail.com\",\"sender_wallet_code\":\"PP-962D42C6\",\"recipient_id\":6,\"recipient_name\":\"Danial Arif\",\"recipient_email\":\"sharfanaz11@gmail.com\",\"recipient_wallet_code\":\"PP-6118A60E\",\"recipient_identifier\":\"sharfanaz11@gmail.com\",\"note\":null,\"fee_percentage\":1}', 0, NULL, NULL, '2026-12-04 18:11:32', '2026-12-04 18:11:32'),
(26, '8fac5de2-93c3-4c4e-be30-ab8a2b484628', 4, 'deposit', 392000, 0, 'completed', 'Deposit via Card **** 4242', '{\"card_last4\":\"4242\",\"gateway\":\"SandboxGateway\",\"gateway_reference\":\"SBX-DEP-T8O0HJDQSONB\",\"raw_gateway_payload\":{\"card_last4\":\"4242\",\"amount_minor\":392000,\"auth_code\":\"AUTH_952337\",\"network\":\"VISA\"}}', 0, NULL, NULL, '2026-12-04 18:16:35', '2026-12-04 18:16:35'),
(27, '790deda1-d308-4807-8439-099200baedfd', 6, 'deposit', 10000000, 0, 'completed', 'Deposit via Card **** 4242', '{\"card_last4\":\"4242\",\"gateway\":\"SandboxGateway\",\"gateway_reference\":\"SBX-DEP-BBBBRR6SFK64\",\"raw_gateway_payload\":{\"card_last4\":\"4242\",\"amount_minor\":10000000,\"auth_code\":\"AUTH_536756\",\"network\":\"VISA\"}}', 0, NULL, NULL, '2026-12-04 18:22:23', '2026-12-04 18:22:23'),
(28, '60b89de6-a6f7-4f6d-8cb7-464ca48f62a0', 4, 'deposit', 1483200, 0, 'completed', 'Deposit via Card **** 4242', '{\"card_last4\":\"4242\",\"gateway\":\"SandboxGateway\",\"gateway_reference\":\"SBX-DEP-KUN7UBPJ46ZY\",\"raw_gateway_payload\":{\"card_last4\":\"4242\",\"amount_minor\":1483200,\"auth_code\":\"AUTH_116632\",\"network\":\"VISA\"}}', 0, NULL, NULL, '2026-12-04 18:25:22', '2026-12-04 18:25:22'),
(29, '7ce8a1b7-db1b-43d5-9945-f330e65c5726', 1, 'reversal', 495000, 0, 'completed', 'Reversal of 23653c6a-efa0-4352-a9ad-b68bbf535abf', '{\"reason\":\"Dispute resolved\",\"original_transaction_id\":22,\"original_reference_id\":\"23653c6a-efa0-4352-a9ad-b68bbf535abf\",\"original_type\":\"bill_payment\",\"reversed_by_admin_id\":1,\"reversed_by_admin_email\":\"admin@paypen.test\"}', 0, NULL, 22, '2026-12-04 18:27:53', '2026-12-04 18:27:53'),
(30, '46aa4516-edfb-4659-adcd-71f97a6dd516', 4, 'deposit', 100000, 0, 'failed', 'Deposit via Card **** 0002', '{\"card_last4\":\"0002\",\"gateway\":\"SandboxGateway\",\"error_code\":\"INSUFFICIENT_CARD_FUNDS\",\"error_message\":\"Payment card declined: Insufficient card funds.\"}', 0, NULL, NULL, '2026-12-13 09:19:41', '2026-12-13 09:19:41'),
(31, 'f50d4944-fdcb-4a90-9ec7-7efb15883792', 4, 'deposit', 100000, 0, 'completed', 'Deposit via Card **** 4242', '{\"card_last4\":\"4242\",\"gateway\":\"SandboxGateway\",\"gateway_reference\":\"SBX-DEP-DL9UD8MB7KUQ\",\"raw_gateway_payload\":{\"card_last4\":\"4242\",\"amount_minor\":100000,\"auth_code\":\"AUTH_510678\",\"network\":\"VISA\"}}', 0, NULL, NULL, '2026-12-13 09:19:45', '2026-12-13 09:19:45'),
(32, 'a91bd8fe-22cb-4bb4-b628-7cad108fea3d', 4, 'bill_payment', 550000, 0, 'completed', 'Bill Payment: PTCL (PTCL-3001)', '{\"bill_id\":5,\"biller_name\":\"PTCL\",\"biller_wallet_code\":\"PP-BILL-PTCL\",\"category\":\"internet\",\"consumer_number\":\"PTCL-3001\",\"billing_month\":\"2026-11\",\"due_date\":\"2026-11-30\"}', 0, NULL, NULL, '2026-12-13 09:20:04', '2026-12-13 09:20:04'),
(33, 'bf640933-15ee-47a5-8740-130bcd08c6f9', 4, 'p2p_transfer', 14000, 140, 'completed', 'P2P Transfer to Danial Arif', '{\"sender_name\":\"Danial Arif\",\"sender_email\":\"daniyalarif2004@gmail.com\",\"sender_wallet_code\":\"PP-962D42C6\",\"recipient_id\":6,\"recipient_name\":\"Danial Arif\",\"recipient_email\":\"sharfanaz11@gmail.com\",\"recipient_wallet_code\":\"PP-6118A60E\",\"recipient_identifier\":\"sharfanaz11@gmail.com\",\"note\":null,\"fee_percentage\":1}', 0, NULL, NULL, '2026-12-13 09:35:40', '2026-12-13 09:35:40'),
(34, 'f15d5b78-5466-48a5-9236-f632930023f4', 4, 'deposit', 1000000, 0, 'completed', 'Deposit via Card **** 4242', '{\"card_last4\":\"4242\",\"gateway\":\"SandboxGateway\",\"gateway_reference\":\"SBX-DEP-L786P8UJTCGF\",\"raw_gateway_payload\":{\"card_last4\":\"4242\",\"amount_minor\":1000000,\"auth_code\":\"AUTH_118528\",\"network\":\"VISA\"}}', 0, NULL, NULL, '2026-12-13 09:35:50', '2026-12-13 09:35:50'),
(35, '6804c430-4119-4ba2-ba6a-0001c47842b6', 4, 'bill_payment', 320000, 0, 'completed', 'Bill Payment: SSGC (SSGC-2001)', '{\"bill_id\":3,\"biller_name\":\"SSGC\",\"biller_wallet_code\":\"PP-BILL-SSGC\",\"category\":\"gas\",\"consumer_number\":\"SSGC-2001\",\"billing_month\":\"2026-11\",\"due_date\":\"2026-11-25\"}', 0, NULL, NULL, '2026-12-13 09:36:25', '2026-12-13 09:36:25'),
(36, '6a5e956c-2bbf-4cea-bb85-5726901d01c4', 6, 'p2p_transfer', 250000, 2500, 'completed', 'P2P Transfer to Danial Arif', '{\"sender_name\":\"Danial Arif\",\"sender_email\":\"sharfanaz11@gmail.com\",\"sender_wallet_code\":\"PP-6118A60E\",\"recipient_id\":4,\"recipient_name\":\"Danial Arif\",\"recipient_email\":\"daniyalarif2004@gmail.com\",\"recipient_wallet_code\":\"PP-962D42C6\",\"recipient_identifier\":\"PP-962D42C6\",\"note\":null,\"fee_percentage\":1}', 0, NULL, NULL, '2026-12-13 09:37:29', '2026-12-13 09:37:29'),
(37, 'b277386e-93db-4366-948d-0be777232332', 6, 'money_request', 2222200, 22222, 'completed', 'Money Request Payment to Danial Arif', '{\"sender_name\":\"Danial Arif\",\"sender_email\":\"sharfanaz11@gmail.com\",\"sender_wallet_code\":\"PP-6118A60E\",\"recipient_id\":4,\"recipient_name\":\"Danial Arif\",\"recipient_email\":\"daniyalarif2004@gmail.com\",\"recipient_wallet_code\":\"PP-962D42C6\",\"recipient_identifier\":\"daniyalarif2004@gmail.com\",\"note\":null,\"fee_percentage\":1}', 0, NULL, NULL, '2026-12-13 09:37:38', '2026-12-13 09:37:38');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('user','admin') NOT NULL DEFAULT 'user',
  `mpin_hash` varchar(255) DEFAULT NULL,
  `mpin_attempts` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `mpin_locked_until` timestamp NULL DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `email_verified_at`, `password`, `role`, `mpin_hash`, `mpin_attempts`, `mpin_locked_until`, `is_active`, `remember_token`, `created_at`, `updated_at`) VALUES
(1, 'System Admin', 'admin@paypen.test', '2026-12-01 11:28:07', '$2y$12$7.lJSyCgAFLSQ1lJHBnol.6l6iZ1RWQlPnLBkStoyiMrB9L0R1PhG', 'admin', '$2y$12$wGxiQ1p9qLGWX2ggdui4necknHpmo8yrxGMiM0uWAZuV1BN1Jkd8e', 0, NULL, 1, NULL, '2026-12-01 11:28:08', '2026-12-01 11:28:08'),
(2, 'Alice Khan', 'alice@paypen.test', '2026-12-01 11:28:08', '$2y$12$t6d0F4QxKNrRDnuTGZL4ru762xHd4CGCKRFdAj3KokHpZTPX7kuJO', 'user', '$2y$12$/XkOIAKZmL9rs24xtc.tDeq28mNq9nlpn4C7Sfxm5P.Nh1uX8dZVq', 0, NULL, 1, NULL, '2026-12-01 11:28:08', '2026-12-01 11:56:22'),
(3, 'Bob Ahmed', 'bob@paypen.test', '2026-12-01 11:28:08', '$2y$12$GXXW7p5s0V8F94Zh384pTOa.GuX8mIp2h1V.0RT/OthljYJMYS3yG', 'user', '$2y$12$4I6hKl23kE90jG8Oq.862u7OYogxIdT3RNinWS7/aroiSTM6C.hlm', 0, NULL, 1, NULL, '2026-12-01 11:28:09', '2026-12-01 11:45:14'),
(4, 'Danial Arif', 'daniyalarif2004@gmail.com', '2026-12-01 11:30:25', '$2y$12$wwjQQL.2Y7I2LSP8WREhpuiVasqiXqzUIihFutX874gTXBogbLYg2', 'user', '$2y$12$Ta/TXaslzy8kNT301fBMO.TkjLkNTlQhqJlgyrl7PGPGFFTYwKKva', 0, NULL, 1, NULL, '2026-12-01 11:30:10', '2026-12-13 09:36:41'),
(5, 'Danial Arif', 'daniyalarif2004+1@gmail.com', '2026-12-04 13:49:30', '$2y$12$ncLh9BjYkCQXq76yejXXluDURHMJwuwcbmqKXXFm/mTwfKqWZ1q/C', 'user', NULL, 0, NULL, 1, NULL, '2026-12-04 13:48:08', '2026-12-04 13:49:30'),
(6, 'Danial Arif', 'sharfanaz11@gmail.com', '2026-12-04 18:06:45', '$2y$12$F0e87jij18o9ev8KRLZGWeRs5U.DrZ2zoblhUVxfPFjOWNv0IHfWa', 'user', '$2y$12$HlOLP30EiSMMRHXspni4a.1V2ecdj6oDB53gAbvToNLyIhYOYD7qi', 0, NULL, 1, NULL, '2026-12-04 17:47:39', '2026-12-13 09:37:16');

-- --------------------------------------------------------

--
-- Table structure for table `utility_bills`
--

CREATE TABLE `utility_bills` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `biller_wallet_id` bigint(20) UNSIGNED NOT NULL,
  `biller_name` varchar(255) NOT NULL,
  `category` enum('electricity','gas','internet','mobile_topup') NOT NULL,
  `consumer_number` varchar(255) NOT NULL,
  `billing_month` varchar(7) NOT NULL,
  `amount` bigint(20) UNSIGNED NOT NULL,
  `due_date` date NOT NULL,
  `status` enum('unpaid','paid') NOT NULL DEFAULT 'unpaid',
  `paid_by_user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `transaction_id` bigint(20) UNSIGNED DEFAULT NULL,
  `paid_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `utility_bills`
--

INSERT INTO `utility_bills` (`id`, `biller_wallet_id`, `biller_name`, `category`, `consumer_number`, `billing_month`, `amount`, `due_date`, `status`, `paid_by_user_id`, `transaction_id`, `paid_at`, `created_at`, `updated_at`) VALUES
(1, 3, 'K-Electric', 'electricity', 'KE-1001', '2026-11', 1250000, '2026-11-28', 'paid', 2, 21, '2026-12-01 11:56:22', '2026-12-01 11:28:08', '2026-12-01 11:56:22'),
(2, 3, 'K-Electric', 'electricity', 'KE-1002', '2026-11', 845000, '2026-11-29', 'paid', 3, 6, '2026-12-01 11:34:39', '2026-12-01 11:28:08', '2026-12-01 11:34:39'),
(3, 4, 'SSGC', 'gas', 'SSGC-2001', '2026-11', 320000, '2026-11-25', 'paid', 4, 35, '2026-12-13 09:36:25', '2026-12-01 11:28:08', '2026-12-13 09:36:25'),
(4, 4, 'SSGC', 'gas', 'SSGC-2002', '2026-11', 495000, '2026-11-27', 'unpaid', NULL, NULL, NULL, '2026-12-01 11:28:08', '2026-12-04 18:27:53'),
(5, 5, 'PTCL', 'internet', 'PTCL-3001', '2026-11', 550000, '2026-11-30', 'paid', 4, 32, '2026-12-13 09:20:04', '2026-12-01 11:28:08', '2026-12-13 09:20:04'),
(6, 5, 'PTCL', 'internet', 'PTCL-3002', '2026-11', 380000, '2026-11-26', 'unpaid', NULL, NULL, NULL, '2026-12-01 11:28:08', '2026-12-01 11:28:08'),
(7, 6, 'Jazz Prepaid', 'mobile_topup', 'JAZZ-4001', '2026-11', 100000, '2026-11-24', 'unpaid', NULL, NULL, NULL, '2026-12-01 11:28:08', '2026-12-01 11:28:08'),
(8, 6, 'Jazz Prepaid', 'mobile_topup', 'JAZZ-4002', '2026-11', 200000, '2026-11-25', 'unpaid', NULL, NULL, NULL, '2026-12-01 11:28:08', '2026-12-01 11:28:08');

-- --------------------------------------------------------

--
-- Table structure for table `wallets`
--

CREATE TABLE `wallets` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `wallet_code` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `type` enum('user','system_clearing','system_revenue','biller') NOT NULL,
  `status` enum('active','frozen') NOT NULL DEFAULT 'active',
  `balance` bigint(20) NOT NULL DEFAULT 0,
  `currency` char(3) NOT NULL DEFAULT 'PKR',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `wallets`
--

INSERT INTO `wallets` (`id`, `user_id`, `wallet_code`, `name`, `type`, `status`, `balance`, `currency`, `created_at`, `updated_at`) VALUES
(1, NULL, 'PP-SYS-CLEARING', 'System Clearing Wallet', 'system_clearing', 'active', -16875200, 'PKR', '2026-12-01 11:28:08', '2026-12-13 09:35:50'),
(2, NULL, 'PP-SYS-REVENUE', 'System Revenue Wallet', 'system_revenue', 'active', 28582, 'PKR', '2026-12-01 11:28:08', '2026-12-13 09:37:38'),
(3, NULL, 'PP-BILL-KE', 'K-Electric', 'biller', 'active', 2095000, 'PKR', '2026-12-01 11:28:08', '2026-12-01 11:56:22'),
(4, NULL, 'PP-BILL-SSGC', 'SSGC', 'biller', 'active', 320000, 'PKR', '2026-12-01 11:28:08', '2026-12-13 09:36:25'),
(5, NULL, 'PP-BILL-PTCL', 'PTCL', 'biller', 'active', 550000, 'PKR', '2026-12-01 11:28:08', '2026-12-13 09:20:04'),
(6, NULL, 'PP-BILL-JAZZ', 'Jazz Prepaid', 'biller', 'active', 0, 'PKR', '2026-12-01 11:28:08', '2026-12-01 11:28:08'),
(7, 2, 'PP-1D86122F', 'Alice Khan\'s Wallet', 'user', 'active', 1250000, 'PKR', '2026-12-01 11:28:08', '2026-12-01 11:56:22'),
(8, 3, 'PP-98E61B0C', 'Bob Ahmed\'s Wallet', 'user', 'frozen', 152, 'PKR', '2026-12-01 11:28:09', '2026-12-01 11:51:10'),
(9, 4, 'PP-962D42C6', 'Danial Arif\'s Wallet', 'user', 'active', 5064388, 'PKR', '2026-12-01 11:30:10', '2026-12-13 09:37:38'),
(10, 5, 'PP-6CCF7871', 'Danial Arif\'s Wallet', 'user', 'active', 0, 'PKR', '2026-12-04 13:48:08', '2026-12-04 13:48:08'),
(11, 6, 'PP-6118A60E', 'Danial Arif\'s Wallet', 'user', 'active', 7567078, 'PKR', '2026-12-04 17:47:39', '2026-12-13 09:37:38');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `audit_logs`
--
ALTER TABLE `audit_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `audit_logs_actor_user_id_foreign` (`actor_user_id`),
  ADD KEY `audit_logs_action_created_at_index` (`action`,`created_at`);

--
-- Indexes for table `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_expiration_index` (`expiration`);

--
-- Indexes for table `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_locks_expiration_index` (`expiration`);

--
-- Indexes for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`);

--
-- Indexes for table `idempotency_keys`
--
ALTER TABLE `idempotency_keys`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `idempotency_keys_user_id_idempotency_key_unique` (`user_id`,`idempotency_key`);

--
-- Indexes for table `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `jobs_queue_index` (`queue`);

--
-- Indexes for table `job_batches`
--
ALTER TABLE `job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `ledger_entries`
--
ALTER TABLE `ledger_entries`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ledger_entries_wallet_id_created_at_index` (`wallet_id`,`created_at`),
  ADD KEY `ledger_entries_transaction_id_index` (`transaction_id`);

--
-- Indexes for table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `money_requests`
--
ALTER TABLE `money_requests`
  ADD PRIMARY KEY (`id`),
  ADD KEY `money_requests_transaction_id_foreign` (`transaction_id`),
  ADD KEY `money_requests_payer_user_id_status_index` (`payer_user_id`,`status`),
  ADD KEY `money_requests_requester_user_id_status_index` (`requester_user_id`,`status`);

--
-- Indexes for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Indexes for table `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  ADD KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`);

--
-- Indexes for table `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Indexes for table `system_settings`
--
ALTER TABLE `system_settings`
  ADD PRIMARY KEY (`key`);

--
-- Indexes for table `transactions`
--
ALTER TABLE `transactions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `transactions_reference_id_unique` (`reference_id`),
  ADD KEY `transactions_initiated_by_user_id_foreign` (`initiated_by_user_id`),
  ADD KEY `transactions_reversed_transaction_id_foreign` (`reversed_transaction_id`),
  ADD KEY `transactions_status_created_at_index` (`status`,`created_at`),
  ADD KEY `transactions_type_created_at_index` (`type`,`created_at`),
  ADD KEY `transactions_flagged_for_review_index` (`flagged_for_review`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `users_email_unique` (`email`);

--
-- Indexes for table `utility_bills`
--
ALTER TABLE `utility_bills`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `utility_bills_category_consumer_number_billing_month_unique` (`category`,`consumer_number`,`billing_month`),
  ADD KEY `utility_bills_biller_wallet_id_foreign` (`biller_wallet_id`),
  ADD KEY `utility_bills_paid_by_user_id_foreign` (`paid_by_user_id`),
  ADD KEY `utility_bills_transaction_id_foreign` (`transaction_id`);

--
-- Indexes for table `wallets`
--
ALTER TABLE `wallets`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `wallets_wallet_code_unique` (`wallet_code`),
  ADD UNIQUE KEY `wallets_user_id_unique` (`user_id`),
  ADD KEY `wallets_type_status_index` (`type`,`status`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `audit_logs`
--
ALTER TABLE `audit_logs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=90;

--
-- AUTO_INCREMENT for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `idempotency_keys`
--
ALTER TABLE `idempotency_keys`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=41;

--
-- AUTO_INCREMENT for table `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `ledger_entries`
--
ALTER TABLE `ledger_entries`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=75;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `money_requests`
--
ALTER TABLE `money_requests`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=26;

--
-- AUTO_INCREMENT for table `transactions`
--
ALTER TABLE `transactions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=38;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `utility_bills`
--
ALTER TABLE `utility_bills`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `wallets`
--
ALTER TABLE `wallets`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `audit_logs`
--
ALTER TABLE `audit_logs`
  ADD CONSTRAINT `audit_logs_actor_user_id_foreign` FOREIGN KEY (`actor_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `idempotency_keys`
--
ALTER TABLE `idempotency_keys`
  ADD CONSTRAINT `idempotency_keys_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `ledger_entries`
--
ALTER TABLE `ledger_entries`
  ADD CONSTRAINT `ledger_entries_transaction_id_foreign` FOREIGN KEY (`transaction_id`) REFERENCES `transactions` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `ledger_entries_wallet_id_foreign` FOREIGN KEY (`wallet_id`) REFERENCES `wallets` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `money_requests`
--
ALTER TABLE `money_requests`
  ADD CONSTRAINT `money_requests_payer_user_id_foreign` FOREIGN KEY (`payer_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `money_requests_requester_user_id_foreign` FOREIGN KEY (`requester_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `money_requests_transaction_id_foreign` FOREIGN KEY (`transaction_id`) REFERENCES `transactions` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `transactions`
--
ALTER TABLE `transactions`
  ADD CONSTRAINT `transactions_initiated_by_user_id_foreign` FOREIGN KEY (`initiated_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `transactions_reversed_transaction_id_foreign` FOREIGN KEY (`reversed_transaction_id`) REFERENCES `transactions` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `utility_bills`
--
ALTER TABLE `utility_bills`
  ADD CONSTRAINT `utility_bills_biller_wallet_id_foreign` FOREIGN KEY (`biller_wallet_id`) REFERENCES `wallets` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `utility_bills_paid_by_user_id_foreign` FOREIGN KEY (`paid_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `utility_bills_transaction_id_foreign` FOREIGN KEY (`transaction_id`) REFERENCES `transactions` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `wallets`
--
ALTER TABLE `wallets`
  ADD CONSTRAINT `wallets_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
