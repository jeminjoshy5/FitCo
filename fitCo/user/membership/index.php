<?php
require __DIR__ . "/../includes/bootstrap.php";

$pageTitle = 'Membership';
$activeNav = 'membership';

if (!$member) {
    header("Location: /mini-projectTEMP/fitCo/user/link-membership/link.php");
    exit();
}

$membership = null;
$daysLeft   = null;
$q = "SELECT mm.*, mp.plan_name, mp.price, mp.description, mp.duration_days
      FROM memberships mm
      JOIN membership_plans mp ON mp.plan_id = mm.plan_id
      WHERE mm.member_id=$member_id
      ORDER BY mm.start_date DESC, mm.membership_id DESC
      LIMIT 1";
$r = mysqli_query($con, $q);
if ($r && mysqli_num_rows($r) > 0) {
    $membership = mysqli_fetch_assoc($r);
    $daysLeft = days_until($membership['end_date']);
}

<<<<<<< HEAD
// Full history (shown on the right), newest first
$history = [];
$r = mysqli_query($con, "SELECT mm.membership_id, mm.start_date, mm.end_date, mm.status, mm.is_renewal,
                                mp.plan_name, mp.price,
                                (SELECT p.amount FROM payments p WHERE p.membership_id = mm.membership_id ORDER BY p.payment_id DESC LIMIT 1) AS paid_amount,
                                (SELECT p.status FROM payments p WHERE p.membership_id = mm.membership_id ORDER BY p.payment_id DESC LIMIT 1) AS pay_status
                         FROM memberships mm
                         JOIN membership_plans mp ON mp.plan_id = mm.plan_id
                         WHERE mm.member_id=$member_id
                         ORDER BY mm.start_date DESC, mm.membership_id DESC");
while ($r && $row = mysqli_fetch_assoc($r)) { $history[] = $row; }
$totalPaid = 0;
foreach ($history as $hrow) { if ($hrow['pay_status'] === 'paid') $totalPaid += (float) $hrow['paid_amount']; }
=======
$historyCount = 0;
$r = mysqli_query($con, "SELECT COUNT(*) c FROM memberships WHERE member_id=$member_id");
$historyCount = (int) (mysqli_fetch_assoc($r)['c'] ?? 0);
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29

require __DIR__ . "/../includes/layout-top.php";
?>

<div class="section-head reveal">
  <div>
    <h2>Your membership</h2>
    <p class="section-sub">Plan, benefits, and renewal status at <?php echo h($gym['gym_name']); ?>.</p>
  </div>
<<<<<<< HEAD
=======
  <?php if ($historyCount > 0): ?>
    <a class="btn" href="history.php">Membership history</a>
  <?php endif; ?>
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
</div>

<?php if (!$membership): ?>

  <div class="panel-card reveal" style="animation-delay:0.05s">
    <div class="panel-head"><h2>No active plan</h2></div>
    <p class="section-sub" style="margin-bottom:14px;">You don't have a membership plan yet. Pick one to get started.</p>
    <a class="btn btn--primary" href="renew.php">Choose a plan</a>
  </div>

<?php else: ?>

  <?php if ($daysLeft <= 7): ?>
  <div class="alert-banner reveal">
    <span>
      <?php if ($daysLeft < 0): ?>
        Your membership expired <?php echo abs($daysLeft); ?> day<?php echo abs($daysLeft) == 1 ? '' : 's'; ?> ago.
      <?php else: ?>
        Your membership expires in <?php echo $daysLeft; ?> day<?php echo $daysLeft == 1 ? '' : 's'; ?>.
      <?php endif; ?>
    </span>
    <a href="renew.php?membership_id=<?php echo (int) $membership['membership_id']; ?>">Renew now →</a>
  </div>
  <?php endif; ?>

<<<<<<< HEAD
  <section class="split-2">
=======
  <section class="panels">

>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
    <div class="panel-card reveal" style="animation-delay:0.1s">
      <div class="panel-head">
        <h2><?php echo h($membership['plan_name']); ?></h2>
        <span class="badge <?php echo ($membership['status'] === 'active' && $daysLeft >= 0) ? 'badge--success' : ($daysLeft < 0 ? 'badge--error' : 'badge--warn'); ?>">
          <?php echo h(ucfirst($daysLeft < 0 ? 'expired' : $membership['status'])); ?>
        </span>
      </div>
      <ul class="list">
        <li class="list-row">
          <div class="list-main"><span class="list-name">Price</span><span class="list-sub"><?php echo fmt_money($membership['price']); ?> / <?php echo (int) $membership['duration_days']; ?> days</span></div>
        </li>
        <li class="list-row">
          <div class="list-main"><span class="list-name">Benefits</span><span class="list-sub"><?php echo $membership['description'] ? h($membership['description']) : 'Standard access'; ?></span></div>
        </li>
        <li class="list-row">
          <div class="list-main"><span class="list-name">Start date</span><span class="list-sub"><?php echo fmt_date($membership['start_date']); ?></span></div>
        </li>
        <li class="list-row">
          <div class="list-main"><span class="list-name">Expiry date</span><span class="list-sub"><?php echo fmt_date($membership['end_date']); ?></span></div>
        </li>
        <li class="list-row">
          <div class="list-main"><span class="list-name">Days remaining</span><span class="list-sub"><?php echo max($daysLeft, 0); ?> day<?php echo max($daysLeft, 0) == 1 ? '' : 's'; ?></span></div>
        </li>
      </ul>
      <div class="form-actions" style="margin-top:16px;">
        <a class="btn btn--primary" href="renew.php?membership_id=<?php echo (int) $membership['membership_id']; ?>">Renew membership</a>
      </div>
    </div>

<<<<<<< HEAD
    <div class="panel-card reveal" id="history" style="animation-delay:0.14s">
      <div class="panel-head">
        <div>
          <h2>Membership history</h2>
          <p class="section-sub"><?php echo count($history); ?> period<?php echo count($history) === 1 ? '' : 's'; ?> · <?php echo fmt_money($totalPaid); ?> paid in total</p>
        </div>
      </div>
      <ol class="timeline">
        <?php foreach ($history as $i => $hm):
              $isCurrent = (int) $hm['membership_id'] === (int) $membership['membership_id'];
              $hmExpired = $hm['status'] === 'expired' || days_until($hm['end_date']) < 0;
              $badge = $hm['status'] === 'cancelled' ? ['Cancelled', ''] : ($hmExpired ? ['Expired', 'badge--error'] : ['Active', 'badge--success']);
        ?>
          <li class="timeline-item <?php echo $isCurrent ? 'is-current' : ''; ?>">
            <span class="timeline-dot" aria-hidden="true"></span>
            <div class="timeline-body">
              <div class="timeline-top">
                <span class="timeline-title"><?php echo h($hm['plan_name']); ?></span>
                <span class="badge <?php echo $badge[1]; ?>"><?php echo $badge[0]; ?></span>
              </div>
              <span class="timeline-sub"><?php echo fmt_date($hm['start_date']); ?> → <?php echo fmt_date($hm['end_date']); ?></span>
              <span class="timeline-sub">
                <?php echo $hm['is_renewal'] ? 'Renewal' : 'First membership'; ?> ·
                <?php echo fmt_money($hm['paid_amount'] ?? $hm['price']); ?><?php echo $hm['pay_status'] === 'pending' ? ' (payment pending)' : ''; ?>
              </span>
            </div>
          </li>
        <?php endforeach; ?>
      </ol>
    </div>

=======
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
  </section>

<?php endif; ?>

<?php require __DIR__ . "/../includes/layout-bottom.php"; ?>
