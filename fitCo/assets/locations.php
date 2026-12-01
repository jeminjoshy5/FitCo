<?php
// Districts & places managed by the admin (Admin -> Locations).
// Returns ['District' => ['Place', ...], ...] sorted A-Z; districts with
// no places are included (with an empty list) so the UI can say so.
if (!function_exists('fitco_locations')) {
function fitco_locations($con) {
    $out = [];
    $r = mysqli_query($con, "SELECT d.name AS district, p.name AS place
                             FROM districts d LEFT JOIN places p ON p.district_id = d.district_id
                             ORDER BY d.name, p.name");
    while ($r && $row = mysqli_fetch_assoc($r)) {
        if (!isset($out[$row['district']])) $out[$row['district']] = [];
        if ($row['place'] !== null) $out[$row['district']][] = $row['place'];
    }
    return $out;
}
}
