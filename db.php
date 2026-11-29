<?php
if (!is_file(__DIR__ . '/config.php')) { exit('Copy config.sample.php to config.php and fill in your database settings.'); }
function db(): PDO {
    static $pdo;
    if (!$pdo) {
        $c = require __DIR__ . '/config.php';
        $pdo = new PDO("mysql:host={$c['host']};dbname={$c['db']};charset=utf8mb4", $c['user'], $c['pass'], [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        ]);
    }
    return $pdo;
}
function h($s): string { return htmlspecialchars((string)$s, ENT_QUOTES, 'UTF-8'); }
function kes($n): string { return 'KSh ' . number_format((float)$n); }
function group_of(string $c): string {
    if (preg_match('/herbicide/i', $c)) return 'Herbicides';
    if (preg_match('/insect/i', $c)) return 'Insecticides';
    if (preg_match('/fung/i', $c)) return 'Fungicides';
    if (preg_match('/seed/i', $c)) return 'Seeds';
    if (preg_match('/foliar|fertili|stimul/i', $c)) return 'Plant nutrition';
    if (preg_match('/sprayer/i', $c)) return 'Equipment';
    return 'Other crop care';
}
