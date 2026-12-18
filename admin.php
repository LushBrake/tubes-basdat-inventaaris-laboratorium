<?php
declare(strict_types=1);
require __DIR__ . '/config.php';
require_admin();

function store_item_image(array $upload): string
{
    $temporaryPath = $upload['tmp_name'] ?? '';
    if (!is_string($temporaryPath) || !is_uploaded_file($temporaryPath)) {
        throw new RuntimeException('File foto tidak valid. Pilih ulang foto lalu coba lagi.');
    }

    $fileSize = filesize($temporaryPath);
    if ($fileSize === false || $fileSize < 1 || $fileSize > 5 * 1024 * 1024) {
        throw new RuntimeException('Ukuran foto harus lebih dari 0 dan maksimal 5 MB.');
    }

    $mimeType = (new finfo(FILEINFO_MIME_TYPE))->file($temporaryPath);
    $imageInfo = @getimagesize($temporaryPath);
    $extensions = [
        'image/jpeg' => 'jpg',
        'image/png' => 'png',
        'image/webp' => 'webp',
    ];
    if (!is_string($mimeType) || !isset($extensions[$mimeType]) || !is_array($imageInfo) || ($imageInfo['mime'] ?? '') !== $mimeType) {
        throw new RuntimeException('Format foto harus berupa JPG, PNG, atau WebP yang valid.');
    }
    if ($mimeType === 'image/webp' && (!function_exists('imagecreatefromwebp') || !function_exists('imagewebp'))) {
        throw new RuntimeException('Server belum mendukung WebP. Gunakan foto JPG atau PNG.');
    }

    $width = (int) $imageInfo[0];
    $height = (int) $imageInfo[1];
    if ($width < 1 || $height < 1 || $width > 6000 || $height > 6000 || $width * $height > 10000000) {
        throw new RuntimeException('Resolusi foto terlalu besar. Maksimal 10 megapiksel.');
    }

    $source = match ($mimeType) {
        'image/jpeg' => @imagecreatefromjpeg($temporaryPath),
        'image/png' => @imagecreatefrompng($temporaryPath),
        'image/webp' => @imagecreatefromwebp($temporaryPath),
    };
    if ($source === false) {
        throw new RuntimeException('Foto tidak dapat dibaca. Coba gunakan file gambar lain.');
    }

    $scale = min(1, 1600 / max($width, $height));
    $targetWidth = max(1, (int) round($width * $scale));
    $targetHeight = max(1, (int) round($height * $scale));
    $resized = imagecreatetruecolor($targetWidth, $targetHeight);
    if ($resized === false) {
        imagedestroy($source);
        throw new RuntimeException('Server tidak dapat memproses foto saat ini.');
    }

    if ($mimeType === 'image/jpeg') {
        $background = imagecolorallocate($resized, 255, 255, 255);
        imagefill($resized, 0, 0, $background);
    } else {
        imagealphablending($resized, false);
        imagesavealpha($resized, true);
        $transparent = imagecolorallocatealpha($resized, 0, 0, 0, 127);
        imagefill($resized, 0, 0, $transparent);
    }
    imagecopyresampled($resized, $source, 0, 0, 0, 0, $targetWidth, $targetHeight, $width, $height);
    imagedestroy($source);

    $directory = __DIR__ . '/uploads/items';
    if (!is_dir($directory) && !mkdir($directory, 0755, true) && !is_dir($directory)) {
        imagedestroy($resized);
        throw new RuntimeException('Folder penyimpanan foto tidak dapat dibuat.');
    }

    $filename = bin2hex(random_bytes(16)) . '.' . $extensions[$mimeType];
    $destination = $directory . '/' . $filename;
    $saved = match ($mimeType) {
        'image/jpeg' => imagejpeg($resized, $destination, 86),
        'image/png' => imagepng($resized, $destination, 6),
        'image/webp' => imagewebp($resized, $destination, 86),
    };
    imagedestroy($resized);

    if (!$saved) {
        if (is_file($destination)) {
            unlink($destination);
        }
        throw new RuntimeException('Foto gagal disimpan. Periksa izin folder uploads/items.');
    }

    return $filename;
}

function delete_item_image(?string $filename): bool
{
    if ($filename === null || $filename === '') {
        return true;
    }
    if (basename($filename) !== $filename) {
        return false;
    }

    $path = __DIR__ . '/uploads/items/' . $filename;
    return !is_file($path) || unlink($path);
}

$pdo = db();
$action = (string) ($_GET['action'] ?? '');
$id = filter_var($_GET['id'] ?? null, FILTER_VALIDATE_INT);
$notice = '';
$error = '';
$lookups = [
    'lokasi' => $pdo->query('SELECT l.id_lokasi AS id, l.nama_lokasi, r.nama_ruangan, lab.nama_laboratorium FROM lokasi_penyimpanan l JOIN ruangan r ON r.id_ruangan = l.id_ruangan JOIN laboratorium lab ON lab.id_laboratorium = r.id_laboratorium ORDER BY lab.nama_laboratorium, r.nama_ruangan, l.nama_lokasi')->fetchAll(),
    'kategori' => $pdo->query('SELECT id_kategori AS id, nama_kategori FROM kategori_barang GROUP BY id_kategori, nama_kategori ORDER BY nama_kategori')->fetchAll(),
    'subkategori' => $pdo->query('SELECT id_subkategori AS id, id_kategori, nama_subkategori FROM subkategori_barang GROUP BY id_subkategori, id_kategori, nama_subkategori ORDER BY nama_subkategori')->fetchAll(),
    'merek' => $pdo->query('SELECT id_merek AS id, nama_merek FROM merek GROUP BY id_merek, nama_merek ORDER BY nama_merek')->fetchAll(),
    'model' => $pdo->query('SELECT id_model AS id, id_merek, nama_model FROM model_barang GROUP BY id_model, id_merek, nama_model ORDER BY nama_model')->fetchAll(),
    'kondisi' => $pdo->query('SELECT id_kondisi AS id, nama_kondisi FROM kondisi_barang ORDER BY id_kondisi')->fetchAll(),
    'status' => $pdo->query('SELECT id_status AS id, nama_status FROM status_barang ORDER BY id_status')->fetchAll(),
];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verify_csrf();
    $postedAction = (string) ($_POST['form_action'] ?? '');
    if ($postedAction === 'delete') {
        $deleteId = filter_var($_POST['id_barang'] ?? null, FILTER_VALIDATE_INT);
        if (!$deleteId || $deleteId < 1) {
            $error = 'ID barang tidak valid.';
        } else {
            try {
                $pdo->beginTransaction();
                $imageQuery = $pdo->prepare('SELECT gambar FROM barang WHERE id_barang = :id FOR UPDATE');
                $imageQuery->execute(['id' => $deleteId]);
                $item = $imageQuery->fetch();
                if (!$item) {
                    $pdo->rollBack();
                    $_SESSION['flash'] = 'Barang tidak ditemukan.';
                    redirect('admin.php');
                }

                $maintenanceQuery = $pdo->prepare(
                    'SELECT id_perawatan FROM perawatan
                     WHERE id_barang = :item_id
                        OR id_kerusakan IN (SELECT id_kerusakan FROM kerusakan WHERE id_barang = :damage_item_id)'
                );
                $maintenanceQuery->execute(['item_id' => $deleteId, 'damage_item_id' => $deleteId]);
                $maintenanceIds = array_map('intval', $maintenanceQuery->fetchAll(PDO::FETCH_COLUMN));
                if ($maintenanceIds) {
                    $placeholders = [];
                    $maintenanceParams = [];
                    foreach ($maintenanceIds as $index => $maintenanceId) {
                        $placeholder = ':maintenance_' . $index;
                        $placeholders[] = $placeholder;
                        $maintenanceParams[$placeholder] = $maintenanceId;
                    }
                    $maintenanceList = implode(', ', $placeholders);
                    $deleteParts = $pdo->prepare('DELETE FROM perawatan_suku_cadang WHERE id_perawatan IN (' . $maintenanceList . ')');
                    $deleteParts->execute($maintenanceParams);
                    $deleteMaintenance = $pdo->prepare('DELETE FROM perawatan WHERE id_perawatan IN (' . $maintenanceList . ')');
                    $deleteMaintenance->execute($maintenanceParams);
                }

                $dependentTables = [
                    'detail_pengadaan',
                    'detail_pemeriksaan',
                    'kerusakan',
                    'garansi',
                    'dokumen_barang',
                    'foto_barang',
                    'mutasi_barang',
                    'riwayat_status',
                    'barang_komponen',
                ];
                foreach ($dependentTables as $table) {
                    $deleteRelated = $pdo->prepare('DELETE FROM ' . $table . ' WHERE id_barang = :id');
                    $deleteRelated->execute(['id' => $deleteId]);
                }

                $delete = $pdo->prepare('DELETE FROM barang WHERE id_barang = :id');
                $delete->execute(['id' => $deleteId]);
                $pdo->commit();
                $_SESSION['flash'] = delete_item_image(is_string($item['gambar']) ? $item['gambar'] : null)
                    ? 'Barang beserta detail dan riwayat terkait berhasil dihapus.'
                    : 'Barang berhasil dihapus, tetapi foto lama gagal dihapus dari penyimpanan.';
                redirect('admin.php');
            } catch (PDOException $exception) {
                if ($pdo->inTransaction()) {
                    $pdo->rollBack();
                }
                if ($exception->getCode() === '23000') {
                    $error = 'Barang belum bisa dihapus karena masih terhubung dengan data lain. Tidak ada perubahan yang disimpan.';
                } else {
                    $error = 'Barang gagal dihapus karena terjadi kesalahan database.';
                }
            }
        }
    } elseif ($postedAction === 'save') {
        $imageUpload = $_FILES['gambar'] ?? null;
        $uploadError = is_array($imageUpload) ? (int) ($imageUpload['error'] ?? UPLOAD_ERR_NO_FILE) : UPLOAD_ERR_NO_FILE;
        $removeImage = ($_POST['hapus_gambar'] ?? '') === '1';
        $form = [
            'id_barang' => filter_var($_POST['id_barang'] ?? null, FILTER_VALIDATE_INT) ?: 0,
            'id_lokasi' => filter_var($_POST['id_lokasi'] ?? null, FILTER_VALIDATE_INT) ?: 0,
            'id_kategori' => filter_var($_POST['id_kategori'] ?? null, FILTER_VALIDATE_INT) ?: 0,
            'id_subkategori' => filter_var($_POST['id_subkategori'] ?? null, FILTER_VALIDATE_INT) ?: 0,
            'id_merek' => filter_var($_POST['id_merek'] ?? null, FILTER_VALIDATE_INT) ?: 0,
            'id_model' => filter_var($_POST['id_model'] ?? null, FILTER_VALIDATE_INT) ?: 0,
            'id_kondisi' => filter_var($_POST['id_kondisi'] ?? null, FILTER_VALIDATE_INT) ?: 0,
            'id_status' => filter_var($_POST['id_status'] ?? null, FILTER_VALIDATE_INT) ?: 0,
            'kode_inventaris' => trim((string) ($_POST['kode_inventaris'] ?? '')),
            'nama_barang' => trim((string) ($_POST['nama_barang'] ?? '')),
            'nomor_seri' => trim((string) ($_POST['nomor_seri'] ?? '')),
            'tanggal_perolehan' => trim((string) ($_POST['tanggal_perolehan'] ?? '')),
            'nilai_perolehan' => trim((string) ($_POST['nilai_perolehan'] ?? '0')),
            'prosesor' => trim((string) ($_POST['prosesor'] ?? '')),
            'ram' => trim((string) ($_POST['ram'] ?? '')),
            'kapasitas_penyimpanan' => trim((string) ($_POST['kapasitas_penyimpanan'] ?? '')),
            'ukuran_layar' => trim((string) ($_POST['ukuran_layar'] ?? '')),
            'keterangan' => trim((string) ($_POST['keterangan'] ?? '')),
        ];
        if (!in_array($uploadError, [UPLOAD_ERR_NO_FILE, UPLOAD_ERR_OK], true)) {
            $error = $uploadError === UPLOAD_ERR_INI_SIZE || $uploadError === UPLOAD_ERR_FORM_SIZE
                ? 'Ukuran foto melebihi batas unggahan server.'
                : 'Foto gagal diunggah. Silakan pilih ulang file foto.';
        } elseif ($removeImage && $uploadError === UPLOAD_ERR_OK) {
            $error = 'Pilih unggah foto baru atau hapus foto saat ini, bukan keduanya.';
        }
        $date = DateTime::createFromFormat('!Y-m-d', $form['tanggal_perolehan']);
        $dateErrors = DateTime::getLastErrors();
        $validDate = $date && ($dateErrors === false || ($dateErrors['warning_count'] === 0 && $dateErrors['error_count'] === 0)) && $date->format('Y-m-d') === $form['tanggal_perolehan'];
        $existingImage = null;
        if ($form['id_barang'] > 0) {
            $imageQuery = $pdo->prepare('SELECT gambar FROM barang WHERE id_barang = :id');
            $imageQuery->execute(['id' => $form['id_barang']]);
            $currentImage = $imageQuery->fetchColumn();
            $existingImage = is_string($currentImage) ? $currentImage : null;
        }
        if ($error !== '') {
            // Keep the specific photo upload error visible.
        } elseif ($form['nama_barang'] === '' || $form['kode_inventaris'] === '' || !$validDate || !is_numeric($form['nilai_perolehan']) || (float) $form['nilai_perolehan'] < 0) {
            $error = 'Nama, kode inventaris, tanggal perolehan, dan nilai barang harus diisi dengan benar.';
        } elseif (in_array(0, [$form['id_lokasi'], $form['id_kategori'], $form['id_subkategori'], $form['id_merek'], $form['id_model'], $form['id_kondisi'], $form['id_status']], true)) {
            $error = 'Pilih lokasi, kategori, subkategori, merek, model, kondisi, dan status barang.';
        } else {
            $subCategory = $pdo->prepare('SELECT COUNT(*) FROM subkategori_barang WHERE id_subkategori = :sub AND id_kategori = :category');
            $subCategory->execute(['sub' => $form['id_subkategori'], 'category' => $form['id_kategori']]);
            $brandModel = $pdo->prepare('SELECT COUNT(*) FROM model_barang WHERE id_model = :model AND id_merek = :brand');
            $brandModel->execute(['model' => $form['id_model'], 'brand' => $form['id_merek']]);
            if (!(int) $subCategory->fetchColumn() || !(int) $brandModel->fetchColumn()) {
                $error = 'Subkategori atau model tidak sesuai dengan kategori atau merek yang dipilih.';
            } else {
                $newImage = null;
                try {
                    if ($uploadError === UPLOAD_ERR_OK && is_array($imageUpload)) {
                        $newImage = store_item_image($imageUpload);
                    }
                } catch (RuntimeException $exception) {
                    $error = $exception->getMessage();
                }

                if ($error === '') {
                    $imageFilename = $newImage ?? ($removeImage ? null : $existingImage);
                    try {
                        $pdo->beginTransaction();
                        $values = [
                        'id_lokasi' => $form['id_lokasi'],
                        'id_kategori' => $form['id_kategori'],
                        'id_subkategori' => $form['id_subkategori'],
                        'id_merek' => $form['id_merek'],
                        'id_model' => $form['id_model'],
                        'id_kondisi' => $form['id_kondisi'],
                        'id_status' => $form['id_status'],
                        'kode_inventaris' => $form['kode_inventaris'],
                        'nama_barang' => $form['nama_barang'],
                        'nomor_seri' => $form['nomor_seri'] !== '' ? $form['nomor_seri'] : null,
                        'tanggal_perolehan' => $form['tanggal_perolehan'],
                        'nilai_perolehan' => $form['nilai_perolehan'],
                        'gambar' => $imageFilename,
                        ];
                        $specValues = [
                        'prosesor' => $form['prosesor'] ?: null,
                        'ram' => $form['ram'] ?: null,
                        'kapasitas_penyimpanan' => $form['kapasitas_penyimpanan'] ?: null,
                        'ukuran_layar' => $form['ukuran_layar'] ?: null,
                        'keterangan' => $form['keterangan'] ?: null,
                        ];
                        if ($form['id_barang'] > 0) {
                            $current = $pdo->prepare('SELECT id_spesifikasi FROM barang WHERE id_barang = :id');
                            $current->execute(['id' => $form['id_barang']]);
                            $specId = $current->fetchColumn();
                            if (!$specId) {
                                throw new PDOException('Barang yang akan diperbarui tidak ditemukan.');
                            }
                            $updateSpec = $pdo->prepare('UPDATE spesifikasi_barang SET prosesor=:prosesor, ram=:ram, kapasitas_penyimpanan=:kapasitas_penyimpanan, ukuran_layar=:ukuran_layar, keterangan=:keterangan WHERE id_spesifikasi=:id');
                            $updateSpec->execute($specValues + ['id' => $specId]);
                            $values['id_spesifikasi'] = $specId;
                            $updateItem = $pdo->prepare('UPDATE barang SET id_lokasi=:id_lokasi, id_kategori=:id_kategori, id_subkategori=:id_subkategori, id_merek=:id_merek, id_model=:id_model, id_spesifikasi=:id_spesifikasi, id_kondisi=:id_kondisi, id_status=:id_status, kode_inventaris=:kode_inventaris, nama_barang=:nama_barang, nomor_seri=:nomor_seri, tanggal_perolehan=:tanggal_perolehan, nilai_perolehan=:nilai_perolehan, gambar=:gambar WHERE id_barang=:id_barang');
                            $updateItem->execute($values + ['id_barang' => $form['id_barang']]);
                        } else {
                            $insertSpec = $pdo->prepare('INSERT INTO spesifikasi_barang (prosesor, ram, kapasitas_penyimpanan, ukuran_layar, keterangan) VALUES (:prosesor, :ram, :kapasitas_penyimpanan, :ukuran_layar, :keterangan)');
                            $insertSpec->execute($specValues);
                            $values['id_spesifikasi'] = (int) $pdo->lastInsertId();
                            $insertItem = $pdo->prepare('INSERT INTO barang (id_lokasi, id_kategori, id_subkategori, id_merek, id_model, id_spesifikasi, id_kondisi, id_status, kode_inventaris, nama_barang, nomor_seri, tanggal_perolehan, nilai_perolehan, gambar) VALUES (:id_lokasi, :id_kategori, :id_subkategori, :id_merek, :id_model, :id_spesifikasi, :id_kondisi, :id_status, :kode_inventaris, :nama_barang, :nomor_seri, :tanggal_perolehan, :nilai_perolehan, :gambar)');
                            $insertItem->execute($values);
                        }
                        $pdo->commit();
                    } catch (PDOException $exception) {
                        if ($pdo->inTransaction()) {
                            $pdo->rollBack();
                        }
                        if ($newImage !== null && !delete_item_image($newImage)) {
                            $error = 'Data barang gagal disimpan dan foto sementara gagal dibersihkan.';
                        } elseif ($exception->getCode() === '23000') {
                            $error = 'Kode inventaris sudah digunakan atau referensi data tidak valid.';
                        } else {
                            $error = 'Data barang gagal disimpan. Periksa kembali isian dan koneksi database.';
                        }
                    }

                    if ($error === '') {
                        if ($existingImage !== $imageFilename && !delete_item_image($existingImage)) {
                            $_SESSION['flash'] = 'Data barang berhasil disimpan, tetapi foto lama gagal dihapus dari penyimpanan.';
                        } else {
                            $_SESSION['flash'] = $form['id_barang'] > 0 ? 'Perubahan barang berhasil disimpan.' : 'Barang baru berhasil ditambahkan.';
                        }
                        redirect('admin.php');
                    }
                }
            }
        }
    }
}

if (isset($_SESSION['flash'])) {
    $notice = (string) $_SESSION['flash'];
    unset($_SESSION['flash']);
}

$editing = null;
if ($action === 'edit' && $id && $id > 0) {
    $editStatement = $pdo->prepare('SELECT b.*, s.prosesor, s.ram, s.kapasitas_penyimpanan, s.ukuran_layar, s.keterangan FROM barang b JOIN spesifikasi_barang s ON s.id_spesifikasi=b.id_spesifikasi WHERE b.id_barang=:id');
    $editStatement->execute(['id' => $id]);
    $editing = $editStatement->fetch();
    if (!$editing) {
        $error = 'Barang yang dipilih tidak ditemukan.';
    }
}
$isForm = in_array($action, ['add', 'edit'], true) && ($action === 'add' || $editing);
$items = $pdo->query('SELECT b.id_barang, b.kode_inventaris, b.nama_barang, k.nama_kategori, m.nama_merek, mo.nama_model, ko.nama_kondisi, st.nama_status FROM barang b JOIN kategori_barang k ON k.id_kategori=b.id_kategori JOIN merek m ON m.id_merek=b.id_merek JOIN model_barang mo ON mo.id_model=b.id_model JOIN kondisi_barang ko ON ko.id_kondisi=b.id_kondisi JOIN status_barang st ON st.id_status=b.id_status ORDER BY b.nama_barang, b.kode_inventaris')->fetchAll();

function selected(mixed $current, mixed $option): string
{
    return (string) $current === (string) $option ? ' selected' : '';
}

$value = static function (string $key, mixed $fallback = '') use ($editing): string {
    if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST[$key])) {
        return (string) $_POST[$key];
    }
    return (string) ($editing[$key] ?? $fallback);
};
?>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Kelola Inventaris — InventarisLab</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Manrope:wght@600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="style.css?v=<?= filemtime(__DIR__ . '/style.css') ?>">
</head>
<body class="admin-page">
<header class="topbar">
    <a class="brand" href="index.php"><span class="brand-mark">IL</span><span>Inventaris<span class="brand-light">Lab</span></span></a>
    <nav><a class="nav-link" href="index.php">Lihat katalog ↗</a><span class="admin-user"><?= e($_SESSION['admin_name'] ?? 'Admin') ?></span><form method="post" action="logout.php" class="inline-form"><input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>"><button class="button button-outline" type="submit">Keluar</button></form></nav>
</header>
<main class="admin-main">
    <div class="admin-heading"><div><span class="eyebrow">DASHBOARD ADMIN</span><h1>Kelola inventaris</h1><p>Tambah, perbarui, dan pantau barang laboratorium.</p></div><?php if (!$isForm): ?><a href="admin.php?action=add" class="button button-primary">＋ Tambah barang</a><?php endif; ?></div>
    <?php if ($notice !== ''): ?><div class="alert alert-success"><?= e($notice) ?></div><?php endif; ?>
    <?php if ($error !== ''): ?><div class="alert alert-error" role="alert"><?= e($error) ?></div><?php endif; ?>
    <?php if ($isForm): ?>
        <section class="admin-panel form-panel">
            <div class="panel-heading"><div><h2><?= $editing ? 'Edit barang' : 'Tambah barang baru' ?></h2><p>Lengkapi detail barang dan informasi spesifikasinya.</p></div><a class="text-link" href="admin.php">← Kembali ke daftar</a></div>
            <form method="post" class="item-form" enctype="multipart/form-data">
                <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">
                <input type="hidden" name="form_action" value="save">
                <input type="hidden" name="id_barang" value="<?= (int) ($editing['id_barang'] ?? 0) ?>">
                <h3>Informasi barang</h3>
                <div class="form-grid">
                    <label>Nama barang *<input name="nama_barang" maxlength="120" required value="<?= e($value('nama_barang')) ?>"></label>
                    <label>Kode inventaris *<input name="kode_inventaris" maxlength="40" required value="<?= e($value('kode_inventaris')) ?>" placeholder="Contoh: INV-0021"></label>
                    <label>Kategori *
                        <select name="id_kategori" required data-filter-category>
                            <option value="">Pilih kategori</option>
                            <?php foreach ($lookups['kategori'] as $option): ?><option value="<?= (int) $option['id'] ?>"<?= selected($value('id_kategori'), $option['id']) ?>><?= e($option['nama_kategori']) ?></option><?php endforeach; ?>
                        </select>
                    </label>
                    <label>Subkategori *
                        <select name="id_subkategori" required data-filter-subcategory>
                            <option value="">Pilih subkategori</option>
                            <?php foreach ($lookups['subkategori'] as $option): ?><option value="<?= (int) $option['id'] ?>" data-category="<?= (int) $option['id_kategori'] ?>"<?= selected($value('id_subkategori'), $option['id']) ?>><?= e($option['nama_subkategori']) ?></option><?php endforeach; ?>
                        </select>
                    </label>
                    <label>Merek *
                        <select name="id_merek" required data-filter-brand>
                            <option value="">Pilih merek</option>
                            <?php foreach ($lookups['merek'] as $option): ?><option value="<?= (int) $option['id'] ?>"<?= selected($value('id_merek'), $option['id']) ?>><?= e($option['nama_merek']) ?></option><?php endforeach; ?>
                        </select>
                    </label>
                    <label>Model *
                        <select name="id_model" required data-filter-model>
                            <option value="">Pilih model</option>
                            <?php foreach ($lookups['model'] as $option): ?><option value="<?= (int) $option['id'] ?>" data-brand="<?= (int) $option['id_merek'] ?>"<?= selected($value('id_model'), $option['id']) ?>><?= e($option['nama_model']) ?></option><?php endforeach; ?>
                        </select>
                    </label>
                    <label>Lokasi penyimpanan *
                        <select name="id_lokasi" required>
                            <option value="">Pilih lokasi</option>
                            <?php foreach ($lookups['lokasi'] as $option): ?><option value="<?= (int) $option['id'] ?>"<?= selected($value('id_lokasi'), $option['id']) ?>><?= e($option['nama_laboratorium'] . ' / ' . $option['nama_ruangan'] . ' / ' . $option['nama_lokasi']) ?></option><?php endforeach; ?>
                        </select>
                    </label>
                    <label>Kondisi *
                        <select name="id_kondisi" required>
                            <option value="">Pilih kondisi</option>
                            <?php foreach ($lookups['kondisi'] as $option): ?><option value="<?= (int) $option['id'] ?>"<?= selected($value('id_kondisi'), $option['id']) ?>><?= e($option['nama_kondisi']) ?></option><?php endforeach; ?>
                        </select>
                    </label>
                    <label>Status *
                        <select name="id_status" required>
                            <option value="">Pilih status</option>
                            <?php foreach ($lookups['status'] as $option): ?><option value="<?= (int) $option['id'] ?>"<?= selected($value('id_status'), $option['id']) ?>><?= e($option['nama_status']) ?></option><?php endforeach; ?>
                        </select>
                    </label>
                    <label>Nomor seri<input name="nomor_seri" maxlength="80" value="<?= e($value('nomor_seri')) ?>"></label>
                    <label>Tanggal perolehan *<input type="date" name="tanggal_perolehan" required value="<?= e($value('tanggal_perolehan', date('Y-m-d'))) ?>"></label>
                    <label>Nilai perolehan (Rp) *<input type="number" name="nilai_perolehan" min="0" step="0.01" required value="<?= e($value('nilai_perolehan', '0')) ?>"></label>
                </div>
                <h3 class="subheading">Spesifikasi <span>(opsional)</span></h3>
                <div class="form-grid">
                    <label>Prosesor<input name="prosesor" maxlength="100" value="<?= e($value('prosesor')) ?>"></label>
                    <label>RAM<input name="ram" maxlength="50" value="<?= e($value('ram')) ?>" placeholder="Contoh: 8 GB"></label>
                    <label>Kapasitas penyimpanan<input name="kapasitas_penyimpanan" maxlength="50" value="<?= e($value('kapasitas_penyimpanan')) ?>"></label>
                    <label>Ukuran layar<input name="ukuran_layar" maxlength="30" value="<?= e($value('ukuran_layar')) ?>"></label>
                    <label class="field-wide">Keterangan spesifikasi<textarea name="keterangan" rows="3"><?= e($value('keterangan')) ?></textarea></label>
                </div>
                <h3 class="subheading">Foto barang <span>(opsional)</span></h3>
                <div class="form-grid">
                    <div class="field-wide upload-field">
                        <label for="gambar">Unggah foto JPG, PNG, atau WebP (maks. 5 MB)</label>
                        <input id="gambar" name="gambar" type="file" accept="image/jpeg,image/png,image/webp">
                        <?php if (!empty($editing['gambar'])): ?>
                            <div class="current-image">
                                <img src="uploads/items/<?= e($editing['gambar']) ?>" alt="Foto <?= e($editing['nama_barang']) ?>">
                                <label class="remove-image"><input type="checkbox" name="hapus_gambar" value="1"> Hapus foto saat ini</label>
                            </div>
                        <?php endif; ?>
                    </div>
                </div>
                <div class="form-actions"><a class="button button-outline" href="admin.php">Batal</a><button type="submit" class="button button-primary">Simpan barang</button></div>
            </form>
        </section>
    <?php else: ?>
        <section class="admin-panel">
            <div class="panel-heading"><div><h2>Daftar barang</h2><p><?= count($items) ?> barang terdaftar dalam sistem</p></div><span class="table-badge">SEMUA BARANG</span></div>
            <div class="table-wrap"><table><thead><tr><th>Barang</th><th>Kode inventaris</th><th>Kategori & merek</th><th>Kondisi</th><th>Status</th><th>Aksi</th></tr></thead><tbody>
            <?php foreach ($items as $item): ?>
                <tr><td><strong><?= e($item['nama_barang']) ?></strong></td><td><span class="code-chip"><?= e($item['kode_inventaris']) ?></span></td><td><?= e($item['nama_kategori']) ?><small class="table-sub"><?= e($item['nama_merek'] . ' ' . $item['nama_model']) ?></small></td><td><?= e($item['nama_kondisi']) ?></td><td><?= e($item['nama_status']) ?></td><td><div class="row-actions"><a class="action-link" href="admin.php?action=edit&id=<?= (int) $item['id_barang'] ?>">Edit</a><form method="post" onsubmit="return confirm('Hapus barang ini beserta semua detail pengadaan, pemeriksaan, perawatan, dan riwayat terkait? Header pengadaan dan pemeriksaan tetap disimpan. Tindakan ini tidak dapat dibatalkan.');"><input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>"><input type="hidden" name="form_action" value="delete"><input type="hidden" name="id_barang" value="<?= (int) $item['id_barang'] ?>"><button class="action-link action-danger" type="submit">Hapus</button></form></div></td></tr>
            <?php endforeach; ?>
            <?php if (!$items): ?><tr><td colspan="6" class="table-empty">Belum ada barang. Tambahkan barang pertama Anda.</td></tr><?php endif; ?>
            </tbody></table></div>
        </section>
    <?php endif; ?>
</main>
<script>
(() => {
    const category = document.querySelector('[data-filter-category]');
    const subcategory = document.querySelector('[data-filter-subcategory]');
    const brand = document.querySelector('[data-filter-brand]');
    const model = document.querySelector('[data-filter-model]');
    const placeholderText = {
        subcategory: 'Pilih subkategori',
        model: 'Pilih model',
    };
    const replaceOptions = (select, dataKey, selectedValue) => {
        if (!select) return;
        if (!select.dataset.originalOptions) {
            select.dataset.originalOptions = JSON.stringify(
                [...select.options].slice(1).map((option) => ({
                    value: option.value,
                    text: option.textContent,
                    data: option.dataset[dataKey],
                }))
            );
            select.dataset.currentValue = select.value;
        }
        const originalValue = select.value || select.dataset.currentValue;
        const options = JSON.parse(select.dataset.originalOptions);
        select.replaceChildren();
        select.add(new Option(placeholderText[dataKey === 'category' ? 'subcategory' : 'model'] || 'Pilih opsi', '', true));
        options
            .filter((option) => String(option.data) === String(selectedValue))
            .forEach((option) => select.add(new Option(option.text, option.value)));
        if ([...select.options].some((option) => option.value === originalValue)) {
            select.value = originalValue;
        } else {
            select.value = '';
        }
        select.dataset.currentValue = select.value;
    };
    const updateSubcategories = () => replaceOptions(subcategory, 'category', category?.value || '');
    const updateModels = () => replaceOptions(model, 'brand', brand?.value || '');
    category?.addEventListener('change', updateSubcategories);
    brand?.addEventListener('change', updateModels);
    updateSubcategories();
    updateModels();
})();
</script>
</body>
</html>
