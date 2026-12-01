<?php
// Membership history now lives on the Membership page itself (right-hand column).
header("Location: index.php#history", true, 301);
exit();
