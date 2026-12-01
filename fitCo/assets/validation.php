<?php
// ---------------------------------------------------------------------
// FITCO — shared input validation (used by every module)
// ---------------------------------------------------------------------
// Each check returns true/false, or a cleaned value / null when invalid.
// Matching HTML attributes (pattern/min/max/title) live in V_* constants
// and v_attr_* helpers so the browser and the server enforce the same rules.
// ---------------------------------------------------------------------

if (!function_exists('v_mobile')) {

// Indian mobile: 10 digits starting 6-9, optional +91 / 91 / 0 prefix,
// spaces or dashes allowed while typing.
define('V_MOBILE_PATTERN', '^(\+91[\-\s]?|91[\-\s]?|0)?[6-9][0-9]{4}[\-\s]?[0-9]{5}$');
define('V_MOBILE_TITLE', 'Enter a valid 10-digit Indian mobile number (starts with 6, 7, 8 or 9), e.g. 9876543210 or +91 98765 43210');

// Names: letters, spaces, dot, apostrophe, hyphen. 2-100 chars.
define('V_NAME_PATTERN', "^[A-Za-z][A-Za-z .'\-]{1,99}$");
define('V_NAME_TITLE', 'Use letters only (spaces, dot, apostrophe and hyphen allowed), 2-100 characters');

/** Returns the number normalised as +91XXXXXXXXXX, or null if invalid. */
function v_mobile($s) {
    $s = trim((string) $s);
    if ($s === '') return null;
    $digits = preg_replace('/[\s\-()]/', '', $s);
    if (!preg_match('/^(?:\+91|91|0)?([6-9][0-9]{9})$/', $digits, $m)) return null;
    return '+91' . $m[1];
}

function v_name($s) {
    return (bool) preg_match('/' . str_replace('/', '\/', V_NAME_PATTERN) . '/', trim((string) $s));
}

function v_email($s) {
    $s = trim((string) $s);
    return $s !== '' && strlen($s) <= 150 && filter_var($s, FILTER_VALIDATE_EMAIL) !== false;
}

/** True only for a real calendar date in Y-m-d format (rejects 2026-02-30 etc.). */
function v_date($s) {
    $s = (string) $s;
    if (!preg_match('/^(\d{4})-(\d{2})-(\d{2})$/', $s, $m)) return false;
    return checkdate((int) $m[2], (int) $m[3], (int) $m[1]);
}

/** Date of birth: real date, not in the future, age between $minAge and $maxAge. */
function v_dob($s, $minAge = 10, $maxAge = 100) {
    if (!v_date($s)) return false;
    $dob = new DateTime($s);
    $today = new DateTime('today');
    if ($dob > $today) return false;
    $age = $dob->diff($today)->y;
    return $age >= $minAge && $age <= $maxAge;
}

/** Date within [today + $minDays, today + $maxDays] (negative = past). */
function v_date_within($s, $minDays, $maxDays) {
    if (!v_date($s)) return false;
    $d = new DateTime($s);
    $min = (new DateTime('today'))->modify(($minDays >= 0 ? '+' : '') . $minDays . ' days');
    $max = (new DateTime('today'))->modify(($maxDays >= 0 ? '+' : '') . $maxDays . ' days');
    return $d >= $min && $d <= $max;
}

/** Y-m-d for today + $days, for HTML min/max attributes. */
function v_day($days = 0) {
    return date('Y-m-d', strtotime(($days >= 0 ? '+' : '') . $days . ' days'));
}

/** min/max attributes for a date-of-birth <input type="date">. */
function v_dob_attrs($minAge = 10, $maxAge = 100) {
    $max = date('Y-m-d', strtotime("-$minAge years"));
    $min = date('Y-m-d', strtotime("-$maxAge years"));
    return 'min="' . $min . '" max="' . $max . '" title="Age must be between ' . $minAge . ' and ' . $maxAge . ' years"';
}

/** pattern/title/etc. attributes for a mobile <input>. */
function v_mobile_attrs() {
    return 'type="tel" inputmode="tel" maxlength="16" pattern="' . htmlspecialchars(V_MOBILE_PATTERN, ENT_QUOTES)
         . '" title="' . htmlspecialchars(V_MOBILE_TITLE, ENT_QUOTES) . '"';
}

/** pattern/title attributes for a person-name <input>. */
function v_name_attrs() {
    return 'maxlength="100" pattern="' . htmlspecialchars(V_NAME_PATTERN, ENT_QUOTES)
         . '" title="' . htmlspecialchars(V_NAME_TITLE, ENT_QUOTES) . '"';
}

/** Length check on trimmed text. */
function v_len($s, $min, $max) {
    $n = mb_strlen(trim((string) $s));
    return $n >= $min && $n <= $max;
}

}
