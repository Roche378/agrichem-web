<?php
session_start();
require __DIR__ . '/db.php';
$_SESSION['cart'] = $_SESSION['cart'] ?? [];
$cart = &$_SESSION['cart'];
if (empty($_SESSION['csrf'])) $_SESSION['csrf'] = bin2hex(random_bytes(16));
$csrf = $_SESSION['csrf'];
$errors = [];
$old = ['name' => '', 'phone' => '', 'location' => ''];

function load_products(): array {
    $rows = db()->query("SELECT `Product ID` id, `Product Name` name, `Category` cat, `Unit Of Measure` uom, `Unit Price` price, `Quantity In Stock` stock FROM Products ORDER BY `Product Name`")->fetchAll();
    return array_column($rows, null, 'id');
}

function place_order(array $cart, array $c): string {
    $pdo = db();
    $pdo->beginTransaction();
    try {
        $lines = [];
        $sel = $pdo->prepare("SELECT `Product Name` n, `Unit Price` p, `Quantity In Stock` s FROM Products WHERE `Product ID` = ? FOR UPDATE");
        foreach ($cart as $id => $qty) {
            $sel->execute([$id]);
            $r = $sel->fetch();
            if (!$r || $r['s'] < $qty) throw new RuntimeException(($r['n'] ?? 'A product') . ' no longer has enough stock. Lower the quantity and try again.');
            $lines[] = [$id, $qty, $r['p']];
        }
        $f = $pdo->prepare("SELECT `Customer ID` FROM Customers WHERE `Phone Number` = ? LIMIT 1");
        $f->execute([$c['phone']]);
        $cid = $f->fetchColumn();
        if (!$cid) {
            $cid = 'W' . random_int(10000, 99999);
            $pdo->prepare("INSERT INTO Customers (`Customer ID`, `Customer Name`, `Phone Number`, `Location`, `Customer Type`) VALUES (?, ?, ?, ?, 'Individual')")
                ->execute([$cid, mb_substr($c['name'], 0, 50), $c['phone'], mb_substr($c['location'], 0, 30)]);
        }
        $ref = 'WEB' . date('ymd') . random_int(100, 999);
        $pdo->prepare("INSERT INTO Orders (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES (?, ?, NULL, CURDATE(), 'Pending')")
            ->execute([$ref, $cid]);
        $ins = $pdo->prepare("INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES (?, ?, ?, ?, ?)");
        $upd = $pdo->prepare("UPDATE Products SET `Quantity In Stock` = `Quantity In Stock` - ? WHERE `Product ID` = ?");
        foreach ($lines as $i => [$id, $qty, $price]) {
            $ins->execute([$ref . '-' . ($i + 1), $ref, $id, $qty, $price]);
            $upd->execute([$qty, $id]);
        }
        $pdo->commit();
        return $ref;
    } catch (Throwable $e) {
        $pdo->rollBack();
        throw $e instanceof RuntimeException ? $e : new RuntimeException('We could not save your order. Please try again.');
    }
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!hash_equals($csrf, $_POST['csrf'] ?? '')) { http_response_code(400); exit('Session expired. Go back and try again.'); }
    $a = $_POST['action'] ?? '';
    $id = $_POST['id'] ?? '';
    if ($a === 'add' || $a === 'set') {
        $st = db()->prepare("SELECT `Quantity In Stock` FROM Products WHERE `Product ID` = ?");
        $st->execute([$id]);
        $stock = $st->fetchColumn();
        if ($stock !== false) {
            $n = $a === 'add' ? ($cart[$id] ?? 0) + 1 : (int)($_POST['qty'] ?? 0);
            $n = max(0, min($n, (int)$stock));
            if ($n) $cart[$id] = $n; else unset($cart[$id]);
        }
        $back = ($_POST['back'] ?? '') === 'cart' ? ['view' => 'cart'] : array_filter(['g' => $_POST['g'] ?? '', 'q' => $_POST['q'] ?? '']);
        header('Location: shop.php' . ($back ? '?' . http_build_query($back) : ''));
        exit;
    }
    if ($a === 'checkout') {
        $old = ['name' => trim($_POST['name'] ?? ''), 'phone' => preg_replace('/\s+/', '', $_POST['phone'] ?? ''), 'location' => trim($_POST['location'] ?? '')];
        if (mb_strlen($old['name']) < 2) $errors['name'] = 'Enter your full name.';
        if (!preg_match('/^0\d{9}$/', $old['phone'])) $errors['phone'] = 'Enter a 10-digit number starting with 0.';
        if (mb_strlen($old['location']) < 2) $errors['location'] = 'Enter the town or area for delivery.';
        if (!$cart) $errors['cart'] = 'Your cart is empty.';
        if (!$errors) {
            try {
                $ref = place_order($cart, $old);
                $cart = [];
                header('Location: shop.php?view=done&ref=' . urlencode($ref));
                exit;
            } catch (RuntimeException $e) { $errors['cart'] = $e->getMessage(); }
        }
        $_GET['view'] = 'cart';
    }
}

$products = load_products();
foreach ($cart as $id => $n) if (!isset($products[$id])) unset($cart[$id]);
$view = $_GET['view'] ?? 'shop';
$g = $_GET['g'] ?? 'All';
$q = trim($_GET['q'] ?? '');
$cartCount = array_sum($cart);
$cartTotal = 0;
foreach ($cart as $id => $n) $cartTotal += $products[$id]['price'] * $n;
?>
<!DOCTYPE html>
<html lang="en"><head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>AgriChem Africa Shop</title>
<link rel="icon" href="logo.svg" type="image/svg+xml">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:wght@500;700&family=Public+Sans:wght@400;500;600&display=swap">
<link rel="stylesheet" href="style.css">
</head><body>
<header class="top"><div class="wrap"><a class="brand" href="shop.php"><img src="logo.svg" alt="AgriChem Africa Ltd logo"><span><b>AgriChem Africa Limited</b><small>Agrochemicals · Foliar fertilizers · Seeds · Greenhouse polythene sheeting · Crop protection and irrigation solutions</small></span></a></div></header>
<div class="hero"><div class="wrap"><h1>Farm inputs, delivered to your area</h1><p>Seeds, crop protection, plant nutrition and sprayers from AgriChem’s suppliers.</p></div></div>
<main class="wrap">
<?php if ($view === 'done'): ?>
  <div class="panel"><h2>Thank you, your order is in</h2>
  <p>Your order reference is <b><?= h($_GET['ref'] ?? '') ?></b>. We will call the number you gave to confirm delivery.</p>
  <a class="btn" href="shop.php">Back to the shop</a></div>

<?php elseif ($view === 'cart'): ?>
  <h2 style="margin-bottom:12px">Your cart</h2>
  <?php if (!empty($errors['cart'])): ?><p class="err"><?= h($errors['cart']) ?></p><?php endif; ?>
  <div class="panel">
  <?php if (!$cart): ?><div class="empty">Your cart is empty. <a href="shop.php">Browse products</a></div>
  <?php else: foreach ($cart as $id => $n): $p = $products[$id]; ?>
    <div class="line"><div><b><?= h($p['name']) ?></b><br><small class="muted"><?= h($p['uom']) ?> · <?= kes($p['price']) ?> each · <?= (int)$p['stock'] ?> in stock</small></div>
    <form method="post"><input type="hidden" name="csrf" value="<?= h($csrf) ?>"><input type="hidden" name="action" value="set"><input type="hidden" name="back" value="cart"><input type="hidden" name="id" value="<?= h($id) ?>">
      <input type="number" name="qty" min="0" max="<?= (int)$p['stock'] ?>" value="<?= (int)$n ?>" aria-label="Quantity of <?= h($p['name']) ?>"><button class="btn alt">Update</button></form>
    <b><?= kes($p['price'] * $n) ?></b></div>
  <?php endforeach; ?>
    <div class="line"><b>Total</b><b><?= kes($cartTotal) ?></b></div>
  <?php endif; ?></div>
  <?php if ($cart): ?>
  <div class="panel"><h2>Your details</h2>
  <form method="post"><input type="hidden" name="csrf" value="<?= h($csrf) ?>"><input type="hidden" name="action" value="checkout">
    <label for="name">Full name</label><input id="name" name="name" maxlength="50" value="<?= h($old['name']) ?>" required><?php if (isset($errors['name'])): ?><div class="err"><?= h($errors['name']) ?></div><?php endif; ?>
    <label for="phone">Phone number (e.g. 0712345678)</label><input id="phone" name="phone" inputmode="tel" maxlength="12" value="<?= h($old['phone']) ?>" required><?php if (isset($errors['phone'])): ?><div class="err"><?= h($errors['phone']) ?></div><?php endif; ?>
    <label for="location">Delivery town or area</label><input id="location" name="location" maxlength="30" value="<?= h($old['location']) ?>" required><?php if (isset($errors['location'])): ?><div class="err"><?= h($errors['location']) ?></div><?php endif; ?>
    <p><button class="btn">Place order · <?= kes($cartTotal) ?></button> <a class="btn alt" href="shop.php">Keep shopping</a></p>
  </form></div>
  <?php endif; ?>

<?php else:
  $groups = ['All'];
  foreach ($products as $p) $groups[] = group_of($p['cat']);
  $groups = array_values(array_unique($groups));
  $list = array_filter($products, fn($p) => ($g === 'All' || group_of($p['cat']) === $g) && ($q === '' || stripos($p['name'] . ' ' . $p['cat'] . ' ' . group_of($p['cat']), $q) !== false));
?>
  <form class="tools" method="get" style="margin-top:18px"><input type="search" name="q" value="<?= h($q) ?>" placeholder="Search products, e.g. herbicide or maize" aria-label="Search products"><?php if ($g !== 'All'): ?><input type="hidden" name="g" value="<?= h($g) ?>"><?php endif; ?><button class="btn">Search</button></form>
  <div class="chips"><?php foreach ($groups as $x): ?><a class="chip" href="?<?= h(http_build_query(array_filter(['g' => $x === 'All' ? '' : $x, 'q' => $q]))) ?>" <?= $x === $g ? 'aria-current="true"' : '' ?>><?= h($x) ?></a><?php endforeach; ?></div>
  <div class="grid">
  <?php foreach ($list as $p): $left = (int)$p['stock']; ?>
    <div class="item"><small><?= h(group_of($p['cat'])) ?> · <?= h($p['uom']) ?></small><h3><?= h($p['name']) ?></h3><div class="price"><?= kes($p['price']) ?></div>
    <small class="<?= $left < 60 ? 'low' : 'muted' ?>"><?= $left <= 0 ? 'Out of stock' : ($left < 60 ? "Only $left left" : 'In stock') ?></small>
    <form method="post"><input type="hidden" name="csrf" value="<?= h($csrf) ?>"><input type="hidden" name="action" value="add"><input type="hidden" name="id" value="<?= h($p['id']) ?>"><input type="hidden" name="g" value="<?= h($g === 'All' ? '' : $g) ?>"><input type="hidden" name="q" value="<?= h($q) ?>">
      <button class="btn" <?= $left <= 0 ? 'disabled' : '' ?>><?= isset($cart[$p['id']]) ? 'In cart (' . (int)$cart[$p['id']] . ') – add one more' : 'Add to cart' ?></button></form></div>
  <?php endforeach; if (!$list): ?><div class="empty" style="grid-column:1/-1">No products match. Clear the search or pick another category.</div><?php endif; ?>
  </div>
<?php endif; ?>
</main>
<?php if ($view === 'shop'): ?><a class="cartlink" href="?view=cart"><span><?= $cartCount ? $cartCount . ' item' . ($cartCount > 1 ? 's' : '') . ' in cart' : 'Your cart is empty' ?></span><span><?= $cartCount ? kes($cartTotal) . ' · View cart' : '' ?></span></a><?php endif; ?>
</body></html>
