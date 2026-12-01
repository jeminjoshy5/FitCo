<?php
session_start();
include("../../assets/db.php");

if (!isset($_SESSION['user'])) {
    header("Location: ../../user-auth/login/login.php");
    exit();
}

$full_name = $_SESSION['user']['full_name'];
$first_name = explode(' ', trim($full_name))[0];
<<<<<<< HEAD
$user_id = (int) $_SESSION['user']['user_id'];

// Saved BMI history, newest first
$history = [];
$res = mysqli_query($con, "SELECT bmi_id, height, weight, bmi, category, created_at
                           FROM bmi_records WHERE user_id = $user_id
                           ORDER BY created_at DESC, bmi_id DESC");
while ($res && $row = mysqli_fetch_assoc($res)) {
    $history[] = [
        'bmi_id'     => (int) $row['bmi_id'],
        'height'     => (float) $row['height'],
        'weight'     => (float) $row['weight'],
        'bmi'        => (float) $row['bmi'],
        'category'   => $row['category'],
        'created_at' => date('c', strtotime($row['created_at'])),
    ];
}
$returning = count($history) > 0;
=======
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
?>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Your BMI — FITCO</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=JetBrains+Mono:wght@400;500;600&display=swap" rel="stylesheet">
<<<<<<< HEAD
<link rel="stylesheet" href="bmi.css?v=<?php echo @filemtime(__DIR__ . '/bmi.css'); ?>">
</head>
<body class="<?php echo $returning ? 'is-returning' : ''; ?>">
=======
<link rel="stylesheet" href="bmi.css">
</head>
<body>
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29

  <header class="topbar">
    <div class="topbar-inner">
      <div class="brand">
        <span class="brand-mark" aria-hidden="true">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M7 20 L7 4 L17 4"/>
            <path d="M7 12 L14 12"/>
          </svg>
        </span>
        <span class="brand-name">FITCO</span>
      </div>
<<<<<<< HEAD
      <a class="skip-link" href="../home/home.php"><?php echo $returning ? '&larr; Back to dashboard' : 'Skip for now &rarr;'; ?></a>
=======
      <a class="skip-link" href="../home/home.php">Skip for now &rarr;</a>
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
    </div>
  </header>

  <main class="page">

    <section class="intro reveal">
<<<<<<< HEAD
      <?php if ($returning): ?>
        <span class="step-tag">BMI Tracker</span>
        <h1>Hi <?php echo htmlspecialchars($first_name); ?>, log a new BMI reading.</h1>
        <p class="sub">Each reading is added to your BMI history so you can track progress over time.</p>
      <?php else: ?>
        <span class="step-tag">Step 1 of 2</span>
        <h1>Welcome, <?php echo htmlspecialchars($first_name); ?>. Let's log your BMI.</h1>
        <p class="sub">Move the sliders or type your numbers in — we'll do the rest.</p>
      <?php endif; ?>
    </section>

    <div class="bmi-layout">

=======
      <span class="step-tag">Step 1 of 2</span>
      <h1>Welcome, <?php echo htmlspecialchars($first_name); ?>. Let's log your BMI.</h1>
      <p class="sub">Move the sliders or type your numbers in — we'll do the rest.</p>
    </section>

>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
    <section class="bmi-card reveal">

      <div class="measure-grid">

        <!-- HEIGHT -->
        <div class="measure">
          <div class="measure-visual">
            <div class="ruler" id="rulerTrack">
              <div class="ruler-ticks" id="rulerTicks"></div>
              <div class="ruler-marker" id="rulerMarker">
                <span class="ruler-marker-line"></span>
              </div>
            </div>
          </div>
          <div class="measure-field">
            <label for="height">Height</label>
            <div class="input-row">
              <input type="number" id="height" inputmode="decimal" min="100" max="220" step="0.5" placeholder="0">
              <span class="unit">cm</span>
            </div>
            <input type="range" id="heightRange" class="range-input" min="100" max="220" step="0.5" value="170">
          </div>
        </div>

        <!-- WEIGHT -->
        <div class="measure">
          <div class="measure-visual">
            <svg class="dial" viewBox="0 0 220 132" aria-hidden="true">
              <path class="dial-track" d="M 14 118 A 96 96 0 0 1 206 118"></path>
              <g id="dialTicks"></g>
              <g id="dialNeedle" style="transform-origin:110px 118px;">
                <line x1="110" y1="118" x2="110" y2="34" class="needle-line"></line>
                <circle cx="110" cy="118" r="7" class="needle-hub"></circle>
              </g>
            </svg>
            <div class="dial-readout"><span id="weightReadout">0.0</span><span class="dial-readout-unit">kg</span></div>
          </div>
          <div class="measure-field">
            <label for="weight">Weight</label>
            <div class="input-row">
              <input type="number" id="weight" inputmode="decimal" min="20" max="200" step="0.1" placeholder="0">
              <span class="unit">kg</span>
            </div>
            <input type="range" id="weightRange" class="range-input" min="20" max="200" step="0.5" value="65">
          </div>
        </div>

      </div>

      <button id="calcBtn" class="calc-btn" disabled>Calculate BMI</button>

      <div class="result" id="resultSection" hidden>

        <div class="result-top">
          <div class="result-value">
            <span class="result-number" id="bmiValue">0.0</span>
            <span class="result-cat" id="bmiCategory">—</span>
          </div>
          <p class="result-desc" id="bmiDesc"></p>
        </div>

        <div class="bmi-range-bar">
          <div class="bmi-range-bar-marker" id="bmiRangeMarker"></div>
        </div>
        <div class="bmi-range-labels">
          <span>Underweight</span>
          <span>Normal</span>
          <span>Overweight</span>
          <span>Obese</span>
        </div>

        <p class="save-status" id="saveStatus"></p>

        <button id="nextBtn" class="next-btn" hidden>Next: Build Your Split &rarr;</button>
      </div>

      <p class="fine-print">BMI is a general screening measure based on height and weight — it doesn't account for muscle mass, frame, or body composition.</p>

    </section>

<<<<<<< HEAD
    <!-- HISTORY -->
    <section class="history reveal" id="historySection" aria-labelledby="historyTitle">
      <div class="history-head">
        <h2 id="historyTitle">Your BMI history</h2>
        <span class="history-count" id="historyCount"></span>
      </div>

      <p class="history-empty" id="historyEmpty">No readings yet. Calculate your BMI above and it will appear here.</p>

      <div id="historyBody">
        <div class="history-stats">
          <div class="stat">
            <span class="stat-label">Latest BMI</span>
            <span class="stat-value" id="statLatest">—</span>
            <span class="stat-sub" id="statLatestCat"></span>
          </div>
          <div class="stat">
            <span class="stat-label">Latest weight</span>
            <span class="stat-value" id="statWeight">—</span>
            <span class="stat-sub" id="statWeightDate"></span>
          </div>
          <div class="stat">
            <span class="stat-label">Change since first</span>
            <span class="stat-value" id="statChange">—</span>
            <span class="stat-sub" id="statChangeSub"></span>
          </div>
        </div>

        <div class="trend" id="trendWrap">
          <svg id="trendChart" class="trend-chart" viewBox="0 0 640 180" role="img" aria-label="BMI trend over time"></svg>
          <div class="trend-legend">
            <span><i class="sw sw-normal"></i>Normal range (18.5–24.9)</span>
          </div>
        </div>

        <div class="table-wrap">
          <table class="history-table">
            <thead>
              <tr>
                <th>Date</th>
                <th class="num">Height</th>
                <th class="num">Weight</th>
                <th class="num">BMI</th>
                <th>Category</th>
                <th class="num">Change</th>
                <th><span class="sr-only">Actions</span></th>
              </tr>
            </thead>
            <tbody id="historyRows"></tbody>
          </table>
        </div>
      </div>
    </section>

    </div><!-- /.bmi-layout -->

  </main>

  <script>window.BMI_HISTORY = <?php echo json_encode($history, JSON_HEX_TAG | JSON_HEX_AMP); ?>;</script>
  <script src="bmi.js?v=<?php echo @filemtime(__DIR__ . '/bmi.js'); ?>"></script>
=======
  </main>

  <script src="bmi.js"></script>
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
</body>
</html>
