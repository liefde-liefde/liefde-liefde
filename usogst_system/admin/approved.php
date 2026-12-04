<?php
/**
 * Admin: View Approved Requests
 * Students returned solicitation letter of an org — manage returns & funds
 */

$activeTab = 'approved';
$filter = (($_GET['filter'] ?? 'all') === 'new') ? 'new' : 'all';
$pageTitle = 'Approved Requests';
$pageHeader = 'Approved Solicitation Requests';
$pageSubtitle = 'Manage approved drives, track student returned solicitation letters, and log collected funds.';

require_once __DIR__ . '/../config/auth.php';
require_once __DIR__ . '/../includes/students.php';
require_login('admin');
ensure_student_columns($pdo);

// Fetch all approved requests
$newOnly = $filter === 'new' ? "AND r.approved_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)" : "";
$stmt = $pdo->query("SELECT r.*, o.org_name, o.acronym, o.president, o.adviser, o.email
                     FROM solicitation_requests r 
                     JOIN organizations o ON r.org_id = o.id 
                     WHERE r.status = 'approved' $newOnly
                     ORDER BY r.approved_at DESC");
$approvedRequests = $stmt->fetchAll();

// Fetch returns grouped by request_id
$retStmt = $pdo->query("SELECT ret.*, r.control_no AS request_control_no, r.event_name, o.acronym 
                        FROM solicitation_returns ret 
                        JOIN solicitation_requests r ON ret.request_id = r.id 
                        JOIN organizations o ON r.org_id = o.id
                        ORDER BY ret.id DESC");
$allReturns = $retStmt->fetchAll();

// Group returns by request_id
$returnsByRequest = [];
foreach ($allReturns as $ret) {
    $returnsByRequest[$ret['request_id']][] = $ret;
}
// Not yet audited goes on top, discrepancies next, already audited drops to the bottom
$auditRank = ['pending_audit' => 0, 'discrepancy' => 1, 'audited' => 2];
foreach ($returnsByRequest as $rid => $list) {
    usort($list, function ($x, $y) use ($auditRank) {
        $rx = $auditRank[$x['audit_status']] ?? 0;
        $ry = $auditRank[$y['audit_status']] ?? 0;
        return $rx === $ry ? ($y['id'] <=> $x['id']) : ($rx <=> $ry);
    });
    $returnsByRequest[$rid] = $list;
}

// Header outputs HTML, so it is included only after all redirects/POST handling.
require_once __DIR__ . '/../includes/header.php';
?>

<?php require __DIR__ . '/../includes/request_tabs.php'; ?>

<!-- KPI Row -->
<?php
$totalApproved = count($approvedRequests);
$totalReturned = 0; $totalFunds = 0;
foreach ($allReturns as $r) {
    if ($r['papers_returned'] === 'yes') { $totalReturned++; $totalFunds += $r['amount_collected']; }
}
?>
<div class="kpi-grid" style="grid-template-columns: repeat(auto-fit,minmax(200px,1fr)); margin-bottom:24px;">
    <div class="kpi-card">
        <div class="kpi-info"><h3><?= $totalApproved ?></h3><p>Approved Drives</p></div>
        <div class="kpi-icon icon-forest"><i class="fa-solid fa-file-circle-check"></i></div>
    </div>
    <div class="kpi-card">
        <div class="kpi-info"><h3><?= count($allReturns) ?></h3><p>Student Solicitors Tracked</p></div>
        <div class="kpi-icon icon-blue"><i class="fa-solid fa-users"></i></div>
    </div>
    <div class="kpi-card">
        <div class="kpi-info"><h3><?= $totalReturned ?></h3><p>Papers Returned</p></div>
        <div class="kpi-icon icon-lime"><i class="fa-solid fa-clipboard-check"></i></div>
    </div>
    <div class="kpi-card">
        <div class="kpi-info"><h3>PHP <?= number_format($totalFunds, 2) ?></h3><p>Total Funds Collected</p></div>
        <div class="kpi-icon icon-yellow"><i class="fa-solid fa-coins"></i></div>
    </div>
</div>

<!-- Approved Requests List -->
<?php if (empty($approvedRequests)): ?>
    <div class="card">
        <div class="card-body" style="text-align:center; padding:40px; color:var(--text-muted);">
            <i class="fa-solid fa-inbox" style="font-size:2.5rem; margin-bottom:10px; display:block;"></i>
            <?= $filter === 'new' ? 'No newly approved requests (last 7 days). <a href="approved.php?filter=all">Show all approved</a>' : 'No approved solicitation requests found.' ?>
        </div>
    </div>
<?php else: ?>
    <?php foreach ($approvedRequests as $req): ?>
    <?php $returns = $returnsByRequest[$req['id']] ?? []; ?>
    <div class="card" style="margin-bottom:28px;">
        <div class="card-header" style="background: linear-gradient(135deg,#f4fbf3,#e8f5e6);">
            <div>
                <span class="control-pill" style="font-family:monospace; font-weight:700; background:#e4f5df; color:var(--forest-green); border:1px solid var(--lemon-lime); padding:4px 10px; border-radius:4px;"><?= htmlspecialchars($req['control_no']) ?></span>
                <strong style="margin-left:12px; font-size:1.02rem;"><?= htmlspecialchars($req['org_name']) ?></strong>
                <span class="badge badge-approved" style="margin-left:8px;"><i class="fa-solid fa-check"></i> Approved</span>
            </div>
        </div>
        <div class="card-body" style="padding:18px 24px 10px;">
            <div style="display:flex; gap:24px; flex-wrap:wrap; font-size:0.88rem; margin-bottom:14px;">
                <span><strong>Event:</strong> <?= htmlspecialchars($req['event_name']) ?></span>
                <span><strong>Tentative Amount:</strong> PHP <?= number_format($req['target_amount'],2) ?></span>
                <span><strong>Approved by:</strong> <?= htmlspecialchars($req['approved_by'] ?? 'N/A') ?></span>
                <span><strong>Approved at:</strong> <?= htmlspecialchars($req['approved_at'] ?? 'N/A') ?></span>
            </div>
            <?php if (!empty($req['admin_remarks'])): ?>
            <div style="background:#f9fbf8; border-left:3px solid var(--lemon-lime); padding:8px 14px; border-radius:4px; font-size:0.85rem; margin-bottom:14px; color:#444;">
                <strong>Admin Remarks:</strong> <?= htmlspecialchars($req['admin_remarks']) ?>
            </div>
            <?php endif; ?>

            <!-- Return Records Table -->
            <?php if (empty($returns)): ?>
                <p style="color:var(--text-muted); font-size:0.88rem; padding:10px 0;"><i class="fa-solid fa-clock"></i> No student return records yet for this drive.</p>
            <?php else: ?>
            <div class="table-responsive">
                <table class="custom-table" style="font-size:0.87rem;">
                    <thead>
                        <tr>
                            <th>Student Solicitor</th>
                            <th>Papers Returned?</th>
                            <th>Date Returned</th>
                            <th>Amount Collected</th>
                            <th>Receipt No.</th>
                            <th>Photo Proof</th>
                            <th>Audit Status</th>
                            <th>Remarks</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach ($returns as $ret): $isAudited = $ret['audit_status'] === 'audited'; ?>
                        <tr style="<?= $isAudited ? 'opacity:.7;' : ($ret['audit_status'] === 'pending_audit' ? 'background:#fffbea;' : '') ?>">
                            <td>
                                <strong><?= htmlspecialchars($ret['student_name']) ?></strong><br>
                                <small style="color:var(--text-muted);"><?= htmlspecialchars($ret['student_id'] ?? 'N/A') ?></small>
                                <?php if (!empty($ret['control_no'])): ?><br><span class="control-pill" style="font-size:.72rem;"><?= htmlspecialchars($ret['control_no']) ?></span><?php endif; ?>
                            </td>
                            <td>
                                <?php if ($ret['papers_returned'] === 'yes'): ?>
                                    <span class="badge badge-approved"><i class="fa-solid fa-check"></i> Yes</span>
                                <?php else: ?>
                                    <span class="badge badge-pending"><i class="fa-solid fa-clock"></i> No</span>
                                <?php endif; ?>
                            </td>
                            <td><?= htmlspecialchars($ret['date_returned'] ?? '—') ?></td>
                            <td><strong style="color:var(--forest-green);">PHP <?= number_format($ret['amount_collected'],2) ?></strong></td>
                            <td><?= htmlspecialchars($ret['receipt_no'] ?? '—') ?></td>
                            <td>
                                <?php if (!empty($ret['proof_photo'])): $pu = '../assets/uploads/return_proofs/' . rawurlencode(basename($ret['proof_photo'])); ?>
                                    <a href="<?= htmlspecialchars($pu) ?>" target="_blank" title="Open photo"><img src="<?= htmlspecialchars($pu) ?>" alt="Proof" style="width:48px; height:48px; object-fit:cover; border-radius:6px; border:1px solid var(--border-color);"></a>
                                <?php else: ?>—<?php endif; ?>
                            </td>
                            <td>
                                <?php
                                $as = $ret['audit_status'];
                                $cls = $as === 'audited' ? 'badge-approved' : ($as === 'discrepancy' ? 'badge-denied' : 'badge-pending');
                                ?>
                                <span class="badge <?= $cls ?>"><?= htmlspecialchars(str_replace('_',' ',$as)) ?></span>
                            </td>
                            <td style="font-size:0.82rem; max-width:180px;"><?= htmlspecialchars($ret['remarks'] ?? '—') ?></td>
                        </tr>
                        <?php endforeach; ?>
                    </tbody>
                </table>
            </div>
            <?php endif; ?>
        </div>
    </div>
    <?php endforeach; ?>
<?php endif; ?>

<?php require_once __DIR__ . '/../includes/footer.php'; ?>