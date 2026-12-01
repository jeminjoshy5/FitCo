<?php
require __DIR__ . "/../includes/bootstrap.php";

$pageTitle = 'Edit Profile';
$activeNav = 'profile';

$errors = [];

// ---- Save personal details ----
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['save_details'])) {
    $full_name  = trim($_POST['full_name'] ?? '');
    $email      = trim($_POST['email'] ?? '');
    $mobile     = trim($_POST['mobile'] ?? '');
    $address    = trim($_POST['address'] ?? '');
    $ec_name    = trim($_POST['emergency_contact_name'] ?? '');
    $ec_phone   = trim($_POST['emergency_contact_phone'] ?? '');

    if (!v_name($full_name)) $errors[] = "Full name: " . V_NAME_TITLE . ".";
    $mobile_n = v_mobile($mobile);
    if ($mobile_n === null) $errors[] = "Mobile: " . V_MOBILE_TITLE . ".";
    if (!v_email($email)) $errors[] = "Enter a valid email address.";
    if (!v_len($address, 0, 300)) $errors[] = "Address must be 300 characters or fewer.";
    if ($ec_name !== '' && !v_name($ec_name)) $errors[] = "Emergency contact name: " . V_NAME_TITLE . ".";
    $ec_phone_n = null;
    if ($ec_phone !== '') {
        $ec_phone_n = v_mobile($ec_phone);
        if ($ec_phone_n === null) $errors[] = "Emergency contact phone: " . V_MOBILE_TITLE . ".";
        elseif ($mobile_n !== null && $ec_phone_n === $mobile_n) $errors[] = "Emergency contact phone must be different from your own mobile number.";
    }
    if (($ec_name === '') !== ($ec_phone === '')) $errors[] = "Enter both the emergency contact name and phone, or leave both empty.";

    // Email doubles as the login + gym-linking key — keep it unique.
    if (!$errors) {
        $email_esc = esc($con, $email);
        $r = mysqli_query($con, "SELECT user_id FROM users WHERE email='$email_esc' AND user_id != $user_id");
        if ($r && mysqli_num_rows($r) > 0) $errors[] = "That email is already used by another account.";
    }

    if (!$errors) {
        $fn = esc($con, $full_name);
        $em = esc($con, $email);
        $mb = esc($con, $mobile_n);
        $ad = esc($con, $address);
        $ecn = esc($con, $ec_name);
        $ecp = esc($con, (string) $ec_phone_n);

        $sql = "UPDATE users SET full_name='$fn', email='$em', mobile='$mb', address='$ad',
                emergency_contact_name=" . ($ecn !== '' ? "'$ecn'" : "NULL") . ",
                emergency_contact_phone=" . ($ecp !== '' ? "'$ecp'" : "NULL") . "
                WHERE user_id=$user_id";

        if (mysqli_query($con, $sql)) {
            $_SESSION['user']['full_name'] = $full_name;
            $_SESSION['user']['email']     = $email;
            flash_set('success', 'Profile updated.');
            header("Location: index.php");
            exit();
        } else {
            $errors[] = "Update failed: " . mysqli_error($con);
        }
    }
}

// ---- Change password (separate form) ----
$pwErrors = [];
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['change_password'])) {
    $current = $_POST['current_password'] ?? '';
    $new     = $_POST['new_password'] ?? '';
    $confirm = $_POST['confirm_password'] ?? '';

    if ($current !== $user['password']) {
        $pwErrors[] = "Current password is incorrect.";
    }
    if (strlen($new) < 6) {
        $pwErrors[] = "New password must be at least 6 characters.";
    }
    if ($new !== $confirm) {
        $pwErrors[] = "New password and confirmation don't match.";
    }

    if (!$pwErrors) {
        $new_esc = mysqli_real_escape_string($con, $new);
        mysqli_query($con, "UPDATE users SET password='$new_esc' WHERE user_id=$user_id");
        flash_set('success', 'Password changed.');
        header("Location: edit.php");
        exit();
    }
}

// ---- Deactivate account (separate form) ----
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['deactivate'])) {
    mysqli_query($con, "UPDATE users SET status='inactive' WHERE user_id=$user_id");
    session_unset();
    session_destroy();
    header("Location: /mini-projectTEMP/fitCo/user-auth/login/login.php?deactivated=1");
    exit();
}

require __DIR__ . "/../includes/layout-top.php";
?>

<div class="section-head reveal">
  <div>
    <h2>Edit profile</h2>
    <p class="section-sub">Update your details and account settings.</p>
  </div>
  <a class="btn" href="index.php">← Back to profile</a>
</div>

<?php if (!empty($errors)): ?>
  <div class="flash flash--error reveal"><?php echo implode('<br>', array_map('h', $errors)); ?></div>
<?php endif; ?>

<section class="panels">

  <div class="panel-card reveal" style="animation-delay:0.05s">
    <div class="panel-head"><h2>Personal information</h2></div>
    <form class="form-card" method="post">
      <div class="field-row">
        <div class="field">
          <label for="full_name">Full name *</label>
          <input class="input" type="text" id="full_name" name="full_name" value="<?php echo h($_POST['full_name'] ?? $user['full_name']); ?>" <?php echo v_name_attrs(); ?> required>
        </div>
        <div class="field">
          <label for="mobile">Mobile *</label>
          <input class="input" <?php echo v_mobile_attrs(); ?> id="mobile" name="mobile" value="<?php echo h($_POST['mobile'] ?? $user['mobile']); ?>" required>
        </div>
      </div>
      <div class="field">
        <label for="email">Email *</label>
        <input class="input" type="email" id="email" name="email" maxlength="150" value="<?php echo h($_POST['email'] ?? $user['email']); ?>" required>
      </div>
      <div class="field">
        <label for="address">Address</label>
        <textarea class="input" id="address" name="address" rows="2" maxlength="300"><?php echo h($_POST['address'] ?? $user['address'] ?? ''); ?></textarea>
      </div>
      <div class="field-row">
        <div class="field">
          <label for="emergency_contact_name">Emergency contact name</label>
          <input class="input" type="text" id="emergency_contact_name" name="emergency_contact_name" <?php echo v_name_attrs(); ?> value="<?php echo h($_POST['emergency_contact_name'] ?? $user['emergency_contact_name'] ?? ''); ?>">
        </div>
        <div class="field">
          <label for="emergency_contact_phone">Emergency contact phone</label>
          <input class="input" <?php echo v_mobile_attrs(); ?> id="emergency_contact_phone" name="emergency_contact_phone" value="<?php echo h($_POST['emergency_contact_phone'] ?? $user['emergency_contact_phone'] ?? ''); ?>">
        </div>
      </div>
      <button type="submit" name="save_details" value="1" class="btn btn--primary">Save changes</button>
    </form>
  </div>

  <div class="panel-card reveal" style="animation-delay:0.15s">
    <div class="panel-head"><h2>Change password</h2></div>
    <?php if (!empty($pwErrors)): ?>
      <div class="flash flash--error"><?php echo implode('<br>', array_map('h', $pwErrors)); ?></div>
    <?php endif; ?>
    <form class="form-card" method="post">
      <div class="field">
        <label for="current_password">Current password</label>
        <input class="input" type="password" id="current_password" name="current_password" required>
      </div>
      <div class="field-row">
        <div class="field">
          <label for="new_password">New password</label>
          <input class="input" type="password" id="new_password" name="new_password" minlength="6" maxlength="64" required>
        </div>
        <div class="field">
          <label for="confirm_password">Confirm new password</label>
          <input class="input" type="password" id="confirm_password" name="confirm_password" minlength="6" required>
        </div>
      </div>
      <button type="submit" name="change_password" value="1" class="btn btn--primary">Change password</button>
    </form>
  </div>

  <div class="panel-card reveal" style="animation-delay:0.2s">
    <div class="panel-head"><h2>Account</h2></div>
    <p class="section-sub" style="margin-bottom:14px;">
      Deactivating logs you out and hides your account. Your gym membership
      history is kept, and you can ask your gym or support to reactivate it.
    </p>
    <form method="post" onsubmit="return confirm('Deactivate your account? You will be logged out immediately.');">
      <button type="submit" name="deactivate" value="1" class="btn btn--danger">Deactivate account</button>
    </form>
  </div>

</section>

<?php require __DIR__ . "/../includes/layout-bottom.php"; ?>
