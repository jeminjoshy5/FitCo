<?php
session_start();
include("../../assets/db.php");

<<<<<<< HEAD
require_once __DIR__ . '/../../assets/locations.php';
$PLACES = array_filter(fitco_locations($con));   // managed by the admin (Admin -> Locations); districts with no places are hidden
$old = [];          // re-fill the form after a validation error
$formError = '';

if(isset($_POST['submit']))
{
    $gym_name         = trim($_POST['gym_name'] ?? '');
    $owner_name       = trim($_POST['owner_name'] ?? '');
    $gym_address      = trim($_POST['gym_address'] ?? '');
    $district         = trim($_POST['district'] ?? '');
    $place            = trim($_POST['place'] ?? '');
    $email            = trim($_POST['email'] ?? '');
    $mobile           = trim($_POST['mobile'] ?? '');
    $alt_mobile       = trim($_POST['alt_mobile'] ?? '');
    $password         = $_POST['password'] ?? '';
    $confirm_password = $_POST['confirm_password'] ?? '';
    $old = compact('gym_name', 'owner_name', 'gym_address', 'district', 'place', 'email', 'mobile', 'alt_mobile');

    // ---- Field validation (before touching the uploaded file) ----
    $mobile_n = v_mobile($mobile);
    $alt_n    = $alt_mobile === '' ? '' : v_mobile($alt_mobile);

    if (!v_len($gym_name, 2, 150) || !preg_match("/^[A-Za-z0-9][A-Za-z0-9 &.,'()\-]*$/", $gym_name)) {
        $formError = "Gym name must be 2-150 characters (letters, numbers, spaces and & . , ' ( ) - only).";
    } elseif (!v_name($owner_name)) {
        $formError = "Owner name: " . V_NAME_TITLE . ".";
    } elseif (!v_email($email)) {
        $formError = "Please enter a valid email address.";
    } elseif (!v_len($gym_address, 5, 300)) {
        $formError = "Gym address must be 5-300 characters.";
    } elseif (!isset($PLACES[$district])) {
        $formError = "Please select your district.";
    } elseif (!in_array($place, $PLACES[$district], true)) {
        $formError = "Please select a place in " . $district . ".";
    } elseif ($mobile_n === null) {
        $formError = "Mobile number: " . V_MOBILE_TITLE . ".";
    } elseif ($alt_n === null) {
        $formError = "Alternate mobile number: " . V_MOBILE_TITLE . ".";
    } elseif ($alt_n !== '' && $alt_n === $mobile_n) {
        $formError = "Alternate mobile number must be different from the main number.";
    } elseif (strlen($password) < 6 || strlen($password) > 64) {
        $formError = "Password must be 6-64 characters long.";
    } elseif ($password !== $confirm_password) {
        $formError = "Passwords do not match.";
    } else {
        $email_esc = mysqli_real_escape_string($con, $email);
        $result = mysqli_query($con, "SELECT gym_id FROM gym WHERE gym_email='$email_esc'");
        if ($result && mysqli_num_rows($result) > 0) {
            $formError = "Email already exists.";
        }
    }

    // ---- License upload (only once everything else is valid) ----
    $gym_license = '';
    if (!$formError) {
        if (isset($_FILES['gym_license']) && $_FILES['gym_license']['error'] === UPLOAD_ERR_OK) {
            $allowedExt  = ['pdf', 'jpg', 'jpeg', 'png'];
            $allowedMime = ['application/pdf', 'image/jpeg', 'image/png'];
            $ext  = strtolower(pathinfo($_FILES['gym_license']['name'], PATHINFO_EXTENSION));
            $mime = function_exists('mime_content_type') ? mime_content_type($_FILES['gym_license']['tmp_name']) : '';
            if (!in_array($ext, $allowedExt, true) || ($mime && !in_array($mime, $allowedMime, true))) {
                $formError = "License must be a PDF, JPG, or PNG file.";
            } elseif ($_FILES['gym_license']['size'] > 5 * 1024 * 1024) {
                $formError = "License file must be smaller than 5 MB.";
            } else {
                $uploadDir = __DIR__ . '/../../assets/uploads/';
                if (!is_dir($uploadDir)) { mkdir($uploadDir, 0755, true); }
                $storedName = 'license_' . bin2hex(random_bytes(8)) . '.' . $ext;
                if (move_uploaded_file($_FILES['gym_license']['tmp_name'], $uploadDir . $storedName)) {
                    $gym_license = $storedName;
                } else {
                    $formError = "Could not save the uploaded license. Please try again.";
                }
            }
        } elseif (isset($_FILES['gym_license']) && in_array($_FILES['gym_license']['error'], [UPLOAD_ERR_INI_SIZE, UPLOAD_ERR_FORM_SIZE], true)) {
            $formError = "License file is too large.";
        } else {
            $formError = "Please upload your gym license.";
        }
    }

    if (!$formError) {
=======
if(isset($_POST['submit']))
{
    $gym_name         = $_POST['gym_name'];
    $owner_name       = $_POST['owner_name'];
    $gym_address      = $_POST['gym_address'];
    $email            = $_POST['email'];
    $mobile           = $_POST['mobile'];
    $alt_mobile       = $_POST['alt_mobile'];
    $password         = $_POST['password'] ?? '';
    $confirm_password = $_POST['confirm_password'] ?? '';
$gym_license = '';
$licenseError = '';
if (isset($_FILES['gym_license']) && $_FILES['gym_license']['error'] === UPLOAD_ERR_OK) {
    $allowedExt = ['pdf', 'jpg', 'jpeg', 'png'];
    $ext = strtolower(pathinfo($_FILES['gym_license']['name'], PATHINFO_EXTENSION));
    if (!in_array($ext, $allowedExt, true)) {
        $licenseError = "License must be a PDF, JPG, or PNG file.";
    } else {
        $uploadDir = __DIR__ . '/../../assets/uploads/';
        if (!is_dir($uploadDir)) { mkdir($uploadDir, 0755, true); }
        $storedName = 'license_' . bin2hex(random_bytes(8)) . '.' . $ext;
        if (move_uploaded_file($_FILES['gym_license']['tmp_name'], $uploadDir . $storedName)) {
            $gym_license = $storedName;
        } else {
            $licenseError = "Could not save the uploaded license. Please try again.";
        }
    }
} else {
    $licenseError = "Please upload your gym license.";
}
    if($licenseError)
    {
      ?>
      <script src="/mini-projectTEMP/fitCo/assets/toast.js"></script>
      <script>
        document.addEventListener('DOMContentLoaded', function () {
          Toast.show(<?php echo json_encode($licenseError); ?>, "error");
        });
      </script>
      <?php
    }
    elseif(strlen($password) < 6)
    {
      ?>
      <script src="/mini-projectTEMP/fitCo/assets/toast.js"></script>
      <script>
        document.addEventListener('DOMContentLoaded', function () {
          Toast.show("Password must be at least 8 characters long.", "error");
        });
      </script>
      <?php
    }
    elseif($password !== $confirm_password)
    {
      ?>
      <script src="/mini-projectTEMP/fitCo/assets/toast.js"></script>
      <script>
        document.addEventListener('DOMContentLoaded', function () {
          Toast.show("Passwords do not match.", "error");
        });
      </script>
      <?php
    }
    else
    {
    // Check if email already exists
    $query = "SELECT * FROM gym WHERE gym_email='$email'";
    $result = mysqli_query($con, $query);

    if(mysqli_num_rows($result) > 0)
    {
      ?>
      <script src="/mini-projectTEMP/fitCo/assets/toast.js"></script>
      <script>
        document.addEventListener('DOMContentLoaded', function () {
          Toast.show("Email already exists.", "error");
        });
      </script>
      <?php
    }
    else
    {
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
        $_SESSION['signup'] = [
            'gym_name'    => $gym_name,
            'owner_name'  => $owner_name,
            'gym_address' => $gym_address,
<<<<<<< HEAD
            'district'    => $district,
            'place'       => $place,
            'email'       => $email,
            'mobile'      => $mobile_n,
            'alt_mobile'  => $alt_n,
            'gym_license' => $gym_license,
            'password'    => $password
        ];
        // Clear any leftover OTP state from a previous/abandoned signup attempt
        unset($_SESSION['otp'], $_SESSION['otp_time'], $_SESSION['otp_attempts']);
        $_SESSION['otp_type'] = "signup";
        header("Location: ../verify-otp/verify-otp.php");
        exit();
    }
}
if ($formError) {
    ?>
    <script src="/mini-projectTEMP/fitCo/assets/toast.js"></script>
    <script>
      document.addEventListener('DOMContentLoaded', function () {
        Toast.show(<?php echo json_encode($formError); ?>, "error");
      });
    </script>
    <?php
}
$o = function ($k) use ($old) { return htmlspecialchars($old[$k] ?? '', ENT_QUOTES); };
=======
            'email'       => $email,
            'mobile'      => $mobile,
            'alt_mobile'  => $alt_mobile,
            'gym_license' =>$gym_license,
            'password'    => $password
        ];
          // Clear any leftover OTP state from a previous/abandoned signup attempt
    unset($_SESSION['otp'], $_SESSION['otp_time'], $_SESSION['otp_attempts']);
$_SESSION['otp_type'] = "signup";
header("Location: ../verify-otp/verify-otp.php");
        exit();
    }
    }
}
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
?>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Sign Up — FITCO</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet">
<<<<<<< HEAD
<link rel="stylesheet" href="signup.css?v=<?php echo @filemtime(__DIR__ . '/signup.css'); ?>">
<link rel="stylesheet" href="/mini-projectTEMP/fitCo/assets/auth-polish.css?v=<?php echo @filemtime(__DIR__ . '/../../assets/auth-polish.css'); ?>">
=======
<link rel="stylesheet" href="signup.css">
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
</head>
<body>

  <div class="page">

    <section class="brand-side">
      <div class="brand">
        <span class="brand-mark" aria-hidden="true">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M7 20 L7 4 L17 4"/>
            <path d="M7 12 L14 12"/>
          </svg>
        </span>
        <span class="brand-name">FITCO</span>
      </div>

      <div class="brand-copy">
        <h1 class="reveal">List your gym<br>in one place.</h1>
        <p class="typewriter" id="brandSub" data-text="Verify your license, manage bookings, and start taking members — all from a single dashboard."></p>
      </div>

      <p class="brand-foot"></p>
    </section>

    <section class="panel">
      <form class="signup-form" action="" method="post" enctype="multipart/form-data" id="signupForm">
        <h2>Create your gym account</h2>
        <p class="sub">Tell us about your gym to get started.</p>

        <table>

          <tr>
            <td><label for="gym_name">Gym Name</label></td>
          </tr>
          <tr>
<<<<<<< HEAD
            <td><input type="text" id="gym_name" name="gym_name" placeholder="Enter Gym Name" value="<?php echo $o('gym_name'); ?>" minlength="2" maxlength="150" required></td>
=======
            <td><input type="text" id="gym_name" name="gym_name" placeholder="Enter Gym Name" required></td>
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
          </tr>

          <tr>
            <td><label for="owner_name">Owner Name</label></td>
          </tr>
          <tr>
<<<<<<< HEAD
            <td><input type="text" id="owner_name" name="owner_name" placeholder="Enter Owner Name" value="<?php echo $o('owner_name'); ?>" <?php echo v_name_attrs(); ?> required></td>
=======
            <td><input type="text" id="owner_name" name="owner_name" placeholder="Enter Owner Name" required></td>
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
          </tr>

          <tr>
            <td><label for="email">Email ID</label></td>
          </tr>
          <tr>
<<<<<<< HEAD
            <td><input type="email" id="email" name="email" placeholder="Enter Your Email" value="<?php echo $o('email'); ?>" maxlength="150" required></td>
=======
            <td><input type="email" id="email" name="email" placeholder="Enter Your Email" required></td>
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
          </tr>

          <tr>
            <td><label for="gym_address">Gym Address</label></td>
          </tr>
          <tr>
<<<<<<< HEAD
            <td><textarea id="gym_address" name="gym_address" rows="2" cols="30" placeholder="Enter Gym Address" minlength="5" maxlength="300" required><?php echo $o('gym_address'); ?></textarea></td>
          </tr>

          <tr>
            <td>
              <div class="two-col">
                <div>
                  <label for="district">District</label>
                  <select id="district" name="district" required>
                    <option value="">Select District</option>
                    <?php foreach (array_keys($PLACES) as $d): ?>
                      <option value="<?php echo htmlspecialchars($d); ?>" <?php echo ($old['district'] ?? '') === $d ? 'selected' : ''; ?>><?php echo htmlspecialchars($d); ?></option>
                    <?php endforeach; ?>
                  </select>
                </div>
                <div>
                  <label for="place">Place</label>
                  <select id="place" name="place" required <?php echo empty($old['district']) ? 'disabled' : ''; ?>>
                    <option value=""><?php echo empty($old['district']) ? 'Select district first' : 'Select Place'; ?></option>
                    <?php if (!empty($old['district']) && isset($PLACES[$old['district']])): foreach ($PLACES[$old['district']] as $pl): ?>
                      <option value="<?php echo htmlspecialchars($pl); ?>" <?php echo ($old['place'] ?? '') === $pl ? 'selected' : ''; ?>><?php echo htmlspecialchars($pl); ?></option>
                    <?php endforeach; endif; ?>
                  </select>
                </div>
              </div>
            </td>
=======
            <td><textarea id="gym_address" name="gym_address" rows="2" cols="30" placeholder="Enter Gym Address" required></textarea></td>
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
          </tr>

          <tr>
            <td><label for="mobile">Mobile Number</label></td>
          </tr>
          <tr>
<<<<<<< HEAD
            <td><input id="mobile" name="mobile" placeholder="Enter Mobile Number" value="<?php echo $o('mobile'); ?>" <?php echo v_mobile_attrs(); ?> required></td>
=======
            <td><input type="tel" id="mobile" name="mobile" placeholder="Enter Mobile Number" maxlength="15" required></td>
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
          </tr>

          <tr>
            <td><label for="alt_mobile">Alternate Mobile Number</label></td>
          </tr>
          <tr>
<<<<<<< HEAD
            <td><input id="alt_mobile" name="alt_mobile" placeholder="Enter Alternate Mobile Number" value="<?php echo $o('alt_mobile'); ?>" <?php echo v_mobile_attrs(); ?>></td>
=======
            <td><input type="tel" id="alt_mobile" name="alt_mobile" placeholder="Enter Alternate Mobile Number" maxlength="15"></td>
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
          </tr>

          <tr>
            <td><label for="password">Password</label></td>
          </tr>
          <tr>
            <td>
              <div class="pass-field">
<<<<<<< HEAD
                <input type="password" id="password" name="password" placeholder="Create a Password" minlength="6" maxlength="64" required>
=======
                <input type="password" id="password" name="password" placeholder="Create a Password" minlength="6" required>
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
              </div>
            </td>
          </tr>

          <tr>
            <td><label for="confirm_password">Confirm Password</label></td>
          </tr>
          <tr>
            <td>
              <div class="pass-field">
                <input type="password" id="confirm_password" name="confirm_password" placeholder="Re-enter Password" minlength="6" required>
              </div>
              <p class="field-hint" id="passHint"></p>
            </td>
          </tr>

          <tr>
            <td><label for="license">Gym License</label></td>
          </tr>
          <tr>
            <td><input type="file" id="license" name="gym_license" accept=".pdf,.jpg,.jpeg,.png" required></td>
          </tr>

          <tr>
            <td>
              <input type="hidden" name="submit" value="1">
              <button type="submit" id="registerBtn">
                <span class="btn-label">Register Gym</span>
                <span class="btn-spinner" aria-hidden="true"></span>
              </button>
            </td>
          </tr>

        </table>

        <a class="signup-link" href="../login/login.php">Already have an account? <strong>Log in</strong></a>
      </form>
    </section>

  </div>

  <script>
    (function(){
      var reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
      var el = document.getElementById('brandSub');
      var text = el.getAttribute('data-text');

      if (reduce) {
        el.textContent = text;
        return;
      }

      el.classList.add('typing');
      var i = 0;
      function type(){
        el.textContent = text.slice(0, i);
        i++;
        if (i <= text.length) {
          setTimeout(type, 20);
        } else {
          el.classList.remove('typing');
        }
      }
      setTimeout(type, 650); // start once the header has settled in
    })();
  </script>

<<<<<<< HEAD

  <script>
    // District -> Place dropdown
    (function(){
      var PLACES = <?php echo json_encode($PLACES, JSON_HEX_TAG | JSON_HEX_AMP); ?>;
      var d = document.getElementById('district');
      var p = document.getElementById('place');
      d.addEventListener('change', function(){
        var list = PLACES[d.value] || [];
        p.innerHTML = '';
        var first = document.createElement('option');
        first.value = '';
        first.textContent = !d.value ? 'Select district first' : (list.length ? 'Select Place' : 'No places added yet');
        p.appendChild(first);
        list.forEach(function(name){
          var o = document.createElement('option');
          o.value = name; o.textContent = name;
          p.appendChild(o);
        });
        p.disabled = !list.length;
      });
    })();
  </script>
=======
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
  <script>
    // Show/hide password toggles
    (function(){
      var toggles = document.querySelectorAll('.pass-toggle');
      toggles.forEach(function(btn){
        btn.addEventListener('click', function(){
          var input = document.getElementById(btn.getAttribute('data-target'));
          var showing = input.type === 'text';
          input.type = showing ? 'password' : 'text';
          btn.classList.toggle('is-visible', !showing);
          btn.setAttribute('aria-pressed', String(!showing));
          btn.setAttribute('aria-label', showing ? 'Show password' : 'Hide password');
        });
      });
    })();

    // Live "passwords match" feedback on the confirm field
    (function(){
      var pass    = document.getElementById('password');
      var confirm = document.getElementById('confirm_password');
      var hint    = document.getElementById('passHint');

      function check(){
        if (!confirm.value) {
          hint.textContent = '';
          hint.classList.remove('is-error');
          return;
        }
        if (pass.value !== confirm.value) {
          hint.textContent = "Passwords don't match";
          hint.classList.add('is-error');
        } else {
          hint.textContent = '';
          hint.classList.remove('is-error');
        }
      }

      pass.addEventListener('input', check);
      confirm.addEventListener('input', check);
    })();
  </script>

  <script>
    // Loading state on the submit button — stays until the browser
    // navigates away to verify-otp.php (or the page reloads with an error).
    (function(){
      var form = document.getElementById('signupForm');
      var btn  = document.getElementById('registerBtn');
      var submitting = false;

      form.addEventListener('submit', function(e){
        // Let native validation (required fields etc.) show its own UI first.
        if (!form.checkValidity()) return;

        if (submitting) {
          e.preventDefault();
          return;
        }

        submitting = true;
        btn.classList.add('is-loading');
        // Not using the `disabled` attribute here: a disabled submit button
        // can be dropped from the form data in some browsers, and we rely
        // on the hidden "submit" field instead, so pointer-events in CSS
        // handles blocking a second click.
      });

      // If the page is restored from bfcache (e.g. user hits back after
      // a server-side validation error), reset the button.
      window.addEventListener('pageshow', function(){
        submitting = false;
        btn.classList.remove('is-loading');
      });
    })();
  </script>

</body>
</html>