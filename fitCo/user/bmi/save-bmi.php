<?php
session_start();
include("../../assets/db.php");
header('Content-Type: application/json');

if (!isset($_SESSION['user'])) {
    echo json_encode(['success' => false, 'message' => 'Not logged in.']);
    exit();
}

$user_id  = (int) $_SESSION['user']['user_id'];
$height   = isset($_POST['height']) ? (float) $_POST['height'] : 0;
$weight   = isset($_POST['weight']) ? (float) $_POST['weight'] : 0;
$bmi      = isset($_POST['bmi']) ? (float) $_POST['bmi'] : 0;
$category = isset($_POST['category']) ? trim($_POST['category']) : '';

<<<<<<< HEAD
if ($height < 100 || $height > 220 || $weight < 20 || $weight > 200) {
    echo json_encode(['success' => false, 'message' => 'Height must be 100-220 cm and weight 20-200 kg.']);
    exit();
}
// Recompute on the server instead of trusting the browser's numbers
$bmi = round($weight / (($height / 100) ** 2), 1);
$category = $bmi < 18.5 ? 'Underweight' : ($bmi < 25 ? 'Normal weight' : ($bmi < 30 ? 'Overweight' : 'Obese'));
=======
if ($height <= 0 || $weight <= 0 || $bmi <= 0 || $category === '') {
    echo json_encode(['success' => false, 'message' => 'Invalid BMI data.']);
    exit();
}
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29

$category_esc = mysqli_real_escape_string($con, $category);

$sql = "INSERT INTO bmi_records (user_id, height, weight, bmi, category)
        VALUES ($user_id, $height, $weight, $bmi, '$category_esc')";

if (mysqli_query($con, $sql)) {
<<<<<<< HEAD
    $new_id = mysqli_insert_id($con);
    $r = mysqli_fetch_assoc(mysqli_query($con, "SELECT created_at FROM bmi_records WHERE bmi_id = $new_id"));
    echo json_encode([
        'success' => true,
        'record'  => [
            'bmi_id'     => (int) $new_id,
            'height'     => $height,
            'weight'     => $weight,
            'bmi'        => $bmi,
            'category'   => $category,
            'created_at' => date('c', strtotime($r['created_at'] ?? 'now')),
        ],
        'bmi_id'  => (int) $new_id,
    ]);
=======
    echo json_encode(['success' => true, 'bmi_id' => mysqli_insert_id($con)]);
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
} else {
    echo json_encode(['success' => false, 'message' => 'Database error: ' . mysqli_error($con)]);
}
