<?php
require __DIR__ . "/../includes/bootstrap.php";
$pageTitle = 'Trainers';
$activeNav = 'trainers';

$errors = [];

if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['add_trainer'])) {
    $full_name = trim($_POST['full_name'] ?? '');
    $email = trim($_POST['email'] ?? '');
    $phone = trim($_POST['phone'] ?? '');
    $spec = trim($_POST['specialization'] ?? '');

<<<<<<< HEAD
    if (!v_name($full_name)) $errors[] = "Trainer name: " . V_NAME_TITLE . ".";
    if ($phone !== '') {
        $phone_n = v_mobile($phone);
        if ($phone_n === null) $errors[] = "Phone: " . V_MOBILE_TITLE . ".";
        else $phone = $phone_n;
    }
    if ($email !== '' && !v_email($email)) $errors[] = "Enter a valid email address.";
    if (!v_len($spec, 0, 100)) $errors[] = "Specialization must be 100 characters or fewer.";
    if ($email !== '' && !$errors) {
        $r = mysqli_query($con, "SELECT trainer_id FROM trainers WHERE gym_id=$gym_id AND email='" . esc($con, $email) . "'");
        if ($r && mysqli_num_rows($r) > 0) $errors[] = "A trainer with that email already exists.";
    }
=======
    if ($full_name === '') $errors[] = "Trainer name is required.";
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29

    if (empty($errors)) {
        $fn = esc($con, $full_name);
        $em = esc($con, $email);
        $ph = esc($con, $phone);
        $sp = esc($con, $spec);
        mysqli_query($con, "INSERT INTO trainers (gym_id, full_name, email, phone, specialization, status)
                             VALUES ($gym_id, '$fn', " . ($em !== '' ? "'$em'" : "NULL") . ", " . ($ph !== '' ? "'$ph'" : "NULL") . ", '$sp', 'active')");
        flash_set('success', 'Trainer added.');
        header("Location: index.php");
        exit();
    }
}

if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['toggle_id'])) {
    $tid = (int) $_POST['toggle_id'];
    $row = mysqli_fetch_assoc(mysqli_query($con, "SELECT status FROM trainers WHERE trainer_id=$tid AND gym_id=$gym_id"));
    if ($row) {
        $new = $row['status'] === 'active' ? 'inactive' : 'active';
        mysqli_query($con, "UPDATE trainers SET status='$new' WHERE trainer_id=$tid AND gym_id=$gym_id");
        flash_set('success', "Trainer marked $new.");
    }
    header("Location: index.php");
    exit();
}

$trainers = [];
$r = mysqli_query($con, "SELECT tr.*, (SELECT COUNT(*) FROM members me WHERE me.trainer_id = tr.trainer_id) AS member_count
                          FROM trainers tr WHERE tr.gym_id=$gym_id ORDER BY tr.status DESC, tr.full_name");
while ($row = mysqli_fetch_assoc($r)) { $trainers[] = $row; }

require __DIR__ . "/../includes/layout-top.php";
?>

<div class="section-head reveal">
  <div>
    <h2>Trainers</h2>
    <p class="section-sub">Staff you can assign to members and workout plans.</p>
  </div>
</div>

<?php if (!empty($errors)): ?>
  <div class="flash flash--error reveal"><?php echo implode('<br>', array_map('h', $errors)); ?></div>
<?php endif; ?>

<div class="panels" style="grid-template-columns:1fr 1.4fr;">
  <div class="panel-card reveal">
    <div class="panel-head"><h2>Add a trainer</h2></div>
    <form method="post">
      <input type="hidden" name="add_trainer" value="1">
      <div class="field">
        <label for="full_name">Name *</label>
<<<<<<< HEAD
        <input class="input" type="text" id="full_name" name="full_name" value="<?php echo h($_POST['full_name'] ?? ''); ?>" <?php echo v_name_attrs(); ?> required>
      </div>
      <div class="field">
        <label for="specialization">Specialization</label>
        <input class="input" type="text" id="specialization" name="specialization" maxlength="100" value="<?php echo h($_POST['specialization'] ?? ''); ?>" placeholder="e.g. Strength, Yoga, CrossFit">
=======
        <input class="input" type="text" id="full_name" name="full_name" required>
      </div>
      <div class="field">
        <label for="specialization">Specialization</label>
        <input class="input" type="text" id="specialization" name="specialization" placeholder="e.g. Strength, Yoga, CrossFit">
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
      </div>
      <div class="field-row">
        <div class="field">
          <label for="phone">Phone</label>
<<<<<<< HEAD
          <input class="input" <?php echo v_mobile_attrs(); ?> id="phone" name="phone" value="<?php echo h($_POST['phone'] ?? ''); ?>">
        </div>
        <div class="field">
          <label for="email">Email</label>
          <input class="input" type="email" id="email" name="email" maxlength="150" value="<?php echo h($_POST['email'] ?? ''); ?>">
=======
          <input class="input" type="text" id="phone" name="phone">
        </div>
        <div class="field">
          <label for="email">Email</label>
          <input class="input" type="email" id="email" name="email">
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
        </div>
      </div>
      <div class="form-actions">
        <button class="btn btn--primary" type="submit">Add trainer</button>
      </div>
    </form>
  </div>

  <div class="table-wrap reveal" style="animation-delay:0.05s">
    <?php if (empty($trainers)): ?>
      <div class="empty-state">No trainers yet.</div>
    <?php else: ?>
    <table class="data">
      <thead><tr><th>Name</th><th>Specialization</th><th>Contact</th><th>Members</th><th>Status</th><th></th></tr></thead>
      <tbody>
        <?php foreach ($trainers as $t): ?>
          <tr>
            <td class="table-name"><?php echo h($t['full_name']); ?></td>
            <td><?php echo h($t['specialization'] ?: '—'); ?></td>
            <td class="table-sub"><?php echo h($t['phone'] ?: $t['email'] ?: '—'); ?></td>
            <td><?php echo (int) $t['member_count']; ?></td>
            <td><span class="badge <?php echo $t['status'] === 'active' ? 'badge--success' : ''; ?>"><?php echo h(ucfirst($t['status'])); ?></span></td>
<<<<<<< HEAD
            <td class="actions-cell"><div class="row-actions">
=======
            <td class="row-actions">
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
              <form method="post">
                <input type="hidden" name="toggle_id" value="<?php echo (int) $t['trainer_id']; ?>">
                <button type="submit" style="border:none;background:none;text-decoration:underline;color:var(--muted);cursor:pointer;font-size:12.5px;">
                  <?php echo $t['status'] === 'active' ? 'Deactivate' : 'Activate'; ?>
                </button>
              </form>
<<<<<<< HEAD
            </div></td>
=======
            </td>
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
          </tr>
        <?php endforeach; ?>
      </tbody>
    </table>
    <?php endif; ?>
  </div>
</div>

<?php require __DIR__ . "/../includes/layout-bottom.php"; ?>
