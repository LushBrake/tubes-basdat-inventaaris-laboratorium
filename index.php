<?php
declare(strict_types=1);
require __DIR__ . '/config.php';

$pdo = db();
$search = trim((string) ($_GET['q'] ?? ''));
$category = (int) ($_GET['kategori'] ?? 0);

$conditions = [];
$params = [];
if ($search !== '') {
    $conditions[] = '(b.nama_barang LIKE :search_name OR b.kode_inventaris LIKE :search_code OR m.nama_merek LIKE :search_brand OR lo.nama_lokasi LIKE :search_location)';
    $searchValue = '%' . $search . '%';
    $params['search_name'] = $searchValue;
    $params['search_code'] = $searchValue;
    $params['search_brand'] = $searchValue;
    $params['search_location'] = $searchValue;
}
if ($category > 0) {
    $conditions[] = 'b.id_kategori = :category';
    $params['category'] = $category;
}

$sql = 'SELECT b.id_barang, b.kode_inventaris, b.nama_barang, b.nomor_seri, b.tanggal_perolehan, b.gambar,
               k.nama_kategori, s.nama_subkategori, m.nama_merek, mo.nama_model, ko.nama_kondisi, st.nama_status,
               lo.nama_lokasi, r.nama_ruangan, lab.nama_laboratorium
        FROM barang b
        JOIN kategori_barang k ON k.id_kategori = b.id_kategori
        JOIN subkategori_barang s ON s.id_subkategori = b.id_subkategori
        JOIN merek m ON m.id_merek = b.id_merek
        JOIN model_barang mo ON mo.id_model = b.id_model
        JOIN kondisi_barang ko ON ko.id_kondisi = b.id_kondisi
        JOIN status_barang st ON st.id_status = b.id_status
        JOIN lokasi_penyimpanan lo ON lo.id_lokasi = b.id_lokasi
        JOIN ruangan r ON r.id_ruangan = lo.id_ruangan
        JOIN laboratorium lab ON lab.id_laboratorium = r.id_laboratorium';
if ($conditions) {
    $sql .= ' WHERE ' . implode(' AND ', $conditions);
}
$sql .= ' ORDER BY b.nama_barang, b.kode_inventaris';
$statement = $pdo->prepare($sql);
$statement->execute($params);
$items = $statement->fetchAll();

$categories = $pdo->query('SELECT id_kategori, nama_kategori FROM kategori_barang GROUP BY id_kategori, nama_kategori ORDER BY nama_kategori')->fetchAll();
$totalItems = (int) $pdo->query('SELECT COUNT(*) FROM barang')->fetchColumn();
$availableItems = (int) $pdo->query("SELECT COUNT(*) FROM barang b JOIN status_barang s ON s.id_status = b.id_status WHERE s.nama_status = 'Aktif'")->fetchColumn();
$totalCategories = (int) $pdo->query('SELECT COUNT(DISTINCT id_kategori) FROM barang')->fetchColumn();
$categoryImages = [
    'Komputer' => 'computer.svg',
    'Perangkat Input' => 'input.svg',
    'Perangkat Output' => 'output.svg',
    'Jaringan' => 'network.svg',
    'Audio Visual' => 'audio-visual.svg',
];
$itemImages = [
    'Desktop' => 'computer.svg',
    'Laptop' => 'computer.svg',
    'Keyboard' => 'input.svg',
    'Mouse' => 'input.svg',
    'Monitor' => 'output.svg',
    'Printer' => 'output.svg',
    'Router' => 'network.svg',
    'Switch' => 'network.svg',
    'Proyektor' => 'audio-visual.svg',
    'Speaker' => 'audio-visual.svg',
];
?>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Inventaris Laboratorium</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Manrope:wght@600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="style.css?v=<?= filemtime(__DIR__ . '/style.css') ?>">
</head>
<body>
<header class="topbar">
    <a class="brand" href="index.php"><span class="brand-mark">IL</span><span>Inventaris<span class="brand-light">Lab</span></span></a>
    <nav><a class="nav-link active" href="index.php">Beranda</a><a class="button button-outline" href="login.php">Masuk Admin <span aria-hidden="true">↗</span></a></nav>
</header>

<main>
    <section class="hero">
        <div class="hero-copy">
            <span class="eyebrow"><span class="eyebrow-dot"></span>SISTEM INFORMASI LABORATORIUM</span>
            <h1>Semua inventaris,<br><span>dalam satu tempat.</span></h1>
            <p>Temukan informasi barang dan fasilitas laboratorium dengan mudah. Data inventaris terbuka untuk seluruh civitas akademika.</p>
            <a class="button button-primary" href="#daftar-barang">Jelajahi inventaris <span aria-hidden="true">↓</span></a>
        </div>
        <div class="hero-art" aria-hidden="true">
            <div class="orbit orbit-one"></div><div class="orbit orbit-two"></div>
            <div class="lab-card">
                <div class="lab-card-top"><span class="mini-dot"></span><span class="mini-dot"></span><span class="mini-dot"></span><span class="lab-card-label">LAB INVENTORY / 2026</span></div>
                <div class="equipment-icon">⌘</div>
                <div class="lab-card-title">Peralatan<br>Laboratorium</div>
                <div class="lab-card-footer"><span>TERDATA</span><strong><?= number_format($totalItems, 0, ',', '.') ?> <small>ITEM</small></strong></div>
            </div>
            <div class="floating-tag"><span class="tag-check">✓</span> Data terkelola</div>
            <span class="art-spark spark-one">✳</span><span class="art-spark spark-two">✳</span>
        </div>
    </section>

    <section class="stats" aria-label="Ringkasan inventaris">
        <article class="stat-card"><span class="stat-icon">▦</span><div><span class="stat-label">Total barang</span><strong><?= number_format($totalItems, 0, ',', '.') ?></strong><span class="stat-caption">item terdaftar</span></div></article>
        <article class="stat-card"><span class="stat-icon stat-icon-green">✓</span><div><span class="stat-label">Status aktif</span><strong><?= number_format($availableItems, 0, ',', '.') ?></strong><span class="stat-caption">siap digunakan</span></div></article>
        <article class="stat-card"><span class="stat-icon stat-icon-purple">◈</span><div><span class="stat-label">Kategori</span><strong><?= number_format($totalCategories, 0, ',', '.') ?></strong><span class="stat-caption">jenis peralatan</span></div></article>
    </section>

    <section class="inventory-section" id="daftar-barang">
        <div class="section-heading">
            <div><span class="eyebrow">KATALOG INVENTARIS</span><h2>Daftar barang laboratorium</h2><p>Informasi barang dan status ketersediaan terkini.</p></div>
            <span class="result-count"><?= count($items) ?> barang ditemukan</span>
        </div>
        <form class="filter-bar" method="get" action="index.php">
            <label class="search-input"><span aria-hidden="true">⌕</span><input type="search" name="q" value="<?= e($search) ?>" placeholder="Cari nama, kode inventaris, atau merek..." aria-label="Cari inventaris"></label>
            <select name="kategori" aria-label="Filter kategori">
                <option value="0">Semua kategori</option>
                <?php foreach ($categories as $option): ?>
                    <option value="<?= (int) $option['id_kategori'] ?>" <?= $category === (int) $option['id_kategori'] ? 'selected' : '' ?>><?= e($option['nama_kategori']) ?></option>
                <?php endforeach; ?>
            </select>
            <button class="button button-dark" type="submit">Cari barang</button>
        </form>

        <?php if (!$items): ?>
            <div class="empty-state"><span>⌕</span><h3>Barang tidak ditemukan</h3><p>Coba ubah kata kunci atau pilih kategori lain.</p><a href="index.php" class="text-link">Hapus filter</a></div>
        <?php else: ?>
            <div class="inventory-grid">
                <?php foreach ($items as $item): ?>
                    <article class="inventory-card">
                        <div class="item-visual">
                            <img class="category-image" src="<?= e($item['gambar'] !== null && $item['gambar'] !== '' ? 'uploads/items/' . $item['gambar'] : 'assets/categories/' . ($itemImages[$item['nama_subkategori']] ?? $categoryImages[$item['nama_kategori']] ?? 'computer.svg')) ?>" alt="<?= e($item['gambar'] !== null && $item['gambar'] !== '' ? 'Foto ' . $item['nama_barang'] : 'Ilustrasi ' . $item['nama_subkategori']) ?>" loading="lazy">
                            <span class="category-pill"><?= e($item['nama_kategori']) ?></span>
                        </div>
                        <div class="item-content">
                            <div class="item-code"><?= e($item['kode_inventaris']) ?></div>
                            <h3><?= e($item['nama_barang']) ?></h3>
                            <p class="item-model"><?= e(trim($item['nama_merek'] . ' ' . $item['nama_model'])) ?></p>
                            <div class="item-meta"><span>⌖ <?= e($item['nama_lokasi']) ?></span><span class="status-pill <?= strtolower($item['nama_kondisi']) === 'baik' ? 'status-good' : 'status-warn' ?>"><?= e($item['nama_kondisi']) ?></span></div>
                            <div class="item-bottom"><span><?= e($item['nama_laboratorium']) ?></span><span class="status-text"><?= e($item['nama_status']) ?></span></div>
                        </div>
                    </article>
                <?php endforeach; ?>
            </div>
        <?php endif; ?>
    </section>
</main>
<footer class="footer"><a class="brand" href="index.php"><span class="brand-mark">IL</span><span>Inventaris<span class="brand-light">Lab</span></span></a><span>Informasi inventaris laboratorium kampus</span><span>© <?= date('Y') ?> InventarisLab</span></footer>
<script>
(() => {
    const sectionSelector = '#daftar-barang';
    const loadResults = async (url, updateHistory) => {
        const response = await fetch(url, { headers: { 'X-Requested-With': 'XMLHttpRequest' } });
        if (!response.ok) throw new Error(`Pencarian gagal: HTTP ${response.status}`);

        const documentFromResponse = new DOMParser().parseFromString(await response.text(), 'text/html');
        const nextSection = documentFromResponse.querySelector(sectionSelector);
        const currentSection = document.querySelector(sectionSelector);
        if (!nextSection || !currentSection) throw new Error('Bagian hasil pencarian tidak ditemukan.');

        currentSection.replaceWith(nextSection);
        if (updateHistory) history.pushState({}, '', url);
    };

    document.addEventListener('submit', (event) => {
        const form = event.target;
        if (!(form instanceof HTMLFormElement) || !form.matches('.filter-bar')) return;

        event.preventDefault();
        const url = new URL(form.action, window.location.href);
        url.search = new URLSearchParams(new FormData(form)).toString();
        loadResults(url, true).catch((error) => {
            console.error(error);
            window.location.assign(url);
        });
    });

    window.addEventListener('popstate', () => {
        loadResults(new URL(window.location.href), false).catch((error) => {
            console.error(error);
            window.location.reload();
        });
    });
})();
</script>
</body>
</html>
