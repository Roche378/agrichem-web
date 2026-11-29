<?php
session_start();
require __DIR__ . '/db.php';
$cfg = require __DIR__ . '/config.php';
if (!isset($_SERVER['PHP_AUTH_USER']) || !hash_equals($cfg['admin_user'], $_SERVER['PHP_AUTH_USER']) || !hash_equals($cfg['admin_pass'], $_SERVER['PHP_AUTH_PW'] ?? '')) {
    header('WWW-Authenticate: Basic realm="AgriChem admin"');
    http_response_code(401);
    exit('Sign in required.');
}
if (empty($_SESSION['csrf'])) $_SESSION['csrf'] = bin2hex(random_bytes(16));
$csrf = $_SESSION['csrf'];
$pdo = db();

// Change an order's delivery status. Cancelling returns the stock.
if ($_SERVER['REQUEST_METHOD'] === 'POST' && ($_POST['action'] ?? '') === 'status') {
    if (!hash_equals($csrf, $_POST['csrf'] ?? '')) { http_response_code(400); exit('Session expired. Go back and try again.'); }
    $id = $_POST['order'] ?? '';
    $new = $_POST['status'] ?? '';
    if (in_array($new, ['Pending', 'Delivered', 'Cancelled'], true)) {
        $pdo->beginTransaction();
        $cur = $pdo->prepare("SELECT `Delivery Status` FROM Orders WHERE `Order ID` = ? FOR UPDATE");
        $cur->execute([$id]);
        $was = $cur->fetchColumn();
        if ($was !== false && $was !== 'Cancelled' && $was !== $new) {
            $pdo->prepare("UPDATE Orders SET `Delivery Status` = ? WHERE `Order ID` = ?")->execute([$new, $id]);
            if ($new === 'Cancelled') {
                $pdo->prepare("UPDATE Products p JOIN `Order Details` d ON d.`Product ID` = p.`Product ID` SET p.`Quantity In Stock` = p.`Quantity In Stock` + d.`Quantity Ordered` WHERE d.`Order ID` = ?")->execute([$id]);
            }
        }
        $pdo->commit();
    }
    header('Location: admin.php?t=orders&order=' . urlencode($id));
    exit;
}

$tabs = ['overview' => 'Overview', 'products' => 'Products', 'orders' => 'Orders', 'customers' => 'Customers', 'suppliers' => 'Suppliers', 'staff' => 'Staff'];
$t = isset($tabs[$_GET['t'] ?? '']) ? $_GET['t'] : 'overview';
$q = trim($_GET['q'] ?? '');
$like = '%' . $q . '%';

function rows(string $sql, array $args = []): array { $s = db()->prepare($sql); $s->execute($args); return $s->fetchAll(); }
function one(string $sql, array $args = []) { $s = db()->prepare($sql); $s->execute($args); return $s->fetchColumn(); }
function table(array $heads, array $rows, array $num = []): string {
    if (!$rows) return '<div class="empty">Nothing matches. Clear the search or pick another filter.</div>';
    $o = '<div class="scroll"><table><thead><tr>';
    foreach ($heads as $i => $x) $o .= '<th' . (in_array($i, $num) ? ' class="n"' : '') . '>' . h($x) . '</th>';
    $o .= '</tr></thead><tbody>';
    foreach ($rows as $r) { $o .= '<tr>'; foreach ($r as $i => $c) $o .= '<td' . (in_array($i, $num) ? ' class="n"' : '') . '>' . $c . '</td>'; $o .= '</tr>'; }
    return $o . '</tbody></table></div>';
}
function search(string $q, string $t, string $ph, string $extra = ''): string {
    return '<form class="tools" method="get"><input type="hidden" name="t" value="' . h($t) . '">' . $extra . '<input type="search" name="q" value="' . h($q) . '" placeholder="' . h($ph) . '" aria-label="' . h($ph) . '"><button class="btn">Search</button></form>';
}
?>
<!DOCTYPE html>
<html lang="en"><head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>AgriChem Africa admin</title>
<link rel="icon" href="logo.svg" type="image/svg+xml">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:wght@500;700&family=Public+Sans:wght@400;500;600&display=swap">
<link rel="stylesheet" href="style.css">
</head><body>
<header class="top"><div class="wrap"><a class="brand" href="admin.php"><img src="logo.svg" alt="AgriChem Africa Ltd logo"><span><b>AgriChem Africa Limited</b><small>Agrochemicals · Foliar fertilizers · Seeds · Greenhouse polythene sheeting · Crop protection and irrigation solutions</small></span></a>
<nav><?php foreach ($tabs as $k => $v): ?><a href="?t=<?= $k ?>" <?= $k === $t ? 'aria-current="page"' : '' ?>><?= $v ?></a><?php endforeach; ?></nav></div></header>
<main class="wrap">
<?php if ($cfg['admin_pass'] === 'change-me'): ?><div class="notice">Change <b>admin_pass</b> in config.php before putting this site online.</div><?php endif; ?>
<?php
if ($t === 'overview') {
    $stock = one("SELECT SUM(`Unit Price` * `Quantity In Stock`) FROM Products");
    $rev = one("SELECT SUM(d.`Quantity Ordered` * d.`Unit Price At Order`) FROM `Order Details` d JOIN Orders o ON o.`Order ID` = d.`Order ID` WHERE o.`Delivery Status` = 'Delivered'");
    $cnt = array_column(rows("SELECT `Delivery Status` s, COUNT(*) c FROM Orders GROUP BY `Delivery Status`"), 'c', 's');
    $low = rows("SELECT `Product Name` n, `Quantity In Stock` s FROM Products WHERE `Quantity In Stock` < 60 ORDER BY s");
    $top = rows("SELECT p.`Product Name` n, SUM(d.`Quantity Ordered` * d.`Unit Price At Order`) v FROM `Order Details` d JOIN Orders o ON o.`Order ID` = d.`Order ID` JOIN Products p ON p.`Product ID` = d.`Product ID` WHERE o.`Delivery Status` <> 'Cancelled' GROUP BY p.`Product ID`, p.`Product Name` ORDER BY v DESC LIMIT 5");
    echo '<div class="stats"><div class="stat"><b>' . one("SELECT COUNT(*) FROM Products") . '</b><span>Products</span></div><div class="stat"><b>' . kes($stock) . '</b><span>Value of stock on hand</span></div><div class="stat"><b>' . kes($rev) . '</b><span>Delivered orders</span></div><div class="stat"><b>' . (int)($cnt['Pending'] ?? 0) . '</b><span>Orders pending</span></div></div>';
    echo '<div class="panel"><h2>Orders by delivery status</h2>';
    foreach (['Delivered', 'Pending', 'Cancelled'] as $s) echo '<div class="mini"><span class="' . $s . '">' . $s . '</span><span>' . (int)($cnt[$s] ?? 0) . '</span></div>';
    echo '</div><div class="two"><div class="panel"><h2>Low stock (under 60 units)</h2>';
    foreach ($low as $r) echo '<div class="mini"><span>' . h($r['n']) . '</span><span class="low">' . (int)$r['s'] . ' left</span></div>';
    echo '</div><div class="panel"><h2>Top products by sales value</h2>';
    foreach ($top as $r) echo '<div class="mini"><span>' . h($r['n']) . '</span><span>' . kes($r['v']) . '</span></div>';
    echo '</div></div>';
} elseif ($t === 'products') {
    $r = rows("SELECT p.`Product ID` id, p.`Product Name` n, p.`Category` c, p.`Unit Of Measure` u, p.`Unit Price` pr, p.`Quantity In Stock` s, s.`Supplier Name` sn FROM Products p LEFT JOIN Suppliers s ON s.`Supplier ID` = p.`Supplier ID` WHERE CONCAT_WS(' ', p.`Product Name`, p.`Category`, s.`Supplier Name`) LIKE ? ORDER BY p.`Product ID`", [$like]);
    echo search($q, $t, 'Search by name, category or supplier');
    echo table(['ID', 'Product', 'Category', 'Pack size', 'Unit price', 'In stock', 'Supplier'], array_map(fn($x) => [h($x['id']), '<b>' . h($x['n']) . '</b>', h($x['c']), h($x['u']), kes($x['pr']), '<span class="' . ($x['s'] < 60 ? 'low' : '') . '">' . number_format($x['s']) . '</span>', h($x['sn'])], $r), [4, 5]);
} elseif ($t === 'orders') {
    $order = $_GET['order'] ?? '';
    if ($order !== '') {
        $o = rows("SELECT o.`Order ID` id, o.`Order Date` dt, o.`Delivery Status` st, c.`Customer Name` cn, c.`Phone Number` ph, c.`Location` loc, e.`Full Name` en FROM Orders o LEFT JOIN Customers c ON c.`Customer ID` = o.`Customer ID` LEFT JOIN Employees e ON e.`Employee ID` = o.`Employee ID` WHERE o.`Order ID` = ?", [$order])[0] ?? null;
        if ($o) {
            $L = rows("SELECT p.`Product Name` n, d.`Quantity Ordered` q, d.`Unit Price At Order` pr FROM `Order Details` d JOIN Products p ON p.`Product ID` = d.`Product ID` WHERE d.`Order ID` = ?", [$order]);
            $sum = array_sum(array_map(fn($x) => $x['q'] * $x['pr'], $L));
            echo '<p><a href="?t=orders">← All orders</a></p><div class="panel"><h2>Order ' . h($o['id']) . '</h2><p>' . h(date('j M Y', strtotime($o['dt']))) . ' · <span class="' . h($o['st']) . '">' . h($o['st']) . '</span><br>' . h($o['cn']) . ', ' . h($o['loc']) . ' · ' . h($o['ph']) . '<br>Handled by: ' . h($o['en'] ?: 'Web order, not yet assigned') . '</p>';
            echo $L ? table(['Product', 'Qty', 'Price at order', 'Line total'], array_map(fn($x) => [h($x['n']), number_format($x['q']), kes($x['pr']), kes($x['q'] * $x['pr'])], $L), [1, 2, 3]) . '<p class="n"><b>Total ' . kes($sum) . '</b></p>' : '<div class="empty">No line items recorded for this order.</div>';
            if ($o['st'] !== 'Cancelled') {
                echo '<form method="post" class="tools"><input type="hidden" name="csrf" value="' . h($csrf) . '"><input type="hidden" name="action" value="status"><input type="hidden" name="order" value="' . h($o['id']) . '"><select name="status" aria-label="Delivery status" style="max-width:200px">';
                foreach (['Pending', 'Delivered', 'Cancelled'] as $s) echo '<option' . ($s === $o['st'] ? ' selected' : '') . '>' . $s . '</option>';
                echo '</select><button class="btn">Save status</button></form><small class="muted">Cancelling an order puts its items back in stock and cannot be undone here.</small>';
            }
            echo '</div>';
        } else echo '<div class="empty">Order not found. <a href="?t=orders">Back to all orders</a></div>';
    } else {
        $st = $_GET['status'] ?? 'All';
        $w = ['(o.`Order ID` LIKE ? OR c.`Customer Name` LIKE ? OR e.`Full Name` LIKE ?)']; $a = [$like, $like, $like];
        if (in_array($st, ['Pending', 'Delivered', 'Cancelled'], true)) { $w[] = 'o.`Delivery Status` = ?'; $a[] = $st; }
        $r = rows("SELECT o.`Order ID` id, o.`Order Date` dt, c.`Customer Name` cn, e.`Full Name` en, o.`Delivery Status` st, COALESCE(SUM(d.`Quantity Ordered` * d.`Unit Price At Order`), 0) tot FROM Orders o LEFT JOIN Customers c ON c.`Customer ID` = o.`Customer ID` LEFT JOIN Employees e ON e.`Employee ID` = o.`Employee ID` LEFT JOIN `Order Details` d ON d.`Order ID` = o.`Order ID` WHERE " . implode(' AND ', $w) . " GROUP BY o.`Order ID`, o.`Order Date`, c.`Customer Name`, e.`Full Name`, o.`Delivery Status` ORDER BY o.`Order Date` DESC, o.`Order ID`", $a);
        echo search($q, $t, 'Search by order, customer or staff member', '<input type="hidden" name="status" value="' . h($st) . '">');
        echo '<div class="chips">'; foreach (['All', 'Pending', 'Delivered', 'Cancelled'] as $s) echo '<a class="chip" href="?' . h(http_build_query(['t' => 'orders', 'status' => $s, 'q' => $q])) . '"' . ($s === $st ? ' aria-current="true"' : '') . '>' . $s . '</a>'; echo '</div>';
        echo table(['Order', 'Date', 'Customer', 'Handled by', 'Status', 'Total'], array_map(fn($x) => ['<a href="?t=orders&order=' . urlencode($x['id']) . '">' . h($x['id']) . '</a>', h(date('j M Y', strtotime($x['dt']))), h($x['cn']), h($x['en'] ?: 'Web order'), '<span class="' . h($x['st']) . '">' . h($x['st']) . '</span>', $x['tot'] ? kes($x['tot']) : '—'], $r), [5]);
    }
} elseif ($t === 'customers') {
    $r = rows("SELECT c.`Customer ID` id, c.`Customer Name` n, c.`Customer Type` ty, c.`Location` l, c.`Phone Number` p, COUNT(o.`Order ID`) oc FROM Customers c LEFT JOIN Orders o ON o.`Customer ID` = c.`Customer ID` WHERE CONCAT_WS(' ', c.`Customer Name`, c.`Location`, c.`Customer Type`) LIKE ? GROUP BY c.`Customer ID`, c.`Customer Name`, c.`Customer Type`, c.`Location`, c.`Phone Number` ORDER BY c.`Customer Name`", [$like]);
    echo search($q, $t, 'Search by name, location or type');
    echo table(['ID', 'Customer', 'Type', 'Location', 'Phone', 'Orders'], array_map(fn($x) => [h($x['id']), '<b>' . h(trim($x['n'])) . '</b>', h($x['ty']), h($x['l']), h($x['p']), (int)$x['oc']], $r), [5]);
} elseif ($t === 'suppliers') {
    $r = rows("SELECT s.`Supplier ID` id, s.`Supplier Name` n, s.`Contact Person` c, s.`Location` l, s.`Phone Number` p, COUNT(p2.`Product ID`) pc FROM Suppliers s LEFT JOIN Products p2 ON p2.`Supplier ID` = s.`Supplier ID` WHERE CONCAT_WS(' ', s.`Supplier Name`, s.`Contact Person`, s.`Location`) LIKE ? GROUP BY s.`Supplier ID`, s.`Supplier Name`, s.`Contact Person`, s.`Location`, s.`Phone Number` ORDER BY s.`Supplier ID`", [$like]);
    echo search($q, $t, 'Search by name, contact or location');
    echo table(['ID', 'Supplier', 'Contact', 'Location', 'Phone', 'Products'], array_map(fn($x) => [h($x['id']), '<b>' . h($x['n']) . '</b>', h(preg_replace('/\s+/', ' ', $x['c'])), h($x['l']), h($x['p']), (int)$x['pc']], $r), [5]);
} else {
    $r = rows("SELECT e.`Employee ID` id, e.`Full Name` n, e.`Position` pos, j.`Job Description` j, e.`Date Employed` d, e.`Phone Number` p FROM Employees e LEFT JOIN Job j ON j.`Job Category` = e.`Job Category` WHERE CONCAT_WS(' ', e.`Full Name`, e.`Position`, j.`Job Description`) LIKE ? ORDER BY e.`Full Name`", [$like]);
    echo search($q, $t, 'Search by name, position or contract type');
    echo table(['ID', 'Name', 'Position', 'Employment', 'Employed since', 'Phone'], array_map(fn($x) => [h($x['id']), '<b>' . h(trim($x['n'])) . '</b>', h($x['pos']), h($x['j']), h(date('j M Y', strtotime($x['d']))), h($x['p'])], $r));
}
?>
</main></body></html>
