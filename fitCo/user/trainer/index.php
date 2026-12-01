<?php
require __DIR__ . "/../includes/bootstrap.php";

$pageTitle = 'Trainer';
$activeNav = 'trainer';

if (!$member) {
    header("Location: /mini-projectTEMP/fitCo/user/link-membership/link.php");
    exit();
}

$trainer = null;
if (!empty($member['trainer_id'])) {
    $r = mysqli_query($con, "SELECT * FROM trainers WHERE trainer_id=" . (int) $member['trainer_id']);
    if ($r && mysqli_num_rows($r) > 0) { $trainer = mysqli_fetch_assoc($r); }
}

require __DIR__ . "/../includes/layout-top.php";
?>

<div class="section-head reveal">
  <div>
    <h2>Your trainer</h2>
    <p class="section-sub">Assigned by <?php echo h($gym['gym_name']); ?>.</p>
  </div>
</div>

<section class="panels">

  <div class="panel-card reveal" style="animation-delay:0.05s">
    <div class="panel-head"><h2>Profile</h2></div>
    <?php if ($trainer): ?>
      <ul class="list">
        <li class="list-row">
          <div class="list-main"><span class="list-name"><?php echo h($trainer['full_name']); ?></span><span class="list-sub"><?php echo h($trainer['specialization'] ?: 'Trainer'); ?></span></div>
          <span class="badge <?php echo $trainer['status'] === 'active' ? 'badge--success' : ''; ?>"><?php echo h(ucfirst($trainer['status'])); ?></span>
        </li>
        <li class="list-row">
          <div class="list-main"><span class="list-name">Phone</span><span class="list-sub"><?php echo $trainer['phone'] ? h($trainer['phone']) : 'Not shared'; ?></span></div>
        </li>
        <li class="list-row">
          <div class="list-main"><span class="list-name">Email</span><span class="list-sub"><?php echo $trainer['email'] ? h($trainer['email']) : 'Not shared'; ?></span></div>
        </li>
      </ul>
    <?php else: ?>
      <p class="section-sub">No trainer assigned yet. Ask your gym's front desk to assign one.</p>
    <?php endif; ?>
  </div>

</section>

<?php require __DIR__ . "/../includes/layout-bottom.php"; ?>
