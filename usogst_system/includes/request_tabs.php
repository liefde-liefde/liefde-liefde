<?php
/**
 * Tab bar + New/All filter shared by admin/requests.php (pending), admin/approved.php and admin/denied.php.
 * Expects: $pdo, $activeTab ('pending' | 'approved' | 'denied') and $filter ('new' | 'all').
 * "New" = a pending request submitted in the last 7 days, or an approved/denied request decided in the last 7 days.
 */
$rtCounts = ['pending' => ['new' => 0, 'all' => 0], 'approved' => ['new' => 0, 'all' => 0], 'denied' => ['new' => 0, 'all' => 0]];
try {
    $rtRows = $pdo->query("SELECT status, COUNT(*) AS all_cnt,
            SUM(CASE WHEN (status = 'pending' AND datereq >= DATE_SUB(CURDATE(), INTERVAL 7 DAY))
                       OR (status <> 'pending' AND approved_at >= DATE_SUB(NOW(), INTERVAL 7 DAY))
                     THEN 1 ELSE 0 END) AS new_cnt
        FROM solicitation_requests GROUP BY status")->fetchAll();
    foreach ($rtRows as $rtRow) {
        if (isset($rtCounts[$rtRow['status']])) {
            $rtCounts[$rtRow['status']] = ['new' => (int)$rtRow['new_cnt'], 'all' => (int)$rtRow['all_cnt']];
        }
    }
} catch (Throwable $e) { /* counts are only a convenience */ }

$rtSelf = basename($_SERVER['PHP_SELF']);
$rtTabs = [
    'pending'  => ['requests.php', 'fa-clock-rotate-left', 'Pending'],
    'approved' => ['approved.php', 'fa-file-circle-check', 'Approved'],
    'denied'   => ['denied.php',   'fa-file-circle-xmark', 'Denied'],
];
?>
<div class="req-bar">
    <div class="req-tabs">
        <?php foreach ($rtTabs as $key => $t): ?>
            <a href="<?= $t[0] ?>" class="req-tab <?= $activeTab === $key ? 'active' : '' ?>">
                <i class="fa-solid <?= $t[1] ?>"></i> <?= $t[2] ?>
                <span class="req-count"><?= $rtCounts[$key]['all'] ?></span>
            </a>
        <?php endforeach; ?>
    </div>
    <div class="req-filter" title="New = last 7 days">
        <a href="<?= $rtSelf ?>?filter=new" class="req-chip <?= $filter === 'new' ? 'active' : '' ?>">New <span class="req-count"><?= $rtCounts[$activeTab]['new'] ?></span></a>
        <a href="<?= $rtSelf ?>?filter=all" class="req-chip <?= $filter === 'all' ? 'active' : '' ?>">All <span class="req-count"><?= $rtCounts[$activeTab]['all'] ?></span></a>
    </div>
</div>
