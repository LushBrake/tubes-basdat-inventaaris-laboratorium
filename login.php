<?php
declare(strict_types=1);
require __DIR__ . '/config.php';

if (!empty($_SESSION['admin_id'])) {
    redirect('admin.php');
}

$error = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verify_csrf();
    $username = trim((string) ($_POST['username'] ?? ''));
    $password = (string) ($_POST['password'] ?? '');

    $statement = db()->prepare('SELECT id_admin, nama_admin, username, password_hash FROM admin_laboratorium WHERE username = :username LIMIT 1');
    $statement->execute(['username' => $username]);
    $admin = $statement->fetch();
    if ($admin && password_verify($password, $admin['password_hash'])) {
        session_regenerate_id(true);
        $_SESSION['admin_id'] = (int) $admin['id_admin'];
        $_SESSION['admin_name'] = $admin['nama_admin'];
        redirect('admin.php');
    }
    $error = 'Username atau password tidak sesuai.';
}
?>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Login Admin — InventarisLab</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Manrope:wght@600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="style.css?v=<?= filemtime(__DIR__ . '/style.css') ?>">
</head>
<body class="login-page">
<header class="topbar"><a class="brand" href="index.php"><span class="brand-mark">IL</span><span>Inventaris<span class="brand-light">Lab</span></span></a><a class="nav-link" href="index.php">← Kembali ke katalog</a></header>
<main class="login-wrap">
    <section class="login-panel">
        <div class="login-emblem">IL</div>
        <span class="eyebrow">AREA ADMINISTRATOR</span>
        <h1>Selamat datang<br>kembali.</h1>
        <p>Masuk untuk mengelola data inventaris laboratorium.</p>
        <?php if ($error !== ''): ?><div class="alert alert-error" role="alert"><?= e($error) ?></div><?php endif; ?>
        <form method="post" class="login-form">
            <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">
            <label>Username<input name="username" type="text" autocomplete="username" required autofocus value="<?= e($_POST['username'] ?? '') ?>"></label>
            <label>Password<input name="password" type="password" autocomplete="current-password" required></label>
            <button class="button button-primary button-full" type="submit">Masuk ke dashboard <span aria-hidden="true">→</span></button>
        </form>
        <div class="login-note"><span>🔒</span> Akses khusus untuk administrator laboratorium</div>
    </section>
    <aside class="login-aside"><div class="aside-pattern"></div><div class="aside-copy"><span class="eyebrow">INVENTARIS LABORATORIUM</span><h2>Kelola aset dengan lebih rapi.</h2><p>Perbarui data peralatan, pantau kondisi, dan pastikan seluruh informasi tersimpan dengan baik.</p><div class="aside-stat"><span class="aside-stat-icon">✓</span><span><strong>Semua tercatat</strong><small>Data tersimpan terpusat</small></span></div></div><div class="aside-bottom">INVENTARISLAB / SISTEM INFORMASI</div></aside>
</main>
</body>
</html>
