<?php
// Deletes one of the logged-in user's own BMI records (AJAX, JSON response).
session_start();
include("../../assets/db.php");
header('Content-Type: application/json');

if (!isset($_SESSION['user'])) {
    echo json_encode(['success' => false, 'message' => 'Not logged in.']);
    exit();
}
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false, 'message' => 'Invalid request.']);
    exit();
}

$user_id = (int) $_SESSION['user']['user_id'];
$bmi_id  = isset($_POST['bmi_id']) ? (int) $_POST['bmi_id'] : 0;

// user_id in the WHERE clause means a user can only delete their own records
mysqli_query($con, "DELETE FROM bmi_records WHERE bmi_id = $bmi_id AND user_id = $user_id");

if (mysqli_affected_rows($con) === 1) {
    echo json_encode(['success' => true]);
} else {
    echo json_encode(['success' => false, 'message' => 'Record not found.']);
}
