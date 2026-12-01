<?php
// Expects $pageTitle and $activeNav to be set by the including page.
// $activeNav is one of: dashboard, profile, bmi, split, link
$pageTitle = $pageTitle ?? 'Dashboard';
$activeNav = $activeNav ?? 'dashboard';

$navItems = [
    'dashboard'  => ['label' => 'Dashboard',      'href' => '/mini-projectTEMP/fitCo/user/home/home.php'],
    'profile'    => ['label' => 'Profile',        'href' => '/mini-projectTEMP/fitCo/user/profile/index.php'],
    'membership' => ['label' => 'Membership',     'href' => '/mini-projectTEMP/fitCo/user/membership/index.php'],
    'payments'   => ['label' => 'Payments',       'href' => '/mini-projectTEMP/fitCo/user/payments/index.php'],
    'attendance' => ['label' => 'Attendance',     'href' => '/mini-projectTEMP/fitCo/user/attendance/index.php'],
    'trainer'    => ['label' => 'Trainer',        'href' => '/mini-projectTEMP/fitCo/user/trainer/index.php'],
<<<<<<< HEAD
    // 'workout'    => ['label' => 'Workout Plan',   'href' => '/mini-projectTEMP/fitCo/user/workout/index.php'],
=======
    'workout'    => ['label' => 'Workout Plan',   'href' => '/mini-projectTEMP/fitCo/user/workout/index.php'],
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
    'bmi'        => ['label' => 'BMI Tracker',    'href' => '/mini-projectTEMP/fitCo/user/bmi/bmi.php'],
    'split'      => ['label' => 'Workout Split',  'href' => '/mini-projectTEMP/fitCo/user/split/split.php'],
];

// Only surface the "link your membership" nav item while there's
// nothing linked yet — once linked, the dashboard/profile cover it.
if (!$member) {
    $navItems['link'] = ['label' => 'Link Membership', 'href' => '/mini-projectTEMP/fitCo/user/link-membership/link.php'];
}

$flash = flash_get();
?>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title><?php echo h($pageTitle); ?> — FITCO</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=JetBrains+Mono:wght@400;500;600&display=swap" rel="stylesheet">
<<<<<<< HEAD
<link rel="stylesheet" href="/mini-projectTEMP/fitCo/user/includes/user.css?v=<?php echo @filemtime(__DIR__ . '/../../user/includes/user.css'); ?>">
<link rel="stylesheet" href="/mini-projectTEMP/fitCo/assets/ui-polish.css?v=<?php echo @filemtime(__DIR__ . '/../../assets/ui-polish.css'); ?>">
=======
<link rel="stylesheet" href="/mini-projectTEMP/fitCo/user/includes/user.css">
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
</head>
<body>

  <div class="shell">

    <aside class="sidebar">
      <div class="brand">
        <span class="brand-mark" aria-hidden="true">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M7 20 L7 4 L17 4"/>
            <path d="M7 12 L14 12"/>
          </svg>
        </span>
        <span class="brand-name">FITCO</span>
      </div>

      <nav class="nav">
        <?php foreach ($navItems as $key => $item): ?>
          <a class="nav-link <?php echo $activeNav === $key ? 'nav-link--active' : ''; ?>" href="<?php echo h($item['href']); ?>">
            <?php echo h($item['label']); ?>
          </a>
        <?php endforeach; ?>
      </nav>

      <div class="sidebar-foot">
<<<<<<< HEAD
        <a class="logout-btn" href="?logout=1" title="Log out">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/>
            <polyline points="16 17 21 12 16 7"/>
            <line x1="21" y1="12" x2="9" y2="12"/>
          </svg>
          <span>Log out</span>
        </a>
=======
        <div class="gym-chip">
          <span class="gym-chip-dot" aria-hidden="true"></span>
          <span class="gym-chip-name"><?php echo $gym ? h($gym['gym_name']) : 'No gym linked'; ?></span>
        </div>
        <a class="logout-link" href="?logout=1">Log out</a>
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
      </div>
    </aside>

    <div class="main-col">

      <header class="topbar">
        <div class="topbar-inner">
          <h1 class="topbar-title"><?php echo h($pageTitle); ?></h1>
<<<<<<< HEAD
          <?php if ($gym): ?>
            <span class="topbar-gym" title="Your gym">
              <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <path d="M6.5 6.5v11M17.5 6.5v11M3 9.5v5M21 9.5v5M6.5 12h11"/>
              </svg>
              <span class="topbar-gym-name"><?php echo h($gym['gym_name']); ?></span>
            </span>
          <?php else: ?>
            <a class="topbar-gym topbar-gym--none" href="/mini-projectTEMP/fitCo/user/link-membership/link.php">No gym linked · Link now →</a>
          <?php endif; ?>
          <a class="topbar-logout" href="?logout=1" title="Log out" aria-label="Log out">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
              <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/>
            </svg>
          </a>
=======
          <span class="today"><?php echo date('D, j M · g:i A'); ?></span>
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
        </div>
      </header>

      <main class="page">

        <?php if ($flash): ?>
          <div class="flash flash--<?php echo h($flash['type']); ?> reveal"><?php echo h($flash['msg']); ?></div>
        <?php endif; ?>
