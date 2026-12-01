<?php
require __DIR__ . "/../includes/bootstrap.php";

$pageTitle = 'Locations';
$activeNav = 'locations';

// Names: letters/numbers with spaces . - ' ( ) — e.g. "North Paravur", "Sulthan Bathery"
function loc_name_ok($s, $min, $max) {
    return v_len($s, $min, $max) && preg_match("/^[A-Za-z][A-Za-z0-9 .'()\-]*$/", $s);
}

$selected = (int) ($_GET['district'] ?? 0);
$errors = [];

// ---------------- Actions ----------------
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $action = $_POST['action'] ?? '';

    if ($action === 'add_district') {
        $name = preg_replace('/\s+/', ' ', trim($_POST['district_name'] ?? ''));
        if (!loc_name_ok($name, 2, 50)) {
            $errors[] = "District name must be 2-50 characters (letters, numbers, spaces and . - ' ( ) only).";
        } else {
            $n = esc($con, $name);
            if (mysqli_num_rows(mysqli_query($con, "SELECT district_id FROM districts WHERE name='$n'")) > 0) {
                $errors[] = "District \"$name\" already exists.";
            } else {
                mysqli_query($con, "INSERT INTO districts (name) VALUES ('$n')");
                flash_set('success', "District \"$name\" added. Now add its places.");
                header("Location: index.php?district=" . mysqli_insert_id($con));
                exit();
            }
        }
    }

    if ($action === 'add_place') {
        $did  = (int) ($_POST['district_id'] ?? 0);
        $name = preg_replace('/\s+/', ' ', trim($_POST['place_name'] ?? ''));
        $d = mysqli_fetch_assoc(mysqli_query($con, "SELECT name FROM districts WHERE district_id=$did"));
        if (!$d) {
            $errors[] = "Select a district first.";
        } elseif (!loc_name_ok($name, 2, 100)) {
            $errors[] = "Place name must be 2-100 characters (letters, numbers, spaces and . - ' ( ) only).";
        } else {
            $n = esc($con, $name);
            if (mysqli_num_rows(mysqli_query($con, "SELECT place_id FROM places WHERE district_id=$did AND name='$n'")) > 0) {
                $errors[] = "\"$name\" is already in {$d['name']}.";
            } else {
                mysqli_query($con, "INSERT INTO places (district_id, name) VALUES ($did, '$n')");
                flash_set('success', "Added \"$name\" to {$d['name']}.");
                header("Location: index.php?district=$did");
                exit();
            }
        }
        $selected = $did;
    }

    if ($action === 'delete_place') {
        $pid = (int) ($_POST['place_id'] ?? 0);
        $row = mysqli_fetch_assoc(mysqli_query($con, "SELECT p.name, p.district_id, d.name AS district FROM places p JOIN districts d USING(district_id) WHERE p.place_id=$pid"));
        if ($row) {
            $used = (int) mysqli_fetch_assoc(mysqli_query($con, "SELECT COUNT(*) c FROM gym WHERE gym_district='" . esc($con, $row['district']) . "' AND gym_place='" . esc($con, $row['name']) . "'"))['c'];
            if ($used > 0) {
                flash_set('error', "\"{$row['name']}\" is used by $used gym" . ($used > 1 ? 's' : '') . " and can't be removed.");
            } else {
                mysqli_query($con, "DELETE FROM places WHERE place_id=$pid");
                flash_set('success', "Removed \"{$row['name']}\".");
            }
            header("Location: index.php?district={$row['district_id']}");
            exit();
        }
    }

    if ($action === 'delete_district') {
        $did = (int) ($_POST['district_id'] ?? 0);
        $row = mysqli_fetch_assoc(mysqli_query($con, "SELECT name FROM districts WHERE district_id=$did"));
        if ($row) {
            $used = (int) mysqli_fetch_assoc(mysqli_query($con, "SELECT COUNT(*) c FROM gym WHERE gym_district='" . esc($con, $row['name']) . "'"))['c'];
            if ($used > 0) {
                flash_set('error', "{$row['name']} has $used registered gym" . ($used > 1 ? 's' : '') . " and can't be removed.");
                header("Location: index.php?district=$did");
            } else {
                mysqli_query($con, "DELETE FROM districts WHERE district_id=$did");   // its places go with it (ON DELETE CASCADE)
                flash_set('success', "District \"{$row['name']}\" and its places were removed.");
                header("Location: index.php");
            }
            exit();
        }
    }
}

// ---------------- Data ----------------
$districts = [];
$r = mysqli_query($con, "SELECT d.district_id, d.name,
                                (SELECT COUNT(*) FROM places p WHERE p.district_id = d.district_id) AS place_count,
                                (SELECT COUNT(*) FROM gym g WHERE g.gym_district = d.name) AS gym_count
                         FROM districts d ORDER BY d.name");
while ($r && $row = mysqli_fetch_assoc($r)) { $districts[] = $row; }

if (!$selected && $districts) $selected = (int) $districts[0]['district_id'];
$current = null;
foreach ($districts as $d) { if ((int) $d['district_id'] === $selected) $current = $d; }

$places = [];
if ($current) {
    $dn = esc($con, $current['name']);
    $r = mysqli_query($con, "SELECT p.place_id, p.name,
                                    (SELECT COUNT(*) FROM gym g WHERE g.gym_district='$dn' AND g.gym_place = p.name) AS gym_count
                             FROM places p WHERE p.district_id = $selected ORDER BY p.name");
    while ($r && $row = mysqli_fetch_assoc($r)) { $places[] = $row; }
}
$totalPlaces = array_sum(array_column($districts, 'place_count'));

require __DIR__ . "/../includes/layout-top.php";
?>

<div class="section-head reveal">
  <div>
    <h2>Districts &amp; places</h2>
    <p class="section-sub"><?php echo count($districts); ?> districts · <?php echo (int) $totalPlaces; ?> places — these fill the District and Place dropdowns on the gym registration form.</p>
  </div>
</div>

<?php if ($errors): ?>
  <div class="flash flash--error reveal"><?php echo implode('<br>', array_map('h', $errors)); ?></div>
<?php endif; ?>

<div class="loc-grid">

  <!-- Districts -->
  <section class="panel-card reveal" style="animation-delay:0.04s">
    <div class="panel-head"><h2>Districts</h2></div>

    <form class="inline-form" method="post">
      <input type="hidden" name="action" value="add_district">
      <label class="sr-only" for="district_name">New district</label>
      <input class="input" id="district_name" name="district_name" placeholder="Add a district…" minlength="2" maxlength="50"
             pattern="[A-Za-z][A-Za-z0-9 .'\(\)\-]*" title="Letters, numbers, spaces and . - ' ( ) only" required
             value="<?php echo h(($_POST['action'] ?? '') === 'add_district' ? ($_POST['district_name'] ?? '') : ''); ?>">
      <button class="btn btn--primary" type="submit">Add</button>
    </form>

    <?php if (!$districts): ?>
      <p class="list-empty">No districts yet — add the first one above.</p>
    <?php else: ?>
      <nav class="loc-list" aria-label="Districts">
        <?php foreach ($districts as $d): ?>
          <a class="loc-item <?php echo (int) $d['district_id'] === $selected ? 'is-active' : ''; ?>" href="?district=<?php echo (int) $d['district_id']; ?>">
            <span class="loc-item-name"><?php echo h($d['name']); ?></span>
            <span class="loc-item-meta"><?php echo (int) $d['place_count']; ?> place<?php echo (int) $d['place_count'] === 1 ? '' : 's'; ?><?php echo $d['gym_count'] ? ' · ' . (int) $d['gym_count'] . ' gym' . ($d['gym_count'] > 1 ? 's' : '') : ''; ?></span>
          </a>
        <?php endforeach; ?>
      </nav>
    <?php endif; ?>
  </section>

  <!-- Places in the selected district -->
  <section class="panel-card reveal" style="animation-delay:0.08s">
    <?php if (!$current): ?>
      <div class="panel-head"><h2>Places</h2></div>
      <p class="list-empty">Select or add a district to manage its places.</p>
    <?php else: ?>
      <div class="panel-head">
        <div>
          <h2><?php echo h($current['name']); ?></h2>
          <p class="section-sub"><?php echo count($places); ?> place<?php echo count($places) === 1 ? '' : 's'; ?> · <?php echo (int) $current['gym_count']; ?> registered gym<?php echo (int) $current['gym_count'] === 1 ? '' : 's'; ?></p>
        </div>
        <?php if ((int) $current['gym_count'] === 0): ?>
          <form method="post" onsubmit="return confirm('Remove <?php echo h(addslashes($current['name'])); ?> and all of its places?');">
            <input type="hidden" name="action" value="delete_district">
            <input type="hidden" name="district_id" value="<?php echo (int) $current['district_id']; ?>">
            <button class="btn btn--sm btn--danger" type="submit">Remove district</button>
          </form>
        <?php endif; ?>
      </div>

      <form class="inline-form" method="post">
        <input type="hidden" name="action" value="add_place">
        <input type="hidden" name="district_id" value="<?php echo (int) $current['district_id']; ?>">
        <label class="sr-only" for="place_name">New place in <?php echo h($current['name']); ?></label>
        <input class="input" id="place_name" name="place_name" placeholder="Add a place in <?php echo h($current['name']); ?>…" minlength="2" maxlength="100"
               pattern="[A-Za-z][A-Za-z0-9 .'\(\)\-]*" title="Letters, numbers, spaces and . - ' ( ) only" required
               value="<?php echo h(($_POST['action'] ?? '') === 'add_place' ? ($_POST['place_name'] ?? '') : ''); ?>">
        <button class="btn btn--primary" type="submit">Add place</button>
      </form>

      <?php if (!$places): ?>
        <p class="list-empty">No places in <?php echo h($current['name']); ?> yet. Gyms can't pick this district until you add at least one.</p>
      <?php else: ?>
        <ul class="chip-list">
          <?php foreach ($places as $p): ?>
            <li class="chip">
              <span><?php echo h($p['name']); ?></span>
              <?php if ((int) $p['gym_count'] > 0): ?>
                <span class="chip-count" title="Registered gyms in this place"><?php echo (int) $p['gym_count']; ?> gym<?php echo (int) $p['gym_count'] > 1 ? 's' : ''; ?></span>
              <?php else: ?>
                <form method="post">
                  <input type="hidden" name="action" value="delete_place">
                  <input type="hidden" name="place_id" value="<?php echo (int) $p['place_id']; ?>">
                  <button class="chip-remove" type="submit" aria-label="Remove <?php echo h($p['name']); ?>" title="Remove">
                    <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" aria-hidden="true"><path d="M18 6 6 18M6 6l12 12"/></svg>
                  </button>
                </form>
              <?php endif; ?>
            </li>
          <?php endforeach; ?>
        </ul>
        <p class="hint">Places used by a registered gym show a count and can't be removed.</p>
      <?php endif; ?>
    <?php endif; ?>
  </section>

</div>

<?php require __DIR__ . "/../includes/layout-bottom.php"; ?>
