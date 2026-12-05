<?php

// Pastikan error PHP tidak merusak format output JSON
ini_set('display_errors', '0');
error_reporting(E_ALL);

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, X-API-Key, ngrok-skip-browser-warning');
header('Content-Type: application/json; charset=utf-8');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

require_once __DIR__ . '/config.php';
require_once __DIR__ . '/funcs.php';
require_once __DIR__ . '/botAI.php';

$config = load_config();

function send_json($statusCode, $payload) {
    http_response_code($statusCode);
    echo json_encode($payload, JSON_UNESCAPED_UNICODE);
    exit;
}

function text_length($str) {
    return function_exists('mb_strlen') ? mb_strlen($str, 'UTF-8') : strlen($str);
}

// Endpoint ringan untuk cek status server (berguna untuk monitoring STB 24 jam)
if ($_SERVER['REQUEST_METHOD'] === 'GET' && isset($_GET['health'])) {
    send_json(200, array(
        'status' => 'ok',
        'service' => 'abot',
        'mode' => $config['bot_mode'],
        'ai_configured' => $config['ai_api_key'] !== '',
        'timestamp' => date('Y-m-d H:i:s'),
    ));
}

$output = array(
    'timestamp' => date('Y-m-d H:i:s'),
    'message' => 'Undefined',
    'input' => null,
    'response' => null,
    'source' => null,
    'score' => null,
);

$method = $_SERVER['REQUEST_METHOD'];
if ($method !== 'GET' && $method !== 'POST') {
    $output['message'] = 'Method not allowed. Use GET or POST.';
    send_json(405, $output);
}

// Ambil parameter `key` dan `input` (mendukung GET query maupun POST JSON/form + header X-API-Key)
$key = null;
$input = null;
$history = array();

if (isset($_SERVER['HTTP_X_API_KEY']) && $_SERVER['HTTP_X_API_KEY'] !== '') {
    $key = $_SERVER['HTTP_X_API_KEY'];
}

if ($method === 'GET') {
    if ($key === null && isset($_GET['key'])) {
        $key = $_GET['key'];
    }
    if (isset($_GET['input'])) {
        $input = $_GET['input'];
    }
    if (isset($_GET['history']) && $_GET['history'] !== '') {
        $decodedHistory = json_decode((string) $_GET['history'], true);
        if (is_array($decodedHistory)) {
            $history = array_slice($decodedHistory, -6);
        }
    }
} else {
    $rawBody = file_get_contents('php://input');
    $jsonBody = json_decode($rawBody, true);
    if (is_array($jsonBody)) {
        if ($key === null && isset($jsonBody['key'])) {
            $key = $jsonBody['key'];
        }
        if (isset($jsonBody['input'])) {
            $input = $jsonBody['input'];
        }
        if (isset($jsonBody['history']) && is_array($jsonBody['history'])) {
            $history = array_slice($jsonBody['history'], -6);
        }
    } else {
        if ($key === null && isset($_POST['key'])) {
            $key = $_POST['key'];
        }
        if (isset($_POST['input'])) {
            $input = $_POST['input'];
        }
    }
}

if ($key === null || $input === null) {
    $output['message'] = "Missing required parameters: 'key' and 'input'.";
    send_json(400, $output);
}

$key = (string) $key;
$input = trim((string) $input);

if (!hash_equals($config['api_key'], $key)) {
    $output['message'] = 'API Key is not valid.';
    send_json(401, $output);
}

if ($input === '') {
    $output['message'] = "Parameter 'input' cannot be empty.";
    send_json(400, $output);
}

if (text_length($input) > $config['max_input_length']) {
    $output['message'] = 'Input exceeds maximum length of ' . $config['max_input_length'] . ' characters.';
    send_json(400, $output);
}

$knowledge = load_data($config['data_file']);
if ($knowledge === false) {
    $output['message'] = 'Failed to load knowledge base.';
    send_json(500, $output);
}

$match = match_qna($input, $knowledge);
$output['message'] = 'OK';
$output['input'] = $input;
$output['score'] = $match['score'];

// 1. Jika cocok kuat di data.json -> balas instan dari basis pengetahuan lokal
if ($match['response'] !== null && $match['score'] >= $config['qna_threshold']) {
    $output['response'] = $match['response'];
    $output['source'] = 'qna';
    send_json(200, $output);
}

// 2. Mode Hybrid: jika belum cocok di data.json dan Bot AI aktif -> tanya Bot AI
if ($config['bot_mode'] === 'hybrid' && $config['ai_api_key'] !== '') {
    $ai = ask_bot_ai($input, $config, $history);
    if ($ai['ok']) {
        $output['response'] = $ai['text'];
        $output['source'] = 'ai';
        send_json(200, $output);
    }

    // Jika Bot AI gagal/timeout (misal internet STB terputus), fallback aman
    if ($match['response'] !== null && $match['score'] >= 45.0) {
        $output['response'] = $match['response'];
        $output['source'] = 'qna_fallback';
        send_json(200, $output);
    }

    $output['response'] = 'Maaf, koneksi ke Bot AI sedang sibuk. Coba kirim ulang sebentar lagi ya!';
    $output['source'] = 'fallback';
    send_json(200, $output);
}

// 3. Fallback jika mode qna_only atau AI_API_KEY belum diisi
$output['response'] = 'Maaf, aku belum punya jawaban untuk itu. Coba tanyakan topik lain ya!';
$output['source'] = 'fallback';
send_json(200, $output);
