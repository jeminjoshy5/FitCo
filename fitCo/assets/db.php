<?php
$host="localhost";
$username="root";
$password="";
$database="mp_db";
$con=new mysqli($host,$username,$password,$database); //connection creation
if($con->connect_error)
    {
        die("Connection failed: " . $con->connect_error);
    }
<<<<<<< HEAD

// Keep PHP and MySQL on the same clock (India time). Without this, XAMPP's
// PHP defaults to Europe/Berlin while MySQL uses the PC's clock, so
// "today", "days left" and displayed times could disagree.
date_default_timezone_set('Asia/Kolkata');
$con->query("SET time_zone = '+05:30'");
$con->set_charset('utf8mb4');

// Shared input-validation helpers (mobile, dates, names, email)
require_once __DIR__ . '/validation.php';
=======
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
?>
